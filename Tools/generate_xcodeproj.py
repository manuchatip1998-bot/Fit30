#!/usr/bin/env python3
"""
Generates Fit30.xcodeproj (Xcode 16+, objectVersion 77) using file-system
synchronized folders, so new Swift files are picked up automatically.

Targets
  Fit30         iOS 18 app            (Fit30/, Shared/)
  Fit30Widgets  WidgetKit extension   (Fit30Widgets/, Shared/)
  Fit30Watch    watchOS 11 app        (Fit30Watch/, Shared/)
  Fit30Tests    unit tests (Swift Testing, hosted by Fit30)

Usage: python3 Tools/generate_xcodeproj.py [--team TEAMID] [--bundle-prefix com.yourcompany]
"""

import hashlib
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROJECT = os.path.join(ROOT, "Fit30.xcodeproj")

args = sys.argv[1:]
TEAM = args[args.index("--team") + 1] if "--team" in args else ""
PREFIX = args[args.index("--bundle-prefix") + 1] if "--bundle-prefix" in args else "com.fit30"

APP_ID = f"{PREFIX}.app"


def oid(name):
    return hashlib.md5(("fit30:" + name).encode()).hexdigest()[:24].upper()


def q(value):
    """Quote a pbxproj string when needed."""
    s = str(value)
    if s and all(c.isalnum() or c in "._/" for c in s) and not s.startswith("."):
        return s
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"') + '"'


def settings_block(settings, indent="\t\t\t\t"):
    lines = []
    for key in sorted(settings):
        value = settings[key]
        if isinstance(value, list):
            inner = "".join(f"\n{indent}\t{q(v)}," for v in value)
            lines.append(f"{indent}{key} = ({inner}\n{indent});")
        else:
            lines.append(f"{indent}{key} = {q(value)};")
    return "\n".join(lines)


# ---------------------------------------------------------------- objects
P = oid("project")
MAIN_GROUP = oid("group.main")
PRODUCTS_GROUP = oid("group.products")
CONFIG_GROUP = oid("group.config")

SYNC = {name: oid(f"sync.{name}") for name in ["Fit30", "Shared", "Fit30Widgets", "Fit30Watch", "Fit30Tests"]}

CONFIG_FILES = [
    ("Fit30-Info.plist", "text.plist.xml"),
    ("Fit30.entitlements", "text.plist.entitlements"),
    ("Fit30Widgets-Info.plist", "text.plist.xml"),
    ("Fit30Widgets.entitlements", "text.plist.entitlements"),
    ("Fit30Watch-Info.plist", "text.plist.xml"),
    ("Fit30Watch.entitlements", "text.plist.entitlements"),
]
CONFIG_REFS = {name: oid(f"config.{name}") for name, _ in CONFIG_FILES}
README_REF = oid("file.README")

TARGETS = {
    "Fit30": {
        "product": "Fit30.app",
        "file_type": "wrapper.application",
        "product_type": "com.apple.product-type.application",
        "sync": ["Fit30", "Shared"],
    },
    "Fit30Widgets": {
        "product": "Fit30Widgets.appex",
        "file_type": "wrapper.app-extension",
        "product_type": "com.apple.product-type.app-extension",
        "sync": ["Fit30Widgets", "Shared"],
    },
    "Fit30Watch": {
        "product": "Fit30Watch.app",
        "file_type": "wrapper.application",
        "product_type": "com.apple.product-type.application",
        "sync": ["Fit30Watch", "Shared"],
    },
    "Fit30Tests": {
        "product": "Fit30Tests.xctest",
        "file_type": "wrapper.cfbundle",
        "product_type": "com.apple.product-type.bundle.unit-test",
        "sync": ["Fit30Tests"],
    },
}
for name, t in TARGETS.items():
    t["id"] = oid(f"target.{name}")
    t["product_ref"] = oid(f"product.{name}")
    t["sources"] = oid(f"phase.sources.{name}")
    t["frameworks"] = oid(f"phase.frameworks.{name}")
    t["resources"] = oid(f"phase.resources.{name}")
    t["config_list"] = oid(f"configlist.{name}")
    t["debug"] = oid(f"config.debug.{name}")
    t["release"] = oid(f"config.release.{name}")

EMBED_EXT = oid("phase.embed.extensions")
EMBED_WATCH = oid("phase.embed.watch")
BF_WIDGET = oid("buildfile.widget.appex")
BF_WATCH = oid("buildfile.watch.app")

