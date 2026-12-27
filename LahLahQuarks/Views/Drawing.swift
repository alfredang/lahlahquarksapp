import SwiftUI

/// The three colour charges and their anticolours.
enum ColourCharge {
    static let colours: [Color] = [Color(hex: 0xE0584B), Color(hex: 0x5FA85B), Color(hex: 0x4C86C6)]
    static let anticolours: [Color] = [Color(hex: 0x45B3B3), Color(hex: 0xC765B0), Color(hex: 0xE3BC3F)]

    /// The colour at a moment, changing every 1.6 seconds with a short blend.
    static func at(_ time: Double, offset: Int = 0, anti: Bool = false) -> Color {
        let set = anti ? anticolours : colours, step = time / 1.6, index = Int(step) + offset, part = step - floor(step)
        return set[index % 3].mix(with: set[(index + 1) % 3], by: max(0, (part - 0.75) * 4))
    }
}

extension CGPoint {
    static func + (a: CGPoint, b: CGPoint) -> CGPoint { CGPoint(x: a.x + b.x, y: a.y + b.y) }
    func distance(to other: CGPoint) -> CGFloat { hypot(x - other.x, y - other.y) }
    static func polar(_ angle: Double, _ radius: Double) -> CGPoint { CGPoint(x: cos(angle) * radius, y: sin(angle) * radius) }
}

extension GraphicsContext {
    func dot(_ centre: CGPoint, _ radius: Double, _ color: Color) {
        fill(Path(ellipseIn: CGRect(x: centre.x - radius, y: centre.y - radius, width: radius * 2, height: radius * 2)), with: .color(color))
    }

    /// A soft ball with a highlight and an optional glow.
    func orb(_ centre: CGPoint, _ radius: Double, _ color: Color, glow: Double = 1.9, opacity: Double = 1) {
        if glow > 1 {
            let r = radius * glow
            fill(Path(ellipseIn: CGRect(x: centre.x - r, y: centre.y - r, width: r * 2, height: r * 2)),
                 with: .radialGradient(Gradient(colors: [color.opacity(0.5 * opacity), color.opacity(0)]), center: centre, startRadius: radius * 0.6, endRadius: r))
        }
        fill(Path(ellipseIn: CGRect(x: centre.x - radius, y: centre.y - radius, width: radius * 2, height: radius * 2)),
             with: .radialGradient(Gradient(colors: [color.mix(with: .white, by: 0.55).opacity(opacity), color.opacity(opacity), color.mix(with: .black, by: 0.22).opacity(opacity)]),
                                   center: CGPoint(x: centre.x - radius * 0.35, y: centre.y - radius * 0.4), startRadius: 0, endRadius: radius * 1.5))
    }

    /// The curly line physicists draw for a gluon.
    func spring(from a: CGPoint, to b: CGPoint, amplitude: Double, coils: Int, color: Color, width: Double = 3, phase: Double = 0) {
        let length = max(a.distance(to: b), 1), along = CGPoint(x: (b.x - a.x) / length, y: (b.y - a.y) / length)
        var path = Path()
        let steps = coils * 14
        for step in 0...steps {
            let part = Double(step) / Double(steps), angle = part * Double(coils) * 2 * .pi + phase
            // Coils flatten out at both ends so the line meets each ball.
            let size = amplitude * min(1, min(part, 1 - part) * 6)
            let x = part * length + cos(angle) * size * 0.7, y = sin(angle) * size
            let point = CGPoint(x: a.x + along.x * x - along.y * y, y: a.y + along.y * x + along.x * y)
            if step == 0 { path.move(to: point) } else { path.addLine(to: point) }
        }
        stroke(path, with: .color(color), style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
    }

    func label(_ text: Text, at point: CGPoint, color: Color = Theme.onEmber) {
        draw(text.foregroundStyle(color), at: point)
    }
}
