import AppKit
import ImageIO
import UniformTypeIdentifiers

// Renders the LahLah Quarks icon in the LahLah family style (same paper, white disc and ember ring
// as LahLah Card, PDF, Sketch, Voice, Video and Wiki), with three quarks
// joined by gluons in the centre.
//
// Usage (from the repo root): swift scripts/icon/make_icon.swift [android repo]
// Writes the iPhone/iPad icon and in-app logo, then Android's art when that repo exists.

let space = CGColorSpace(name: CGColorSpace.sRGB)!
func color(_ r: CGFloat, _ g: CGFloat, _ b: CGFloat, _ a: CGFloat = 1) -> CGColor {
    CGColor(colorSpace: space, components: [r, g, b, a])!
}
let ink = color(0.11, 0.106, 0.098)
let ember = color(0.91, 0.455, 0.231)
let white = color(1, 1, 1)

enum Style {
    case square      // opaque, full bleed: App Store, Play Store, website
    case rounded     // the macOS icon grid: an 824pt rounded shape in the 1024pt canvas
    case tile        // the rounded shape without its margin: Windows and the in-app logo
    case layer       // no paper, inside Android's adaptive-icon safe area
    case monochrome  // the layer as one colour, for Android's themed icons
}

/// App Store icons must have no alpha channel.
func render(size: Int, style: Style) -> CGImage {
    let alpha: CGImageAlphaInfo = style == .square ? .noneSkipLast : .premultipliedLast
    let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0,
                            space: space, bitmapInfo: alpha.rawValue)!
    // Everything is drawn on a 1024 grid, origin at the bottom left.
    context.scaleBy(x: CGFloat(size) / 1024, y: CGFloat(size) / 1024)

    if style == .rounded {
        context.addPath(CGPath(roundedRect: CGRect(x: 100, y: 100, width: 824, height: 824),
                               cornerWidth: 185, cornerHeight: 185, transform: nil))
        context.clip()
    } else if style == .tile {
        context.addPath(CGPath(roundedRect: CGRect(x: 0, y: 0, width: 1024, height: 1024),
                               cornerWidth: 230, cornerHeight: 230, transform: nil))
        context.clip()
    }

    if style == .square || style == .rounded || style == .tile {
        let paper = CGGradient(colorsSpace: space,
                               colors: [color(0.985, 0.978, 0.958), color(0.925, 0.912, 0.878)] as CFArray,
                               locations: [0, 1])!
        context.drawLinearGradient(paper, start: CGPoint(x: 0, y: 1024), end: CGPoint(x: 1024, y: 0), options: [])
    }
    if style != .square && style != .tile {
        let scale: CGFloat = style == .rounded ? 0.8 : 0.74
        context.translateBy(x: 512, y: 512)
        context.scaleBy(x: scale, y: scale)
        context.translateBy(x: -512, y: -512)
    }

    let mono = style == .monochrome
    let accent = mono ? ink : ember
    let centre = CGPoint(x: 512, y: 512)
    let radius: CGFloat = 390

    // The white disc with a soft shadow, then the ember ring.
    if !mono {
        context.saveGState()
        context.setShadow(offset: CGSize(width: 0, height: -14 * CGFloat(size) / 1024),
                          blur: 40 * CGFloat(size) / 1024, color: color(0, 0, 0, 0.2))
        context.setFillColor(white)
        context.addArc(center: centre, radius: radius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        context.fillPath()
        context.restoreGState()
    }
    context.setStrokeColor(accent)
    context.setLineWidth(52)
    context.addArc(center: centre, radius: radius - 26, startAngle: 0, endAngle: .pi * 2, clockwise: false)
    context.strokePath()

    // Three quarks in a triangle, each tied to the middle by a curly gluon line.
    func dot(_ centre: CGPoint, _ radius: CGFloat, _ fill: CGColor) {
        context.setFillColor(fill)
        context.addArc(center: centre, radius: radius, startAngle: 0, endAngle: .pi * 2, clockwise: false)
        context.fillPath()
    }
    let places = [CGFloat.pi / 2, .pi * 7 / 6, .pi * 11 / 6].map { CGPoint(x: centre.x + cos($0) * 200, y: centre.y - 14 + sin($0) * 200) }
    context.setStrokeColor(ink)
    context.setLineWidth(24)
    context.setLineCap(.round)
    context.setLineJoin(.round)
    for index in 0..<3 {
        let a = places[index], b = places[(index + 1) % 3], length = hypot(b.x - a.x, b.y - a.y)
        let along = CGPoint(x: (b.x - a.x) / length, y: (b.y - a.y) / length)
        for step in 0...240 {
            // Between the two balls only, flat at both ends so the line meets each one squarely.
            let part = CGFloat(step) / 240, wave = sin(part * 2 * 2 * .pi) * 34 * min(1, min(part, 1 - part) * 7), reach = 66 + part * (length - 132)
            let point = CGPoint(x: a.x + along.x * reach - along.y * wave, y: a.y + along.y * reach + along.x * wave)
            if step == 0 { context.move(to: point) } else { context.addLine(to: point) }
        }
        context.strokePath()
    }
    for (index, place) in places.enumerated() {
        dot(place, 84, index == 0 ? accent : ink)
    }
    return context.makeImage()!
}