DEPS = {
    "widgets": (oid("dep.widgets"), oid("proxy.widgets"), "Fit30Widgets"),
    "watch": (oid("dep.watch"), oid("proxy.watch"), "Fit30Watch"),
    "tests": (oid("dep.tests"), oid("proxy.tests"), "Fit30"),
}

PROJECT_CONFIG_LIST = oid("configlist.project")
PROJECT_DEBUG = oid("config.debug.project")
PROJECT_RELEASE = oid("config.release.project")

# ---------------------------------------------------------------- settings
COMMON = {
    "ALWAYS_SEARCH_USER_PATHS": "NO",
    "ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS": "NO",
    "CLANG_ANALYZER_NONNULL": "YES",
    "CLANG_ANALYZER_NUMBER_OBJECT_CONVERSION": "YES_AGGRESSIVE",
    "CLANG_CXX_LANGUAGE_STANDARD": "gnu++20",
    "CLANG_ENABLE_MODULES": "YES",
    "CLANG_ENABLE_OBJC_ARC": "YES",
    "CLANG_ENABLE_OBJC_WEAK": "YES",
    "CLANG_WARN_BLOCK_CAPTURE_AUTORELEASING": "YES",
    "CLANG_WARN_BOOL_CONVERSION": "YES",
    "CLANG_WARN_COMMA": "YES",
    "CLANG_WARN_CONSTANT_CONVERSION": "YES",
    "CLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS": "YES",
    "CLANG_WARN_DIRECT_OBJC_ISA_USAGE": "YES_ERROR",
    "CLANG_WARN_DOCUMENTATION_COMMENTS": "YES",
    "CLANG_WARN_EMPTY_BODY": "YES",
    "CLANG_WARN_ENUM_CONVERSION": "YES",
    "CLANG_WARN_INFINITE_RECURSION": "YES",
    "CLANG_WARN_INT_CONVERSION": "YES",
    "CLANG_WARN_NON_LITERAL_NULL_CONVERSION": "YES",
    "CLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF": "YES",
    "CLANG_WARN_OBJC_LITERAL_CONVERSION": "YES",
    "CLANG_WARN_OBJC_ROOT_CLASS": "YES_ERROR",
    "CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER": "YES",
    "CLANG_WARN_RANGE_LOOP_ANALYSIS": "YES",
    "CLANG_WARN_STRICT_PROTOTYPES": "YES",
    "CLANG_WARN_SUSPICIOUS_MOVE": "YES",
    "CLANG_WARN_UNGUARDED_AVAILABILITY": "YES_AGGRESSIVE",
    "CLANG_WARN_UNREACHABLE_CODE": "YES",
    "CLANG_WARN__DUPLICATE_METHOD_MATCH": "YES",
    "ENABLE_STRICT_OBJC_MSGSEND": "YES",
    "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
    "GCC_C_LANGUAGE_STANDARD": "gnu17",
    "GCC_NO_COMMON_BLOCKS": "YES",
    "GCC_WARN_64_TO_32_BIT_CONVERSION": "YES",
    "GCC_WARN_ABOUT_RETURN_TYPE": "YES_ERROR",
    "GCC_WARN_UNDECLARED_SELECTOR": "YES",
    "GCC_WARN_UNINITIALIZED_AUTOS": "YES_AGGRESSIVE",
    "GCC_WARN_UNUSED_FUNCTION": "YES",
    "GCC_WARN_UNUSED_VARIABLE": "YES",
    "LOCALIZATION_PREFERS_STRING_CATALOGS": "YES",
    "MTL_FAST_MATH": "YES",
    "SWIFT_VERSION": "5.0",
}
PROJECT_DEBUG_SETTINGS = dict(COMMON, **{
    "COPY_PHASE_STRIP": "NO",
    "DEBUG_INFORMATION_FORMAT": "dwarf",
    "ENABLE_TESTABILITY": "YES",
    "GCC_DYNAMIC_NO_PIC": "NO",
    "GCC_OPTIMIZATION_LEVEL": "0",
    "GCC_PREPROCESSOR_DEFINITIONS": ["DEBUG=1", "$(inherited)"],
    "MTL_ENABLE_DEBUG_INFO": "INCLUDE_SOURCE",
    "ONLY_ACTIVE_ARCH": "YES",
    "SWIFT_ACTIVE_COMPILATION_CONDITIONS": "DEBUG $(inherited)",
    "SWIFT_OPTIMIZATION_LEVEL": "-Onone",
})
PROJECT_RELEASE_SETTINGS = dict(COMMON, **{
    "COPY_PHASE_STRIP": "NO",
    "DEBUG_INFORMATION_FORMAT": "dwarf-with-dsym",
    "ENABLE_NS_ASSERTIONS": "NO",
    "MTL_ENABLE_DEBUG_INFO": "NO",
    "SWIFT_COMPILATION_MODE": "wholemodule",
})

