#!/usr/bin/env python3
"""
Fit30 type-check harness (no Xcode required).

Type-checks the Swift sources with the Command Line Tools `swiftc` against the
macOS SDK. Because CLT ships without the SwiftData / #Preview / #Predicate macro
plugins and without the iOS SDK, sources are copied to a scratch directory and
lightly rewritten first:

  * `@Model`              -> `@Observable` + a stub `PersistentModel` conformance
  * `@Attribute(...)`, `@Relationship(...)`, `@Transient` -> removed
  * `#Predicate<T> { … }` -> `__fit30StubPredicate(of: T.self)`
  * `#Preview(...) {`     -> `@MainActor @ViewBuilder func __previewN() -> some View {`
  * `Tools/shims/iOSShims.swift` adds no-op stand-ins for iOS-only SwiftUI API.

Line numbers are preserved, and diagnostics are printed with the original
paths. This catches the vast majority of compile errors; a final build in
Xcode is still the source of truth.

Usage:
  python3 Tools/typecheck.py app        # iOS app + Shared
  python3 Tools/typecheck.py widgets    # widget extension + Shared
  python3 Tools/typecheck.py watch      # watch app + Shared
  python3 Tools/typecheck.py logic      # build & run Tools/LogicChecks (pure domain tests)
  python3 Tools/typecheck.py tests      # run the pure Fit30Tests suites with Swift Testing (CLT)
  Optional: --build-dir DIR (default: $TMPDIR/fit30-typecheck-<target>)
"""

import os
import re
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

TARGETS = {
    "app": ["Fit30", "Shared"],
    "widgets": ["Fit30Widgets", "Shared"],
    "watch": ["Fit30Watch", "Shared"],
}

SHIMS = {
    "app": ["Tools/shims/iOSShims.swift"],
    "widgets": ["Tools/shims/iOSShims.swift", "Tools/shims/WidgetShims.swift"],
    "watch": ["Tools/shims/iOSShims.swift", "Tools/shims/WatchShims.swift"],
}

MODEL_RE = re.compile(r"^(\s*)@Model\s*$", re.M)
MODEL_INLINE_RE = re.compile(r"@Model\s+(final\s+class)")
CLASS_RE = re.compile(r"(?:final\s+)?class\s+(\w+)")
ATTR_RE = re.compile(r"@Attribute\([^\n]*?\)\s*")
REL_RE = re.compile(r"@Relationship\([^\n]*?\)\s*$", re.M)
REL_INLINE_RE = re.compile(r"@Relationship\([^\n]*?\)\s+")
TRANSIENT_RE = re.compile(r"@Transient\s+")
PREDICATE_RE = re.compile(r"#Predicate<(\w+)>\s*\{[^\n]*\}")
PREVIEW_RE = re.compile(r"^#Preview(?:\([^\n]*\))?\s*\{", re.M)


def transform(source):
    models = []
    lines = source.split("\n")
    for i, line in enumerate(lines):
        if re.match(r"^\s*@Model\s*$", line):
            lines[i] = line.replace("@Model", "@Observable")
            for j in range(i + 1, min(i + 4, len(lines))):
                m = CLASS_RE.search(lines[j])
                if m:
                    models.append(m.group(1))
                    break
    source = "\n".join(lines)

    def inline_model(m):
        return "@Observable " + m.group(1)

    for m in re.finditer(r"@Model\s+final\s+class\s+(\w+)", source):
        models.append(m.group(1))
    source = MODEL_INLINE_RE.sub(inline_model, source)

    source = ATTR_RE.sub("", source)
    source = REL_RE.sub("", source)
    source = REL_INLINE_RE.sub("", source)
    source = TRANSIENT_RE.sub("", source)
    source = PREDICATE_RE.sub(lambda m: f"__fit30StubPredicate(of: {m.group(1)}.self)", source)

    counter = [0]

    def preview(_m):
        counter[0] += 1
        return f"@MainActor @ViewBuilder func __preview{counter[0]}_{abs(hash(source)) % 100000}() -> some View {{"

    source = PREVIEW_RE.sub(preview, source)

    if models:
        source += "\n// --- typecheck stubs ---\n"
        for name in models:
            source += (
                f"extension {name}: PersistentModel {{\n"
                f"    var persistentBackingData: any BackingData<{name}> {{ get {{ fatalError() }} set {{ }} }}\n"
                f"    static var schemaMetadata: [Schema.PropertyMetadata] {{ [] }}\n"
                f"    convenience init(backingData: any BackingData<{name}>) {{ fatalError() }}\n"
                f"}}\n"
            )
    return source


def collect(dirs):
    files = []
    for d in dirs:
        base = os.path.join(ROOT, d)
        for dirpath, _, filenames in os.walk(base):
            for f in sorted(filenames):
                if f.endswith(".swift"):
                    files.append(os.path.relpath(os.path.join(dirpath, f), ROOT))
    return files