func png(_ image: CGImage) -> Data {
    let data = NSMutableData()
    let destination = CGImageDestinationCreateWithData(data, UTType.png.identifier as CFString, 1, nil)!
    CGImageDestinationAddImage(destination, image, nil)
    CGImageDestinationFinalize(destination)
    return data as Data
}

func write(_ data: Data, to path: String) {
    let url = URL(fileURLWithPath: path)
    try! FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
    try! data.write(to: url)
    print("Wrote \(path)")
}

/// The 1024x500 Google Play feature graphic: the icon's disc beside the name.
func featureGraphic() -> CGImage {
    let context = CGContext(data: nil, width: 1024, height: 500, bitsPerComponent: 8, bytesPerRow: 0,
                            space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
    let paper = CGGradient(colorsSpace: space,
                           colors: [color(0.985, 0.978, 0.958), color(0.925, 0.912, 0.878)] as CFArray,
                           locations: [0, 1])!
    context.drawLinearGradient(paper, start: CGPoint(x: 0, y: 500), end: CGPoint(x: 1024, y: 0), options: [])
    // The layer keeps the disc inside the middle 58% of its square, so draw it larger than it looks.
    context.interpolationQuality = .high
    context.draw(render(size: 1024, style: .layer), in: CGRect(x: -70, y: -30, width: 560, height: 560))
    func line(_ text: String, font: String, size: CGFloat, color: CGColor, y: CGFloat) {
        let string = NSAttributedString(string: text, attributes: [
            .font: NSFont(name: font, size: size)!, .foregroundColor: NSColor(cgColor: color)!])
        context.textPosition = CGPoint(x: 440, y: y)
        CTLineDraw(CTLineCreateWithAttributedString(string), context)
    }
    line("LahLah Quarks", font: "HelveticaNeue-Bold", size: 60, color: ink, y: 252)
    line("The smallest things there are", font: "HelveticaNeue", size: 29, color: color(0.36, 0.35, 0.33), y: 194)
    return context.makeImage()!
}

// iOS rounds the icon itself, so it is an opaque square.
let assets = "LahLahQuarks/Resources/Assets.xcassets"
write(png(render(size: 1024, style: .square)), to: "\(assets)/AppIcon.appiconset/AppIcon-1024.png")
write(png(render(size: 512, style: .tile)), to: "\(assets)/Logo.imageset/logo.png")

let arguments = CommandLine.arguments.dropFirst()
let android = arguments.first ?? "../../Android/lahlahquarksapp"
if FileManager.default.fileExists(atPath: android) {
    let drawable = "\(android)/app/src/main/res/drawable-nodpi"
    write(png(render(size: 432, style: .layer)), to: "\(drawable)/ic_launcher_foreground.png")
    write(png(render(size: 432, style: .monochrome)), to: "\(drawable)/ic_launcher_monochrome.png")
    write(png(render(size: 512, style: .tile)), to: "\(drawable)/logo.png")
    write(png(render(size: 512, style: .square)), to: "\(android)/store/play-icon-512.png")
    write(png(featureGraphic()), to: "\(android)/store/feature-graphic.png")
}