SIGNING = {"CODE_SIGN_STYLE": "Automatic", "DEVELOPMENT_TEAM": TEAM, "CURRENT_PROJECT_VERSION": "1", "MARKETING_VERSION": "1.0"}

TARGET_SETTINGS = {
    "Fit30": dict(SIGNING, **{
        "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
        "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "AccentColor",
        "CODE_SIGN_ENTITLEMENTS": "Config/Fit30.entitlements",
        "ENABLE_PREVIEWS": "YES",
        "GENERATE_INFOPLIST_FILE": "YES",
        "INFOPLIST_FILE": "Config/Fit30-Info.plist",
        "INFOPLIST_KEY_CFBundleDisplayName": "Fit30",
        "INFOPLIST_KEY_LSApplicationCategoryType": "public.app-category.healthcare-fitness",
        "INFOPLIST_KEY_UIApplicationSupportsIndirectInputEvents": "YES",
        "IPHONEOS_DEPLOYMENT_TARGET": "18.0",
        "LD_RUNPATH_SEARCH_PATHS": ["$(inherited)", "@executable_path/Frameworks"],
        "PRODUCT_BUNDLE_IDENTIFIER": APP_ID,
        "PRODUCT_NAME": "$(TARGET_NAME)",
        "SDKROOT": "iphoneos",
        "SWIFT_EMIT_LOC_STRINGS": "YES",
        "TARGETED_DEVICE_FAMILY": "1",
    }),
    "Fit30Widgets": dict(SIGNING, **{
        "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "AccentColor",
        "ASSETCATALOG_COMPILER_WIDGET_BACKGROUND_COLOR_NAME": "WidgetBackground",
        "CODE_SIGN_ENTITLEMENTS": "Config/Fit30Widgets.entitlements",
        "GENERATE_INFOPLIST_FILE": "YES",
        "INFOPLIST_FILE": "Config/Fit30Widgets-Info.plist",
        "INFOPLIST_KEY_CFBundleDisplayName": "Fit30",
        "INFOPLIST_KEY_NSHumanReadableCopyright": "",
        "IPHONEOS_DEPLOYMENT_TARGET": "18.0",
        "LD_RUNPATH_SEARCH_PATHS": ["$(inherited)", "@executable_path/Frameworks", "@executable_path/../../Frameworks"],
        "PRODUCT_BUNDLE_IDENTIFIER": f"{APP_ID}.widgets",
        "PRODUCT_NAME": "$(TARGET_NAME)",
        "SDKROOT": "iphoneos",
        "SKIP_INSTALL": "YES",
        "SWIFT_EMIT_LOC_STRINGS": "YES",
        "TARGETED_DEVICE_FAMILY": "1,2",
    }),
    "Fit30Watch": dict(SIGNING, **{
        "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
        "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "AccentColor",
        "CODE_SIGN_ENTITLEMENTS": "Config/Fit30Watch.entitlements",
        "ENABLE_PREVIEWS": "YES",
        "GENERATE_INFOPLIST_FILE": "YES",
        "INFOPLIST_FILE": "Config/Fit30Watch-Info.plist",
        "INFOPLIST_KEY_CFBundleDisplayName": "Fit30",
        "INFOPLIST_KEY_UISupportedInterfaceOrientations": ["UIInterfaceOrientationPortrait", "UIInterfaceOrientationPortraitUpsideDown"],
        "INFOPLIST_KEY_WKCompanionAppBundleIdentifier": APP_ID,
        "LD_RUNPATH_SEARCH_PATHS": ["$(inherited)", "@executable_path/Frameworks"],
        "PRODUCT_BUNDLE_IDENTIFIER": f"{APP_ID}.watchkitapp",
        "PRODUCT_NAME": "$(TARGET_NAME)",
        "SDKROOT": "watchos",
        "SKIP_INSTALL": "YES",
        "SWIFT_EMIT_LOC_STRINGS": "YES",
        "TARGETED_DEVICE_FAMILY": "4",
        "WATCHOS_DEPLOYMENT_TARGET": "11.0",
    }),
    "Fit30Tests": dict(SIGNING, **{
        "BUNDLE_LOADER": "$(TEST_HOST)",
        "GENERATE_INFOPLIST_FILE": "YES",
        "IPHONEOS_DEPLOYMENT_TARGET": "18.0",
        "PRODUCT_BUNDLE_IDENTIFIER": f"{APP_ID}.tests",
        "PRODUCT_NAME": "$(TARGET_NAME)",
        "SDKROOT": "iphoneos",
        "SWIFT_EMIT_LOC_STRINGS": "NO",
        "TARGETED_DEVICE_FAMILY": "1",
        "TEST_HOST": "$(BUILT_PRODUCTS_DIR)/Fit30.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/Fit30",
    }),
}
RELEASE_EXTRA = {"Fit30": {"VALIDATE_PRODUCT": "YES"}, "Fit30Widgets": {"VALIDATE_PRODUCT": "YES"}, "Fit30Watch": {"VALIDATE_PRODUCT": "YES"}, "Fit30Tests": {}}

