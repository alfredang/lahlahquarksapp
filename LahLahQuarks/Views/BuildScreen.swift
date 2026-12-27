import SwiftUI

/// Put quarks together and see which particle they make.
struct BuildScreen: View {
    @Environment(AppRouter.self) private var router
    @State private var kind = Hadron.Kind.baryon
    @State private var quarks: [Particle] = ["u", "u", "d"].compactMap(Library.particle)

    private var size: Int { kind == .baryon ? 3 : 2 }
    private var full: Bool { quarks.count == size }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("What to build", selection: $kind) {
                        Text("Three quarks").tag(Hadron.Kind.baryon)
                        Text("Quark + antiquark").tag(Hadron.Kind.meson)
                    }
                    .pickerStyle(.segmented)
                    stage
                    palette
                    if full { result.transition(.move(edge: .bottom).combined(with: .opacity)) }
                    examples
                }
                .padding(16)
                .readableWidth(640)
            }
            .background(Theme.background)
            .navigationTitle("Build a particle")
            .navigationBarTitleDisplayMode(.inline)
        }
        .onChange(of: kind) { withAnimation(.smooth) { quarks = (kind == .baryon ? ["u", "u", "d"] : ["u", "d"]).compactMap(Library.particle) } }
        .onAppear {
            guard let demo = router.demoQuarks else { return }
            router.demoQuarks = nil
            kind = demo.count == 3 ? .baryon : .meson
            Task { quarks = demo.compactMap { Library.particle(String($0)) } }
        }
        .sensoryFeedback(trigger: quarks) { _, new in new.count == size ? .success : .selection }
    }

    private var stage: some View {
        VStack(spacing: 12) {
            HadronView(kind: kind, quarks: quarks).frame(height: 260)
            HStack(spacing: 10) {
                ForEach(0..<size, id: \.self) { index in
                    let quark = quarks.indices.contains(index) ? quarks[index] : nil, anti = kind == .meson && index == 1
                    Button { if quark != nil { withAnimation(.snappy) { _ = quarks.remove(at: index) } } } label: {
                        ZStack {
                            if let quark {
                                VStack(spacing: 0) {
                                    quark.symbolText(size: 24, anti: anti)
                                    Text(quark.chargeText(anti: anti)).font(.caption.weight(.semibold))
                                }
                                .foregroundStyle(Theme.onEmber)
                            } else {
                                Text(anti ? "antiquark" : "quark").font(.caption).foregroundStyle(Theme.muted)
                            }
                        }
                        .frame(maxWidth: 96, minHeight: 58).frame(maxWidth: .infinity)
                        .background(quark == nil ? Theme.background : Family.quark.color, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 14, style: .continuous).strokeBorder(Theme.hairline, style: StrokeStyle(lineWidth: 1.5, dash: quark == nil ? [5, 5] : [])))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(quark.map { "\(anti ? $0.antiName : $0.name). Tap to remove." } ?? "Empty place")
                }
                if full {
                    Text("= \(Particle.chargeText(Library.charge(kind, quarks)))").font(.title3.bold().monospacedDigit()).foregroundStyle(Theme.ink).fixedSize()
                        .accessibilityLabel("Total charge \(Particle.chargeText(Library.charge(kind, quarks)))")
                }
            }
        }
        .card()
    }

    private var palette: some View {
        let anti = kind == .meson && quarks.count == 1
        return VStack(alignment: .leading, spacing: 10) {
            Text(full ? "Tap a quark to start again" : anti ? "Now pick an antiquark" : "Pick a quark").font(.subheadline.weight(.semibold)).foregroundStyle(Theme.muted)
            HStack(spacing: 8) {
                ForEach(Library.quarks) { quark in
                    Button { add(quark) } label: { Tile(particle: quark, anti: anti, caption: quark.shortName) }
                        .buttonStyle(TileStyle())
                        .accessibilityIdentifier("add-\(quark.id)")
                }
            }
        }
    }

    private func add(_ quark: Particle) {
        withAnimation(.spring(duration: 0.4, bounce: 0.3)) { quarks = full ? [quark] : quarks + [quark] }
    }

    private var result: some View {
        let hadron = Library.hadron(kind, quarks), top = quarks.contains { $0.id == "t" }
        return VStack(alignment: .leading, spacing: 12) {
            if let hadron {
                HStack(spacing: 14) {
                    Text(hadron.symbol).font(.title.bold()).foregroundStyle(Theme.onEmber).lineLimit(1).minimumScaleFactor(0.5)
                        .frame(width: 72, height: 72).background(Theme.ember, in: RoundedRectangle(cornerRadius: 18, style: .continuous))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(hadron.name).font(.title2.bold()).foregroundStyle(Theme.ink)
                        Text("\(kind == .baryon ? "Baryon" : "Meson") · \(hadron.mass.formatted(.number.precision(.fractionLength(0)))) MeV").font(.subheadline).foregroundStyle(Theme.muted)
                    }
                }
                Text(hadron.note).foregroundStyle(Theme.ink).fixedSize(horizontal: false, vertical: true)
                share(hadron)
            } else {
                Text(top ? "The top quark will not wait" : "Too rare to have a page").font(.title3.bold()).foregroundStyle(Theme.ink)
                Text(top ? "A top quark decays in about 5 × 10⁻²⁵ seconds. That is too fast for it to settle down with other quarks."
                     : "The rules allow this mix, but it is so heavy that it has hardly been seen, if at all.").foregroundStyle(Theme.ink)
            }
        }
        .card()
        .accessibilityIdentifier("result")
    }

    /// How little of the mass comes from the quarks themselves.
    private func share(_ hadron: Hadron) -> some View {
        let part = min(hadron.quarkMass / hadron.mass, 1), percent = max(Int((part * 100).rounded()), 1)
        return VStack(alignment: .leading, spacing: 6) {
            GeometryReader { box in
                HStack(spacing: 0) {
                    Theme.ember.frame(width: max(box.size.width * part, 4))
                    Family.higgs.color
                }
                .clipShape(Capsule())
            }
            .frame(height: 14).accessibilityHidden(true)
            Text("About \(percent)% of its mass is the quarks. The other \(100 - percent)% is energy, mostly from the strong force.").font(.footnote).foregroundStyle(Theme.muted)
        }
    }

    private var examples: some View {
        let recipes: [(String, String)] = kind == .baryon ? [("Proton", "uud"), ("Neutron", "udd"), ("Lambda", "uds"), ("Omega minus", "sss")]
            : [("Pion", "ud"), ("Kaon", "us"), ("J/psi", "cc"), ("Upsilon", "bb")]
        return VStack(alignment: .leading, spacing: 10) {
            Text("Try these").font(.subheadline.weight(.semibold)).foregroundStyle(Theme.muted)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 130), alignment: .leading)], alignment: .leading, spacing: 8) {
                ForEach(recipes, id: \.1) { name, letters in
                    Chip(title: name) { withAnimation(.spring(duration: 0.4, bounce: 0.3)) { quarks = letters.compactMap { Library.particle(String($0)) } } }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
