import SwiftUI

/// A moving picture of one particle, showing what makes it special. Drag it to play with it.
struct ParticleStage: View {
    let particle: Particle
    var anti = false
    var interactive = true
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var pull = CGSize.zero

    /// What the picture shows and what dragging does.
    static func hint(_ particle: Particle) -> String {
        switch (particle.family, particle.id) {
        case (.quark, _): "Its colour charge keeps changing as it swaps gluons. Drag it around."
        case (.lepton, _) where particle.isNeutrino: "It slips through matter and changes type as it goes. Drag to slow it down."
        case (.lepton, _): "Its electric field spreads in every direction. Drag it around."
        case (_, "g"): "Pull the quarks apart and see what happens."
        case (_, "gamma"): "Drag left or right to change the light's wavelength."
        case (_, "h"): "Drag it through the Higgs field."
        default: "It is made, then decays almost at once. Drag to turn it."
        }
    }

    var body: some View {
        StageCanvas(particle: particle, anti: anti, x: pull.width, y: pull.height, paused: reduceMotion)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 8)
                .onChanged { pull = $0.translation }
                .onEnded { _ in withAnimation(.spring(duration: 0.6, bounce: 0.45)) { pull = .zero } }, isEnabled: interactive)
            .accessibilityElement()
            .accessibilityLabel("Animated picture of the \(anti ? particle.antiName : particle.inline)")
            .accessibilityHint(interactive ? Self.hint(particle) : "")
    }
}

private struct StageCanvas: View, @preconcurrency Animatable {
    let particle: Particle
    let anti: Bool
    var x, y: Double
    let paused: Bool