# ---------------------------------------------------------------- writer
out = []
w = out.append

w("// !$*UTF8*$!\n{\n\tarchiveVersion = 1;\n\tclasses = {\n\t};\n\tobjectVersion = 77;\n\tobjects = {\n")

w("/* Begin PBXBuildFile section */")
w(f"\t\t{BF_WIDGET} /* Fit30Widgets.appex in Embed Foundation Extensions */ = {{isa = PBXBuildFile; fileRef = {TARGETS['Fit30Widgets']['product_ref']} /* Fit30Widgets.appex */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};")
w(f"\t\t{BF_WATCH} /* Fit30Watch.app in Embed Watch Content */ = {{isa = PBXBuildFile; fileRef = {TARGETS['Fit30Watch']['product_ref']} /* Fit30Watch.app */; settings = {{ATTRIBUTES = (RemoveHeadersOnCopy, ); }}; }};")
w("/* End PBXBuildFile section */\n")

w("/* Begin PBXContainerItemProxy section */")
for key, (dep, proxy, target) in DEPS.items():
    w(f"\t\t{proxy} /* PBXContainerItemProxy */ = {{\n\t\t\tisa = PBXContainerItemProxy;\n\t\t\tcontainerPortal = {P} /* Project object */;\n\t\t\tproxyType = 1;\n\t\t\tremoteGlobalIDString = {TARGETS[target]['id']};\n\t\t\tremoteInfo = {target};\n\t\t}};")
w("/* End PBXContainerItemProxy section */\n")

w("/* Begin PBXCopyFilesBuildPhase section */")
w(f"\t\t{EMBED_EXT} /* Embed Foundation Extensions */ = {{\n\t\t\tisa = PBXCopyFilesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tdstPath = \"\";\n\t\t\tdstSubfolderSpec = 13;\n\t\t\tfiles = (\n\t\t\t\t{BF_WIDGET} /* Fit30Widgets.appex in Embed Foundation Extensions */,\n\t\t\t);\n\t\t\tname = \"Embed Foundation Extensions\";\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}};")
w(f"\t\t{EMBED_WATCH} /* Embed Watch Content */ = {{\n\t\t\tisa = PBXCopyFilesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tdstPath = \"$(CONTENTS_FOLDER_PATH)/Watch\";\n\t\t\tdstSubfolderSpec = 16;\n\t\t\tfiles = (\n\t\t\t\t{BF_WATCH} /* Fit30Watch.app in Embed Watch Content */,\n\t\t\t);\n\t\t\tname = \"Embed Watch Content\";\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}};")
w("/* End PBXCopyFilesBuildPhase section */\n")

w("/* Begin PBXFileReference section */")
for name, t in TARGETS.items():
    w(f"\t\t{t['product_ref']} /* {t['product']} */ = {{isa = PBXFileReference; explicitFileType = {q(t['file_type'])}; includeInIndex = 0; path = {q(t['product'])}; sourceTree = BUILT_PRODUCTS_DIR; }};")
