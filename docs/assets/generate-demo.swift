import AppKit
import ImageIO
import UniformTypeIdentifiers

let width: CGFloat = 900
let height: CGFloat = 520
let output = URL(fileURLWithPath: "docs/assets/ctree-search-scroll-demo.gif")

let background = NSColor(calibratedRed: 0.055, green: 0.067, blue: 0.09, alpha: 1)
let panel = NSColor(calibratedRed: 0.09, green: 0.11, blue: 0.145, alpha: 1)
let foreground = NSColor(calibratedRed: 0.86, green: 0.89, blue: 0.92, alpha: 1)
let muted = NSColor(calibratedRed: 0.48, green: 0.55, blue: 0.62, alpha: 1)
let cyan = NSColor(calibratedRed: 0.31, green: 0.82, blue: 0.86, alpha: 1)
let yellow = NSColor(calibratedRed: 0.96, green: 0.76, blue: 0.32, alpha: 1)
let green = NSColor(calibratedRed: 0.45, green: 0.82, blue: 0.55, alpha: 1)

let regular = NSFont.monospacedSystemFont(ofSize: 20, weight: .regular)
let bold = NSFont.monospacedSystemFont(ofSize: 20, weight: .semibold)
let small = NSFont.monospacedSystemFont(ofSize: 15, weight: .medium)

func text(_ value: String, _ x: CGFloat, _ y: CGFloat, color: NSColor = foreground,
          font: NSFont = regular) {
    value.draw(at: NSPoint(x: x, y: y), withAttributes: [
        .font: font,
        .foregroundColor: color
    ])
}

func roundedRect(_ rect: NSRect, radius: CGFloat, color: NSColor) {
    color.setFill()
    NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius).fill()
}

struct Scene {
    let selected: Int
    let popupPage: Int?
    let shell: Bool
    let search: String?
    let hint: String
    let duration: Double
}

let scenes = [
    Scene(selected: 0, popupPage: nil, shell: false, search: nil, hint: "Search and scroll directories", duration: 2.0),
    Scene(selected: 2, popupPage: nil, shell: false, search: "/click", hint: "/click  search by name", duration: 1.7),
    Scene(selected: 2, popupPage: nil, shell: false, search: nil, hint: "Enter  keep the match", duration: 0.9),
    Scene(selected: 2, popupPage: 0, shell: false, search: nil, hint: "Space  preview children 1–4", duration: 1.7),
    Scene(selected: 2, popupPage: 1, shell: false, search: nil, hint: "PgDown  scroll to children 5–8", duration: 2.0),
    Scene(selected: 2, popupPage: 0, shell: false, search: nil, hint: "Wheel up  scroll back", duration: 1.4),
    Scene(selected: 2, popupPage: 0, shell: false, search: nil, hint: "Click again  enter directory", duration: 1.2),
    Scene(selected: 2, popupPage: nil, shell: true, search: nil, hint: "Enter  change the current shell directory", duration: 2.2),
]

let tree = [
    "~/Projects",
    "├── api-server",
    "├── clickable-tree",
    "├── design-system",
    "└── notes",
]