    var animatableData: AnimatablePair<Double, Double> {
        get { .init(x, y) }
        set { x = newValue.first; y = newValue.second }
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 60, paused: paused)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 86_400)
            Canvas { context, size in draw(context, size, paused ? 4.4 : time) }
        }
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize, _ time: Double) {
        let reach = min(size.width, size.height) / 2
        let middle = CGPoint(x: size.width / 2, y: size.height / 2)
        // The particle follows the finger, but never leaves the picture.
        let limit = reach * 0.55, length = max(hypot(x, y), 1), held = min(length, limit) / length
        let at = CGPoint(x: middle.x + x * held, y: middle.y + y * held)
        let radius = reach * (0.2 + 0.2 * particle.massLevel)
        switch particle.family {
        case .quark: quark(context, at, radius, reach, time)
        case .lepton: if particle.isNeutrino { neutrino(context, size, middle, reach, time) } else { lepton(context, at, radius, reach, time) }
        case .higgs: higgs(context, size, at, radius, time)
        case .gauge:
            switch particle.id {
            case "g": gluon(context, size, middle, reach, time)
            case "gamma": photon(context, size, middle, reach, time)
            default: weak(context, middle, radius, reach, time)
            }
        }
    }

    private func name(_ size: Double) -> Text { particle.symbolText(size: size, anti: anti) }

    // MARK: Quark: a colour charge wrapped in a cloud of gluons

    private func quark(_ context: GraphicsContext, _ at: CGPoint, _ radius: Double, _ reach: Double, _ time: Double) {
        let now = ColourCharge.at(time, anti: anti)
        for index in 0..<9 {
            let seed = Double(index), angle = seed / 9 * 2 * .pi + time * 0.25
            let life = (time * 0.55 + seed * 0.37).truncatingRemainder(dividingBy: 1)
            let outer = radius * 1.15 + (reach * 0.95 - radius * 1.15) * (0.35 + 0.65 * sin(life * .pi))
            context.spring(from: at + .polar(angle, radius * 0.9), to: at + .polar(angle, outer), amplitude: reach * 0.045, coils: 4,
                           color: ColourCharge.at(time, offset: index, anti: anti).opacity(0.25 + 0.6 * sin(life * .pi)), width: 2.4, phase: time * 4)
        }
        context.orb(at, radius, now)
        context.label(name(radius * 0.95), at: at)
    }

    // MARK: Charged lepton: a point with an electric field

    private func lepton(_ context: GraphicsContext, _ at: CGPoint, _ radius: Double, _ reach: Double, _ time: Double) {
        let color = anti ? Theme.ember : particle.family.color
        for index in 0..<4 {
            let part = (time * 0.28 + Double(index) / 4).truncatingRemainder(dividingBy: 1), r = radius + (reach * 1.05 - radius) * part
            context.stroke(Path(ellipseIn: CGRect(x: at.x - r, y: at.y - r, width: r * 2, height: r * 2)), with: .color(color.opacity(0.75 * (1 - part))), lineWidth: 2)
        }
        // Field lines point out from positive charges and in to negative ones.
        for index in 0..<12 {
            let angle = Double(index) / 12 * 2 * .pi, part = (time * 0.4 + Double(index % 3) / 3).truncatingRemainder(dividingBy: 1)
            let r = radius * 1.25 + (reach * 0.92 - radius * 1.25) * (anti ? part : 1 - part), tip = at + .polar(angle, r)
            let back = anti ? -1.0 : 1.0, wing = reach * 0.045
            var arrow = Path()
            arrow.move(to: tip + .polar(angle + 0.6 * back + (anti ? 0 : 0), back * wing * 1.4))
            arrow.addLine(to: tip)
            arrow.addLine(to: tip + .polar(angle - 0.6 * back, back * wing * 1.4))
            context.stroke(arrow, with: .color(Theme.accent.opacity(sin(part * .pi))), style: StrokeStyle(lineWidth: 2.4, lineCap: .round, lineJoin: .round))
        }
        context.orb(at, radius, color)
        context.label(name(radius * 0.95), at: at)
    }

    // MARK: Neutrino: passes through matter, changing type

    private func neutrino(_ context: GraphicsContext, _ size: CGSize, _ middle: CGPoint, _ reach: Double, _ time: Double) {
        let gap = reach / 3.6
        for column in -8...8 {
            for row in -3...3 {
                let seed = Double(column * 7 + row * 3)
                let point = CGPoint(x: middle.x + Double(column) * gap + sin(time * 2 + seed) * 2, y: middle.y + Double(row) * gap + cos(time * 2.3 + seed) * 2)
                guard point.x > 0, point.x < size.width else { continue }
                context.dot(point, reach * 0.045, Theme.hairline)
            }
        }
        let tints = [Family.lepton.color, Family.gauge.color, Theme.ember]
        let mix = time * 0.55 + Double(particle.generation), index = Int(mix), tint = tints[index % 3].mix(with: tints[(index + 1) % 3], by: mix - floor(mix))
        let span = size.width + reach
        func place(_ t: Double) -> CGPoint {
            let part = (t * 0.22).truncatingRemainder(dividingBy: 1)
            return CGPoint(x: -reach / 2 + span * (anti ? 1 - part : part), y: middle.y + sin(part * 2 * .pi) * reach * 0.12)
        }
        // Holding it keeps it in the middle, so it can be seen.
        let hold = min(abs(x) + abs(y), 60) / 60, moving = place(time)
        let at = CGPoint(x: moving.x + (middle.x + x * 0.5 - moving.x) * hold, y: moving.y + (middle.y + y * 0.5 - moving.y) * hold)
        for tail in stride(from: 10, through: 1, by: -1) where hold < 0.5 {
            let point = place(time - Double(tail) * 0.06)
            if abs(point.x - at.x) < reach { context.dot(point, reach * 0.17 * (1 - Double(tail) * 0.07), tint.opacity(0.09)) }
        }
        context.orb(at, reach * 0.19, tint, glow: 2.4, opacity: 0.72)
        context.label(name(reach * 0.2), at: at)
    }

    // MARK: Photon: crossed electric and magnetic waves

    private func photon(_ context: GraphicsContext, _ size: CGSize, _ middle: CGPoint, _ reach: Double, _ time: Double) {
        // From long red waves on the left to short violet ones on the right.
        let level = min(max(0.5 + x / (reach * 2.4), 0), 1)
        let spectrum: [UInt32] = [0xD9483B, 0xE8843B, 0xE3BC3F, 0x5FA85B, 0x4C86C6, 0x7E5BB5]
        let position = level * Double(spectrum.count - 1), index = min(Int(position), spectrum.count - 2)
        let color = Color(hex: spectrum[index]).mix(with: Color(hex: spectrum[index + 1]), by: position - Double(index))
        let waves = 2.2 + level * 5.5, width = size.width * 0.94, left = (size.width - width) / 2
        var electric = Path(), magnetic = Path()
        for step in 0...220 {
            let part = Double(step) / 220, envelope = exp(-pow((part - 0.5) * 3.6, 2)), value = sin(part * waves * 2 * .pi - time * 5) * envelope
            let px = left + part * width
            let e = CGPoint(x: px, y: middle.y - value * reach * 0.62), m = CGPoint(x: px + value * reach * 0.3, y: middle.y + value * reach * 0.24)
            if step == 0 { electric.move(to: e); magnetic.move(to: m) } else { electric.addLine(to: e); magnetic.addLine(to: m) }
            if step.isMultiple(of: 6) {
                var stem = Path()
                stem.move(to: CGPoint(x: px, y: middle.y)); stem.addLine(to: e)
                context.stroke(stem, with: .color(color.opacity(0.4)), lineWidth: 1.4)
                var side = Path()
                side.move(to: CGPoint(x: px, y: middle.y)); side.addLine(to: m)
                context.stroke(side, with: .color(Theme.muted.opacity(0.35)), lineWidth: 1.2)
            }
        }
        var axis = Path()
        axis.move(to: CGPoint(x: left, y: middle.y)); axis.addLine(to: CGPoint(x: left + width, y: middle.y))
        context.stroke(axis, with: .color(Theme.hairline), lineWidth: 1.5)
        context.stroke(magnetic, with: .color(Theme.muted.opacity(0.7)), lineWidth: 2)
        context.stroke(electric, with: .color(color), style: StrokeStyle(lineWidth: 4, lineCap: .round, lineJoin: .round))
        context.orb(middle, reach * 0.17, color, glow: 2.6)
        context.label(name(reach * 0.2), at: middle, color: .white)
    }

    // MARK: Gluon: a spring that snaps into two new quarks

    private func gluon(_ context: GraphicsContext, _ size: CGSize, _ middle: CGPoint, _ reach: Double, _ time: Double) {
        let ball = reach * 0.2, stretch = min(hypot(x, y), size.width / 2 - ball * 1.4 - reach * 0.42)
        let breathe = sin(time * 2.2) * reach * 0.04, half = min(reach * 0.5 + breathe + max(stretch, 0) * 0.9, size.width / 2 - ball * 1.2)
        let left = CGPoint(x: middle.x - half, y: middle.y), right = CGPoint(x: middle.x + half, y: middle.y)
        let a = ColourCharge.at(time), b = ColourCharge.at(time, anti: true)
        let snapped = hypot(x, y) > reach * 0.55
        if snapped {
            let inner = max(half - ball * 3.4, ball * 1.15)
            let first = CGPoint(x: middle.x - inner, y: middle.y), second = CGPoint(x: middle.x + inner, y: middle.y)
            context.spring(from: left, to: first, amplitude: reach * 0.08, coils: 5, color: Theme.ember, width: 4, phase: time * 5)
            context.spring(from: second, to: right, amplitude: reach * 0.08, coils: 5, color: Theme.ember, width: 4, phase: time * 5)
            context.orb(first, ball * 0.9, ColourCharge.at(time, anti: true)); context.orb(second, ball * 0.9, ColourCharge.at(time))
            context.label(Text("q\u{0304}").font(.system(size: ball, weight: .bold)), at: first)
            context.label(Text("q").font(.system(size: ball, weight: .bold)), at: second)
            context.label(Text("The link snapped into two new quarks").font(.footnote.weight(.semibold)), at: CGPoint(x: middle.x, y: middle.y + reach * 0.62), color: Theme.ink)
        } else {
            let strain = hypot(x, y) / (reach * 0.55)
            context.spring(from: left, to: right, amplitude: reach * (0.16 - 0.08 * strain), coils: 9, color: Theme.ember.mix(with: Color(hex: 0xC0301C), by: strain), width: 4 + 2 * strain, phase: time * 5)
        }
        context.orb(left, ball, a); context.orb(right, ball, b)
        context.label(Text("q").font(.system(size: ball, weight: .bold)), at: left)
        context.label(Text("q\u{0304}").font(.system(size: ball, weight: .bold)), at: right)
    }

    // MARK: W and Z: heavy, then gone

    private func weak(_ context: GraphicsContext, _ middle: CGPoint, _ radius: Double, _ reach: Double, _ time: Double) {
        let cycle = (time / 3.4).truncatingRemainder(dividingBy: 1), angle = -0.5 + x / 90 + y / 90
        let products = particle.id == "z" ? [("e\u{207B}", Family.lepton.color), ("e\u{207A}", Theme.ember)]
            : anti ? [("e\u{207B}", Family.lepton.color), ("ν\u{0304}", Family.gauge.color)] : [("e\u{207A}", Theme.ember), ("ν", Family.gauge.color)]
        if cycle < 0.5 {
            let part = cycle / 0.5, grow = min(1, part * 4), shake = part > 0.6 ? sin(time * 46) * reach * 0.02 * (part - 0.6) * 2.5 : 0
            let at = CGPoint(x: middle.x + shake, y: middle.y)
            context.orb(at, radius * grow * (1 + 0.04 * sin(time * 7)), particle.family.color, glow: 2.2)
            if grow >= 1 { context.label(particle.id == "w" ? Text(anti ? "W\u{207B}" : "W\u{207A}").font(.system(size: radius * 0.8, weight: .bold)) : name(radius * 0.9), at: at) }
        } else {
            let part = (cycle - 0.5) / 0.5, flash = max(0, 1 - part * 3), ring = radius * (1 + part * 2.4)
            context.stroke(Path(ellipseIn: CGRect(x: middle.x - ring, y: middle.y - ring, width: ring * 2, height: ring * 2)),
                           with: .color(Theme.ember.opacity(max(0, 0.7 - part))), lineWidth: 3)
            if flash > 0 { context.orb(middle, radius * flash, Theme.ember, glow: 2.6) }
            for (index, product) in products.enumerated() {
                let way = angle + (index == 0 ? 0 : .pi), far = reach * 0.78 * (1 - pow(1 - part, 2.2)), at = middle + .polar(way, far)
                var track = Path()
                track.move(to: middle); track.addLine(to: at)
                context.stroke(track, with: .color(product.1.opacity(0.6)), style: StrokeStyle(lineWidth: 3, dash: product.0.hasPrefix("ν") ? [4, 7] : []))
                context.orb(at, reach * 0.15, product.1, opacity: min(1, (1 - part) * 5))
                if part < 0.85 { context.label(Text(product.0).font(.system(size: reach * 0.15, weight: .bold)), at: at) }
            }
        }
    }

    // MARK: Higgs: a ripple in a field that is everywhere

    private func higgs(_ context: GraphicsContext, _ size: CGSize, _ at: CGPoint, _ radius: Double, _ time: Double) {
        let gap = min(size.width, size.height) / 11, columns = Int(size.width / gap / 2) + 1, rows = Int(size.height / gap / 2) + 1
        for column in -columns...columns {
            for row in -rows...rows {
                let point = CGPoint(x: size.width / 2 + Double(column) * gap, y: size.height / 2 + Double(row) * gap)
                let distance = max(point.distance(to: at), 1), wave = sin(distance / gap * 1.5 - time * 3.4), strength = exp(-distance / (gap * 6))
                let push = wave * gap * 0.42 * strength + gap * 0.5 * exp(-distance / (gap * 2))
                let moved = CGPoint(x: point.x + (point.x - at.x) / distance * push, y: point.y + (point.y - at.y) / distance * push)
                context.dot(moved, gap * (0.1 + 0.12 * strength * (1 + wave)), Family.higgs.color.mix(with: Theme.ember, by: strength * 0.8).opacity(0.45 + 0.55 * strength))
            }
        }
        context.orb(at, radius * 0.8, particle.family.color, glow: 2)
        context.label(name(radius * 0.8), at: at)
    }
}