for name, ftype in CONFIG_FILES:
    w(f"\t\t{CONFIG_REFS[name]} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = {q(ftype)}; path = {q(name)}; sourceTree = \"<group>\"; }};")
w(f"\t\t{README_REF} /* README.md */ = {{isa = PBXFileReference; lastKnownFileType = net.daringfireball.markdown; path = README.md; sourceTree = \"<group>\"; }};")
w("/* End PBXFileReference section */\n")

w("/* Begin PBXFileSystemSynchronizedRootGroup section */")
for name, ident in SYNC.items():
    w(f"\t\t{ident} /* {name} */ = {{\n\t\t\tisa = PBXFileSystemSynchronizedRootGroup;\n\t\t\tpath = {q(name)};\n\t\t\tsourceTree = \"<group>\";\n\t\t}};")
w("/* End PBXFileSystemSynchronizedRootGroup section */\n")

w("/* Begin PBXFrameworksBuildPhase section */")
for name, t in TARGETS.items():
    w(f"\t\t{t['frameworks']} /* Frameworks */ = {{\n\t\t\tisa = PBXFrameworksBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = (\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}};")
w("/* End PBXFrameworksBuildPhase section */\n")

w("/* Begin PBXGroup section */")
main_children = [f"{README_REF} /* README.md */", f"{CONFIG_GROUP} /* Config */"] + [f"{SYNC[n]} /* {n} */" for n in SYNC] + [f"{PRODUCTS_GROUP} /* Products */"]
w(f"\t\t{MAIN_GROUP} = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = (\n" + "".join(f"\t\t\t\t{c},\n" for c in main_children) + "\t\t\t);\n\t\t\tsourceTree = \"<group>\";\n\t\t};")
w(f"\t\t{CONFIG_GROUP} /* Config */ = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = (\n" + "".join(f"\t\t\t\t{CONFIG_REFS[n]} /* {n} */,\n" for n, _ in CONFIG_FILES) + "\t\t\t);\n\t\t\tpath = Config;\n\t\t\tsourceTree = \"<group>\";\n\t\t};")
w(f"\t\t{PRODUCTS_GROUP} /* Products */ = {{\n\t\t\tisa = PBXGroup;\n\t\t\tchildren = (\n" + "".join(f"\t\t\t\t{t['product_ref']} /* {t['product']} */,\n" for t in TARGETS.values()) + "\t\t\t);\n\t\t\tname = Products;\n\t\t\tsourceTree = \"<group>\";\n\t\t};")
w("/* End PBXGroup section */\n")

w("/* Begin PBXNativeTarget section */")
for name, t in TARGETS.items():
    phases = [f"{t['sources']} /* Sources */", f"{t['frameworks']} /* Frameworks */", f"{t['resources']} /* Resources */"]
    deps = []
    if name == "Fit30":
        phases += [f"{EMBED_EXT} /* Embed Foundation Extensions */", f"{EMBED_WATCH} /* Embed Watch Content */"]
        deps = [f"{DEPS['widgets'][0]} /* PBXTargetDependency */", f"{DEPS['watch'][0]} /* PBXTargetDependency */"]
    if name == "Fit30Tests":
        deps = [f"{DEPS['tests'][0]} /* PBXTargetDependency */"]
    w(f"\t\t{t['id']} /* {name} */ = {{\n\t\t\tisa = PBXNativeTarget;\n\t\t\tbuildConfigurationList = {t['config_list']} /* Build configuration list for PBXNativeTarget \"{name}\" */;\n\t\t\tbuildPhases = (\n"
      + "".join(f"\t\t\t\t{p},\n" for p in phases)
      + "\t\t\t);\n\t\t\tbuildRules = (\n\t\t\t);\n\t\t\tdependencies = (\n"
      + "".join(f"\t\t\t\t{d},\n" for d in deps)
      + "\t\t\t);\n\t\t\tfileSystemSynchronizedGroups = (\n"
      + "".join(f"\t\t\t\t{SYNC[g]} /* {g} */,\n" for g in t["sync"])
      + f"\t\t\t);\n\t\t\tname = {name};\n\t\t\tpackageProductDependencies = (\n\t\t\t);\n\t\t\tproductName = {name};\n\t\t\tproductReference = {t['product_ref']} /* {t['product']} */;\n\t\t\tproductType = {q(t['product_type'])};\n\t\t}};")
