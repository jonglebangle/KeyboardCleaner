import AppKit

// Create app icon: keyboard with sparkles on a gradient background
let size = NSSize(width: 1024, height: 1024)
let image = NSImage(size: size, flipped: false) { rect in
    // Background: rounded rect with gradient
    let bgPath = NSBezierPath(roundedRect: rect.insetBy(dx: 40, dy: 40), xRadius: 180, yRadius: 180)
    let gradient = NSGradient(
        starting: NSColor(red: 0.2, green: 0.5, blue: 1.0, alpha: 1.0),
        ending: NSColor(red: 0.4, green: 0.2, blue: 0.9, alpha: 1.0)
    )!
    gradient.draw(in: bgPath, angle: -45)

    // Draw keyboard body
    let kbRect = NSRect(x: 180, y: 320, width: 664, height: 384)
    let kbPath = NSBezierPath(roundedRect: kbRect, xRadius: 40, yRadius: 40)
    NSColor.white.withAlphaComponent(0.95).setFill()
    kbPath.fill()

    // Shadow for keyboard
    NSColor.black.withAlphaComponent(0.1).setFill()
    let shadowRect = NSRect(x: 180, y: 310, width: 664, height: 20)
    NSBezierPath(roundedRect: shadowRect, xRadius: 10, yRadius: 10).fill()

    // Draw key rows
    let keyColor = NSColor(red: 0.88, green: 0.9, blue: 0.95, alpha: 1.0)
    let keyRadius: CGFloat = 8

    // Row 1 (top) - 10 keys
    let row1Y: CGFloat = 620
    for i in 0..<10 {
        let x = CGFloat(210 + i * 62)
        let keyRect = NSRect(x: x, y: row1Y, width: 50, height: 50)
        keyColor.setFill()
        NSBezierPath(roundedRect: keyRect, xRadius: keyRadius, yRadius: keyRadius).fill()
    }

    // Row 2 - 10 keys
    let row2Y: CGFloat = 556
    for i in 0..<10 {
        let x = CGFloat(210 + i * 62)
        let keyRect = NSRect(x: x, y: row2Y, width: 50, height: 50)
        keyColor.setFill()
        NSBezierPath(roundedRect: keyRect, xRadius: keyRadius, yRadius: keyRadius).fill()
    }

    // Row 3 - 9 keys
    let row3Y: CGFloat = 492
    for i in 0..<9 {
        let x = CGFloat(230 + i * 62)
        let keyRect = NSRect(x: x, y: row3Y, width: 50, height: 50)
        keyColor.setFill()
        NSBezierPath(roundedRect: keyRect, xRadius: keyRadius, yRadius: keyRadius).fill()
    }

    // Row 4 - spacebar
    let spaceRect = NSRect(x: 340, y: 428, width: 340, height: 50)
    keyColor.setFill()
    NSBezierPath(roundedRect: spaceRect, xRadius: keyRadius, yRadius: keyRadius).fill()

    // Modifier keys on spacebar row
    let modLeft = NSRect(x: 210, y: 428, width: 110, height: 50)
    let modRight = NSRect(x: 700, y: 428, width: 110, height: 50)
    keyColor.setFill()
    NSBezierPath(roundedRect: modLeft, xRadius: keyRadius, yRadius: keyRadius).fill()
    NSBezierPath(roundedRect: modRight, xRadius: keyRadius, yRadius: keyRadius).fill()

    // Draw sparkle symbols ✨
    let sparkleAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 120, weight: .regular),
        .foregroundColor: NSColor.white
    ]

    // Top-right sparkle
    let sparkle1 = NSAttributedString(string: "✨", attributes: sparkleAttrs)
    sparkle1.draw(at: NSPoint(x: 680, y: 160))

    // Top-left smaller sparkle
    let smallSparkleAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 70, weight: .regular),
        .foregroundColor: NSColor.white.withAlphaComponent(0.8)
    ]
    let sparkle2 = NSAttributedString(string: "✨", attributes: smallSparkleAttrs)
    sparkle2.draw(at: NSPoint(x: 160, y: 200))

    // Lock icon on keyboard center
    let lockAttrs: [NSAttributedString.Key: Any] = [
        .font: NSFont.systemFont(ofSize: 60, weight: .bold),
        .foregroundColor: NSColor(red: 0.3, green: 0.4, blue: 0.9, alpha: 0.7)
    ]
    let lock = NSAttributedString(string: "🔒", attributes: lockAttrs)
    lock.draw(at: NSPoint(x: 480, y: 520))

    return true
}

// Convert to icns
guard let tiffData = image.tiffRepresentation,
      let bitmap = NSBitmapImageRep(data: tiffData),
      let pngData = bitmap.representation(using: .png, properties: [:]) else {
    print("❌ Failed to create image data")
    exit(1)
}

// Save as PNG first
let pngPath = "/Users/jongle._.e/KeyboardCleaner/AppIcon.png"
try! pngData.write(to: URL(fileURLWithPath: pngPath))

// Create iconset and generate icns
let iconsetPath = "/Users/jongle._.e/KeyboardCleaner/AppIcon.iconset"
let fm = FileManager.default
try? fm.removeItem(atPath: iconsetPath)
try! fm.createDirectory(atPath: iconsetPath, withIntermediateDirectories: true)

let sizes: [(String, Int)] = [
    ("icon_16x16", 16),
    ("icon_16x16@2x", 32),
    ("icon_32x32", 32),
    ("icon_32x32@2x", 64),
    ("icon_128x128", 128),
    ("icon_128x128@2x", 256),
    ("icon_256x256", 256),
    ("icon_256x256@2x", 512),
    ("icon_512x512", 512),
    ("icon_512x512@2x", 1024),
]

for (name, px) in sizes {
    let resized = NSImage(size: NSSize(width: px, height: px))
    resized.lockFocus()
    image.draw(in: NSRect(x: 0, y: 0, width: px, height: px))
    resized.unlockFocus()

    guard let tiff = resized.tiffRepresentation,
          let bmp = NSBitmapImageRep(data: tiff),
          let png = bmp.representation(using: .png, properties: [:]) else { continue }

    try! png.write(to: URL(fileURLWithPath: "\(iconsetPath)/\(name).png"))
}

print("✅ Iconset 생성 완료, iconutil로 icns 변환 중...")