/// Quarks held together by gluons, turning slowly. The second quark of a meson is an antiquark.
struct HadronView: View {
    let kind: Hadron.Kind
    let quarks: [Particle]
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: 1 / 60, paused: reduceMotion)) { timeline in
            let clock = timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 86_400), time = reduceMotion ? 4.4 : clock
            Canvas { context, size in
                let reach = min(size.width, size.height) / 2, middle = CGPoint(x: size.width / 2, y: size.height / 2), count = quarks.count
                let bag = reach * 0.94
                context.orb(middle, bag, Theme.ember, glow: 1, opacity: 0.13)
                context.stroke(Path(ellipseIn: CGRect(x: middle.x - bag, y: middle.y - bag, width: bag * 2, height: bag * 2)), with: .color(Theme.ember.opacity(0.45)), style: StrokeStyle(lineWidth: 2, dash: [5, 7]))
                let places = (0..<count).map { index in
                    middle + .polar(-.pi / 2 + Double(index) / Double(max(count, 1)) * 2 * .pi + time * 0.35, reach * (0.5 + 0.05 * sin(time * 2 + Double(index) * 2)))
                }
                if count > 1 {
                    for place in places { context.spring(from: place, to: middle, amplitude: reach * 0.07, coils: 5, color: Theme.ember, width: 3, phase: time * 5) }
                }
                for (index, quark) in quarks.enumerated() {
                    let anti = kind == .meson && index == 1
                    // A baryon holds one quark of each colour. A meson holds a colour and its anticolour.
                    let radius = reach * (0.2 + 0.08 * quark.massLevel)
                    context.orb(places[index], radius, ColourCharge.at(time, offset: kind == .meson ? 0 : index, anti: anti), glow: 1.6)
                    context.label(quark.symbolText(size: radius, anti: anti), at: places[index])
                }
            }
        }
        .accessibilityElement()
        .accessibilityLabel(quarks.isEmpty ? "Empty. Add quarks." : "Holding " + quarks.enumerated().map { kind == .meson && $0.offset == 1 ? $0.element.antiName : $0.element.name }.joined(separator: ", "))
    }
}