w("/* End PBXNativeTarget section */\n")

w("/* Begin PBXProject section */")
target_attrs = "".join(
    f"\t\t\t\t\t{t['id']} = {{\n\t\t\t\t\t\tCreatedOnToolsVersion = 16.0;\n"
    + (f"\t\t\t\t\t\tTestTargetID = {TARGETS['Fit30']['id']};\n" if n == "Fit30Tests" else "")
    + "\t\t\t\t\t};\n"
    for n, t in TARGETS.items()
)
w(f"\t\t{P} /* Project object */ = {{\n\t\t\tisa = PBXProject;\n\t\t\tattributes = {{\n\t\t\t\tBuildIndependentTargetsInParallel = 1;\n\t\t\t\tLastSwiftUpdateCheck = 1600;\n\t\t\t\tLastUpgradeCheck = 1600;\n\t\t\t\tTargetAttributes = {{\n{target_attrs}\t\t\t\t}};\n\t\t\t}};\n"
  f"\t\t\tbuildConfigurationList = {PROJECT_CONFIG_LIST} /* Build configuration list for PBXProject \"Fit30\" */;\n\t\t\tdevelopmentRegion = en;\n\t\t\thasScannedForEncodings = 0;\n\t\t\tknownRegions = (\n\t\t\t\ten,\n\t\t\t\tBase,\n\t\t\t);\n"
  f"\t\t\tmainGroup = {MAIN_GROUP};\n\t\t\tminimizedProjectReferenceProxies = 1;\n\t\t\tpreferredProjectObjectVersion = 77;\n\t\t\tproductRefGroup = {PRODUCTS_GROUP} /* Products */;\n\t\t\tprojectDirPath = \"\";\n\t\t\tprojectRoot = \"\";\n\t\t\ttargets = (\n"
  + "".join(f"\t\t\t\t{t['id']} /* {n} */,\n" for n, t in TARGETS.items())
  + "\t\t\t);\n\t\t};")
w("/* End PBXProject section */\n")

w("/* Begin PBXResourcesBuildPhase section */")
for name, t in TARGETS.items():
    w(f"\t\t{t['resources']} /* Resources */ = {{\n\t\t\tisa = PBXResourcesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = (\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}};")
w("/* End PBXResourcesBuildPhase section */\n")

w("/* Begin PBXSourcesBuildPhase section */")
for name, t in TARGETS.items():
    w(f"\t\t{t['sources']} /* Sources */ = {{\n\t\t\tisa = PBXSourcesBuildPhase;\n\t\t\tbuildActionMask = 2147483647;\n\t\t\tfiles = (\n\t\t\t);\n\t\t\trunOnlyForDeploymentPostprocessing = 0;\n\t\t}};")
w("/* End PBXSourcesBuildPhase section */\n")

w("/* Begin PBXTargetDependency section */")
for key, (dep, proxy, target) in DEPS.items():
    w(f"\t\t{dep} /* PBXTargetDependency */ = {{\n\t\t\tisa = PBXTargetDependency;\n\t\t\ttarget = {TARGETS[target]['id']} /* {target} */;\n\t\t\ttargetProxy = {proxy} /* PBXContainerItemProxy */;\n\t\t}};")
w("/* End PBXTargetDependency section */\n")

w("/* Begin XCBuildConfiguration section */")
w(f"\t\t{PROJECT_DEBUG} /* Debug */ = {{\n\t\t\tisa = XCBuildConfiguration;\n\t\t\tbuildSettings = {{\n{settings_block(PROJECT_DEBUG_SETTINGS)}\n\t\t\t}};\n\t\t\tname = Debug;\n\t\t}};")
w(f"\t\t{PROJECT_RELEASE} /* Release */ = {{\n\t\t\tisa = XCBuildConfiguration;\n\t\t\tbuildSettings = {{\n{settings_block(PROJECT_RELEASE_SETTINGS)}\n\t\t\t}};\n\t\t\tname = Release;\n\t\t}};")
for name, t in TARGETS.items():
    debug = dict(TARGET_SETTINGS[name])
    release = dict(TARGET_SETTINGS[name], **RELEASE_EXTRA[name])
    w(f"\t\t{t['debug']} /* Debug */ = {{\n\t\t\tisa = XCBuildConfiguration;\n\t\t\tbuildSettings = {{\n{settings_block(debug)}\n\t\t\t}};\n\t\t\tname = Debug;\n\t\t}};")
    w(f"\t\t{t['release']} /* Release */ = {{\n\t\t\tisa = XCBuildConfiguration;\n\t\t\tbuildSettings = {{\n{settings_block(release)}\n\t\t\t}};\n\t\t\tname = Release;\n\t\t}};")