func makeFrame(_ scene: Scene, overview: Bool) -> CGImage {
    let image = NSImage(size: NSSize(width: width, height: height))
    image.lockFocus()
    background.setFill()
    NSRect(x: 0, y: 0, width: width, height: height).fill()

    roundedRect(NSRect(x: 26, y: 24, width: width - 52, height: height - 48), radius: 14, color: panel)
    NSColor(calibratedWhite: 0.15, alpha: 1).setFill()
    NSRect(x: 26, y: height - 82, width: width - 52, height: 58).fill()
    for (i, color) in [NSColor.systemRed, .systemYellow, .systemGreen].enumerated() {
        color.setFill()
        NSBezierPath(ovalIn: NSRect(x: 48.0 + CGFloat(i * 25), y: height - 60, width: 12, height: 12)).fill()
    }
    text("ctree — interactive directory tree", 145, height - 67, color: muted, font: small)

    if overview {
        roundedRect(NSRect(x: 48, y: 154, width: 390, height: 244), radius: 9, color: background)
        roundedRect(NSRect(x: 458, y: 154, width: 370, height: 244), radius: 9, color: background)
        text("1  SEARCH BY NAME", 72, 354, color: cyan, font: bold)
        text("/click", 72, 304, color: yellow, font: bold)
        text("├── api-server", 72, 263)
        roundedRect(NSRect(x: 65, y: 211, width: 346, height: 38), radius: 5,
                    color: NSColor(calibratedRed: 0.12, green: 0.35, blue: 0.40, alpha: 1))
        text("├── clickable-tree", 72, 219, font: bold)
        text("Enter keeps the match", 72, 176, color: muted, font: small)
        text("2  SCROLL PREVIEW", 482, 354, color: yellow, font: bold)
        text("clickable-tree/", 482, 310, color: foreground)
        text("5–8/8", 747, 314, color: muted, font: small)
        text("├── tests/", 482, 269)
        text("├── Makefile", 482, 235)
        text("└── CHANGELOG.md", 482, 201)
        text("PgDown or mouse wheel", 482, 169, color: muted, font: small)
        text("Find with /    Scroll with PgUp/PgDn or wheel", 58, 78, color: muted, font: small)
    } else if scene.shell {
        text("~/Projects/clickable-tree", 58, height - 132, color: cyan, font: bold)
        text("% pwd", 58, height - 174, color: foreground)
        text("/Users/demo/Projects/clickable-tree", 58, height - 216, color: green)
        text("%", 58, height - 272, color: cyan, font: bold)
        text("✓ current shell directory changed", 58, 92, color: green, font: bold)
    } else {
        for (index, line) in tree.enumerated() {
            let y = height - 132 - CGFloat(index * 42)
            if index == scene.selected {
                roundedRect(NSRect(x: 48, y: y - 6, width: 390, height: 34), radius: 5,
                            color: NSColor(calibratedRed: 0.12, green: 0.35, blue: 0.40, alpha: 1))
            }
            text(line, 58, y, color: index == 0 ? cyan : foreground,
                 font: index == scene.selected ? bold : regular)
        }

        if let page = scene.popupPage {
            roundedRect(NSRect(x: 458, y: 156, width: 370, height: 218), radius: 9,
                        color: NSColor(calibratedRed: 0.075, green: 0.09, blue: 0.12, alpha: 1))
            yellow.setStroke()
            let border = NSBezierPath(roundedRect: NSRect(x: 458, y: 156, width: 370, height: 218),
                                      xRadius: 9, yRadius: 9)
            border.lineWidth = 2
            border.stroke()
            text("clickable-tree/", 482, 332, color: yellow, font: bold)
            text("\(page * 4 + 1)–\(page * 4 + 4)/8", 730, 337, color: muted, font: small)
            let children = page == 0
                ? ["docs/", "shell/", "ctree.c", "README.md"]
                : ["tests/", "Makefile", "LICENSE", "CHANGELOG.md"]
            for (index, child) in children.enumerated() {
                text("\(index == 3 ? "└" : "├")── \(child)", 482, 290 - CGFloat(index * 38))
            }
        }
        text(scene.search ?? "j/k move   / search   PgUp/Dn scroll   Enter cd   q quit",
             58, 78, color: scene.search == nil ? muted : yellow, font: small)
    }

    roundedRect(NSRect(x: 248, y: 28, width: 404, height: 39), radius: 18,
                color: NSColor(calibratedWhite: 0.02, alpha: 0.94))
    let hintWidth = (scene.hint as NSString).size(withAttributes: [.font: small]).width
    text(scene.hint, CGFloat(width) / 2 - hintWidth / 2, 39, color: yellow, font: small)

    image.unlockFocus()
    var rect = NSRect(origin: .zero, size: image.size)
    return image.cgImage(forProposedRect: &rect, context: nil, hints: nil)!
}

guard let destination = CGImageDestinationCreateWithURL(
    output as CFURL, UTType.gif.identifier as CFString, scenes.count, nil
) else { fatalError("Could not create GIF destination") }

CGImageDestinationSetProperties(destination, [
    kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]
] as CFDictionary)

for (index, scene) in scenes.enumerated() {
    CGImageDestinationAddImage(destination, makeFrame(scene, overview: index == 0), [
        kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: scene.duration]
    ] as CFDictionary)
}

guard CGImageDestinationFinalize(destination) else { fatalError("Could not write GIF") }
print("Wrote \(output.path)")
