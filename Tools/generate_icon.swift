// Renders the Fit30 app icon (1024×1024 PNG). Run: swift Tools/generate_icon.swift <output.png>
import AppKit

let size = 1024
let output = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon-1024.png"
guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: size, pixelsHigh: size, bitsPerSample: 8, samplesPerPixel: 4,
                                 hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
      let context = NSGraphicsContext(bitmapImageRep: rep) else { fatalError("context") }
NSGraphicsContext.current = context
let cg = context.cgContext
let rect = CGRect(x: 0, y: 0, width: size, height: size)

// Background: deep charcoal with an orange radial glow (no transparency for iOS icons).
cg.setFillColor(NSColor(srgbRed: 0.04, green: 0.04, blue: 0.05, alpha: 1).cgColor)
cg.fill(rect)
let colors = [NSColor(srgbRed: 1, green: 0.42, blue: 0, alpha: 1).cgColor, NSColor(srgbRed: 0.88, green: 0.31, blue: 0, alpha: 0.0).cgColor] as CFArray
let gradient = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(), colors: colors, locations: [0, 1])!
cg.drawRadialGradient(gradient, startCenter: CGPoint(x: 512, y: 600), startRadius: 0, endCenter: CGPoint(x: 512, y: 600), endRadius: 620, options: [])

// Ring
cg.setLineWidth(56)
cg.setStrokeColor(NSColor.white.withAlphaComponent(0.18).cgColor)
cg.strokeEllipse(in: rect.insetBy(dx: 150, dy: 150))
cg.setStrokeColor(NSColor.white.cgColor)
cg.setLineCap(.round)
cg.addArc(center: CGPoint(x: 512, y: 512), radius: 362, startAngle: .pi / 2, endAngle: .pi / 2 - 2 * .pi * 0.78, clockwise: true)
cg.strokePath()

// "30"
let paragraph = NSMutableParagraphStyle()
paragraph.alignment = .center
let font = NSFont.systemFont(ofSize: 360, weight: .black)
let attributes: [NSAttributedString.Key: Any] = [.font: font, .foregroundColor: NSColor.white, .paragraphStyle: paragraph, .kern: -12]
let text = NSAttributedString(string: "30", attributes: attributes)
let textSize = text.size()
text.draw(in: CGRect(x: 0, y: (CGFloat(size) - textSize.height) / 2 - 10, width: CGFloat(size), height: textSize.height))

// Flame symbol above the number
if let symbol = NSImage(systemSymbolName: "flame.fill", accessibilityDescription: nil)?
    .withSymbolConfiguration(NSImage.SymbolConfiguration(pointSize: 120, weight: .bold)) {
    let tinted = NSImage(size: symbol.size, flipped: false) { r in
        symbol.draw(in: r)
        NSColor(srgbRed: 1, green: 0.62, blue: 0.25, alpha: 1).set()
        r.fill(using: .sourceAtop)
        return true
    }
    let w = tinted.size.width, h = tinted.size.height
    tinted.draw(in: CGRect(x: 512 - w / 2, y: 690, width: w, height: h))
}

NSGraphicsContext.current = nil
guard let data = rep.representation(using: .png, properties: [:]) else { fatalError("png") }
try data.write(to: URL(fileURLWithPath: output))
print("Wrote \(output)")