w("/* End XCBuildConfiguration section */\n")

w("/* Begin XCConfigurationList section */")
w(f"\t\t{PROJECT_CONFIG_LIST} /* Build configuration list for PBXProject \"Fit30\" */ = {{\n\t\t\tisa = XCConfigurationList;\n\t\t\tbuildConfigurations = (\n\t\t\t\t{PROJECT_DEBUG} /* Debug */,\n\t\t\t\t{PROJECT_RELEASE} /* Release */,\n\t\t\t);\n\t\t\tdefaultConfigurationIsVisible = 0;\n\t\t\tdefaultConfigurationName = Release;\n\t\t}};")
for name, t in TARGETS.items():
    w(f"\t\t{t['config_list']} /* Build configuration list for PBXNativeTarget \"{name}\" */ = {{\n\t\t\tisa = XCConfigurationList;\n\t\t\tbuildConfigurations = (\n\t\t\t\t{t['debug']} /* Debug */,\n\t\t\t\t{t['release']} /* Release */,\n\t\t\t);\n\t\t\tdefaultConfigurationIsVisible = 0;\n\t\t\tdefaultConfigurationName = Release;\n\t\t}};")
w("/* End XCConfigurationList section */")

w(f"\t}};\n\trootObject = {P} /* Project object */;\n}}\n")

os.makedirs(PROJECT, exist_ok=True)
with open(os.path.join(PROJECT, "project.pbxproj"), "w", encoding="utf-8") as fh:
    fh.write("\n".join(out))

# ---------------------------------------------------------------- shared schemes
def buildable(target):
    t = TARGETS[target]
    return (f'<BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{t["id"]}" '
            f'BuildableName = "{t["product"]}" BlueprintName = "{target}" ReferencedContainer = "container:Fit30.xcodeproj">'
            "</BuildableReference>")


def scheme(target, tests=None, launch=True):
    test_block = ""
    if tests:
        test_block = (f'<Testables><TestableReference skipped = "NO" parallelizable = "YES">{buildable(tests)}</TestableReference></Testables>')
    run = (f'<BuildableProductRunnable runnableDebuggingMode = "0">{buildable(target)}</BuildableProductRunnable>') if launch else ""
    return f"""<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion = "1600" version = "1.7">
   <BuildAction parallelizeBuildables = "YES" buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry buildForTesting = "YES" buildForRunning = "YES" buildForProfiling = "YES" buildForArchiving = "YES" buildForAnalyzing = "YES">
            {buildable(target)}
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv = "YES" shouldAutocreateTestPlan = "YES">
      {test_block}
   </TestAction>
   <LaunchAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" launchStyle = "0" useCustomWorkingDirectory = "NO" ignoresPersistentStateOnLaunch = "NO" debugDocumentVersioning = "YES" debugServiceExtension = "internal" allowLocationSimulation = "YES">
      {run}
   </LaunchAction>
   <ProfileAction buildConfiguration = "Release" shouldUseLaunchSchemeArgsEnv = "YES" savedToolIdentifier = "" useCustomWorkingDirectory = "NO" debugDocumentVersioning = "YES">
      {run}
   </ProfileAction>
   <AnalyzeAction buildConfiguration = "Debug"></AnalyzeAction>
   <ArchiveAction buildConfiguration = "Release" revealArchiveInOrganizer = "YES"></ArchiveAction>
</Scheme>
"""


schemes_dir = os.path.join(PROJECT, "xcshareddata", "xcschemes")
os.makedirs(schemes_dir, exist_ok=True)
with open(os.path.join(schemes_dir, "Fit30.xcscheme"), "w", encoding="utf-8") as fh:
    fh.write(scheme("Fit30", tests="Fit30Tests"))
with open(os.path.join(schemes_dir, "Fit30Watch.xcscheme"), "w", encoding="utf-8") as fh:
    fh.write(scheme("Fit30Watch"))

print(f"Wrote {os.path.relpath(PROJECT, ROOT)} (team: {TEAM or 'not set'}, bundle prefix: {APP_ID})")