def run_typecheck(target, build_dir):
    if os.path.isdir(build_dir):
        shutil.rmtree(build_dir)
    os.makedirs(build_dir)
    rels = collect(TARGETS[target]) + [s for s in SHIMS[target] if os.path.exists(os.path.join(ROOT, s))]
    if target == "app" and os.path.isdir(os.path.join(ROOT, "Tools/shims/stubs")):
        # Temporary stubs for screens still being written (deleted when real code lands).
        rels += collect(["Tools/shims/stubs"])
    out_files = []
    for rel in rels:
        with open(os.path.join(ROOT, rel), encoding="utf-8") as fh:
            src = fh.read()
        dst = os.path.join(build_dir, rel)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        with open(dst, "w", encoding="utf-8") as fh:
            fh.write(transform(src))
        out_files.append(dst)

    cmd = [
        "swiftc", "-typecheck", "-swift-version", "5",
        "-target", "arm64-apple-macos15.0", "-parse-as-library",
        "-D", "FIT30_TYPECHECK",
    ] + out_files
    proc = subprocess.run(cmd, capture_output=True, text=True)
    output = (proc.stdout + proc.stderr).replace(build_dir + os.sep, "")
    errors = [l for l in output.splitlines() if ": error:" in l]
    print(output if output.strip() else "(no diagnostics)")
    print(f"\n== {target}: {len(rels)} files, {len(errors)} error line(s), exit {proc.returncode} ==")
    return proc.returncode


def run_logic(build_dir):
    """Compiles pure domain sources + Tools/LogicChecks/main.swift and runs it."""
    domain = [
        "Fit30/Models/Domain",
        "Fit30/Data",
        "Fit30/Services/Program",
        "Fit30/Services/Nutrition",
        "Fit30/Services/Safety",
        "Fit30/Services/Scoring",
        "Fit30/Services/Recommendation",
        "Fit30/Services/Gamification",
    ]
    extra = ["Fit30/Core/Extensions/Date+Fit30.swift"]
    rels = collect(domain) + extra + ["Tools/LogicChecks/main.swift"]
    if not os.path.exists(os.path.join(ROOT, "Fit30/Data/MealLibrary+Breakfast.swift")):
        rels.append("Tools/shims/LogicMealStub.swift")
    os.makedirs(build_dir, exist_ok=True)
    exe = os.path.join(build_dir, "logicchecks")
    cmd = ["swiftc", "-swift-version", "5", "-target", "arm64-apple-macos15.0", "-O", "-o", exe] + [os.path.join(ROOT, r) for r in rels]
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode != 0:
        print(proc.stdout + proc.stderr)
        return proc.returncode
    run = subprocess.run([exe], capture_output=True, text=True)
    print(run.stdout + run.stderr)
    return run.returncode


DOMAIN_DIRS = [
    "Fit30/Models/Domain",
    "Fit30/Data",
    "Fit30/Services/Program",
    "Fit30/Services/Nutrition",
    "Fit30/Services/Safety",
    "Fit30/Services/Scoring",
    "Fit30/Services/Recommendation",
    "Fit30/Services/Gamification",
]


def run_tests(build_dir):
    """Runs the SwiftData-free test suites (everything except RepositoryTests)
    on macOS with the Swift Testing framework that ships with the CLT."""
    framework_dir = "/Library/Developer/CommandLineTools/Library/Developer/Frameworks"
    os.makedirs(build_dir, exist_ok=True)
    test_files = []
    for name in sorted(os.listdir(os.path.join(ROOT, "Fit30Tests"))):
        if not name.endswith(".swift") or name == "RepositoryTests.swift":
            continue
        with open(os.path.join(ROOT, "Fit30Tests", name), encoding="utf-8") as fh:
            src = fh.read().replace("@testable import Fit30", "")
        dst = os.path.join(build_dir, name)
        with open(dst, "w", encoding="utf-8") as fh:
            fh.write(src)
        test_files.append(dst)
    runner = os.path.join(build_dir, "Runner.swift")
    with open(runner, "w", encoding="utf-8") as fh:
        fh.write("import Foundation\nimport Testing\n@main struct Runner {\n    static func main() async {\n"
                 "        let code: CInt = await Testing.__swiftPMEntryPoint(passing: nil)\n        exit(code)\n    }\n}\n")
    sources = [os.path.join(ROOT, r) for r in collect(DOMAIN_DIRS) + ["Fit30/Core/Extensions/Date+Fit30.swift"]]
    exe = os.path.join(build_dir, "fit30tests")
    cmd = ["swiftc", "-swift-version", "5", "-parse-as-library", "-target", "arm64-apple-macos15.0",
           "-F", framework_dir, "-Xlinker", "-rpath", "-Xlinker", framework_dir, "-o", exe] + sources + test_files + [runner]
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode != 0:
        print(proc.stdout + proc.stderr)
        return proc.returncode
    run = subprocess.run([exe], capture_output=True, text=True)
    lines = (run.stdout + run.stderr).splitlines()
    for line in lines:
        if "failed" in line or "issue" in line or "Test run" in line:
            print(line)
    return run.returncode


def main():
    args = sys.argv[1:]
    if not args:
        print(__doc__)
        return 2
    target = args[0]
    build_dir = os.path.join(tempfile.gettempdir(), f"fit30-typecheck-{target}")
    if "--build-dir" in args:
        build_dir = os.path.abspath(args[args.index("--build-dir") + 1])
    if target == "logic":
        return run_logic(build_dir)
    if target == "tests":
        return run_tests(build_dir)
    if target not in TARGETS:
        print(f"Unknown target {target}")
        return 2
    return run_typecheck(target, build_dir)


if __name__ == "__main__":
    sys.exit(main())
