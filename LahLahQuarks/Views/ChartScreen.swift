import SwiftUI

/// Ways to look at the chart.
enum ChartMode: String, CaseIterable, Identifiable {
    case families, charge, mass, forces, antimatter
    var id: Self { self }
    var title: String { rawValue.capitalized }
    var symbol: String {
        switch self {
        case .families: "square.grid.2x2.fill"
        case .charge: "plus.forwardslash.minus"
        case .mass: "scalemass.fill"
        case .forces: "link"
        case .antimatter: "circle.lefthalf.filled"
        }
    }
}

/// The Standard Model: three generations of quarks and leptons, the gauge bosons and the Higgs.
struct ChartScreen: View {
    @Environment(AppRouter.self) private var router
    @State private var mode = ChartMode.families
    @State private var force = Force.strong
    @State private var generation: Int?
    @State private var shown = false

    var body: some View {
        @Bindable var router = router
        NavigationStack(path: $router.path) {
            ScrollView {
                VStack(spacing: 16) {
                    ScrollViewReader { bar in ScrollView(.horizontal) {
                        HStack(spacing: 8) {
                            ForEach(ChartMode.allCases) { item in
                                Chip(title: item.title, symbol: item.symbol, selected: mode == item) { withAnimation(.smooth) { mode = item; generation = nil } }.id(item)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .scrollIndicators(.hidden)
                    .onChange(of: mode) { withAnimation(.smooth) { bar.scrollTo(mode, anchor: .center) } }
                    }
                    .padding(.horizontal, -16)
                    chart
                    info
                }
                .padding(16)
                .readableWidth(780)
            }
            .background(Theme.background)
            .navigationTitle("LahLah Quarks")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Particle.self) { ParticleScreen(particle: $0) }
        }
        .sensoryFeedback(.selection, trigger: mode)
        .sensoryFeedback(.selection, trigger: generation)
        .onAppear {
            if let demo = router.demoMode.flatMap(ChartMode.init) { mode = demo; router.demoMode = nil }
            withAnimation(.spring(duration: 0.7, bounce: 0.3)) { shown = true }
        }
    }

    // MARK: Chart

    private var chart: some View {
        Grid(horizontalSpacing: 6, verticalSpacing: 6) {
            GridRow {
                ForEach(1...3, id: \.self) { number in
                    Button { withAnimation(.smooth) { generation = generation == number ? nil : number } } label: {
                        VStack(spacing: 0) {
                            Text(["I", "II", "III"][number - 1]).font(.headline)
                            Text("generation").font(.caption2).lineLimit(1).minimumScaleFactor(0.6)
                        }
                        .foregroundStyle(generation == number ? Theme.onEmber : Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 46)
                        .background(generation == number ? Theme.ember : Theme.card, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                        .overlay(RoundedRectangle(cornerRadius: 12, style: .continuous).strokeBorder(Theme.hairline))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Generation \(number)")
                    .accessibilityAddTraits(generation == number ? .isSelected : [])
                }
                ForEach(["Gauge bosons", "Higgs boson"], id: \.self) { Text($0).font(.caption.weight(.semibold)).multilineTextAlignment(.center).foregroundStyle(Theme.muted).lineLimit(2).minimumScaleFactor(0.7).frame(maxWidth: .infinity) }
            }
            ForEach(0..<4, id: \.self) { row in
                GridRow {
                    ForEach(0..<5, id: \.self) { column in
                        if let particle = Library.particles.first(where: { $0.row == row && $0.column == column }) {
                            NavigationLink(value: particle) { tile(particle) }
                                .buttonStyle(TileStyle())
                                .accessibilityIdentifier("tile-\(particle.id)")
                                .scaleEffect(shown ? 1 : 0.3).opacity(shown ? 1 : 0)
                                .animation(.spring(duration: 0.55, bounce: 0.35).delay(Double(row + column) * 0.05), value: shown)
                        } else {
                            Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                        }
                    }
                }
            }
        }
    }

    private func tile(_ particle: Particle) -> some View {
        let anti = mode == .antimatter
        let look = look(particle)
        return Tile(particle: particle, anti: anti, fill: look.fill, ink: look.ink, caption: look.caption)
            .opacity(look.dim ? 0.28 : 1)
    }

    private func look(_ particle: Particle) -> (fill: Color, ink: Color, caption: String?, dim: Bool) {
        let dim = generation != nil && particle.generation != generation
        switch mode {
        case .families, .antimatter: return (particle.family.color, Theme.onEmber, nil, dim)
        case .charge:
            let fill = particle.id == "w" ? Theme.ember : particle.charge > 0 ? Color(hex: 0xF4A67C) : particle.charge < 0 ? Color(hex: 0x9CC3E6) : Color(hex: 0xDAD6CB)
            return (fill, Theme.onEmber, particle.id == "w" ? "±1" : particle.chargeText(), dim)
        case .mass:
            let level = particle.massLevel
            return (particle.mass == 0 ? Color(hex: 0xDAD6CB) : Theme.heat(level), level > 0.68 ? .white : Theme.onEmber, particle.mass == 0 ? "No mass" : particle.massText.replacingOccurrences(of: "Under ", with: "< "), dim)
        case .forces:
            let feels = particle.forces.contains(force), carries = force.carriers.contains(particle.id)
            return (carries ? Theme.ember : particle.family.color, Theme.onEmber, carries ? "Carrier" : nil, dim || !feels)
        }
    }

    // MARK: Explanation under the chart

    @ViewBuilder private var info: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let generation {
                Text("\(["First", "Second", "Third"][generation - 1]) generation").font(.title3.bold()).foregroundStyle(Theme.ink)
                note(["Everything you can touch is made from this column: up and down quarks in the nucleus, and electrons around it.",
                      "Heavier copies of the first generation. They decay quickly, so you meet them only in cosmic rays and colliders.",
                      "The heaviest copies, and the last to be found. Nobody knows why nature stops at three generations."][generation - 1])
            } else {
                switch mode {
                case .families:
                    Text("Everything is made of these").font(.title3.bold()).foregroundStyle(Theme.ink)
                    note("17 fundamental particles, which nobody has ever split. Tap one to meet it, or tap I, II or III to see a generation.")
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 230), alignment: .leading)], alignment: .leading, spacing: 10) {
                        ForEach(Family.allCases) { legend($0.color, $0.plural, $0.about) }
                    }
                case .charge:
                    Text("Electric charge").font(.title3.bold()).foregroundStyle(Theme.ink)
                    note("Quarks are the only particles with part of a charge. In a proton, two up quarks and one down quark add up to exactly +1.")
                    HStack(spacing: 18) { swatch(Color(hex: 0xF4A67C), "Positive"); swatch(Color(hex: 0x9CC3E6), "Negative"); swatch(Color(hex: 0xDAD6CB), "None") }
                case .mass:
                    Text("Mass").font(.title3.bold()).foregroundStyle(Theme.ink)
                    note("The top quark has about 338,000 times the mass of an electron. A proton is 938 MeV, just under 1 GeV.")
                    HStack(spacing: 10) {
                        Text("Light").font(.caption)
                        LinearGradient(colors: [Theme.heat(0), Theme.heat(0.5), Theme.heat(1)], startPoint: .leading, endPoint: .trailing).frame(height: 12).clipShape(Capsule())
                        Text("Heavy").font(.caption)
                    }
                    .foregroundStyle(Theme.muted).accessibilityHidden(true)
                case .forces:
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), alignment: .leading)], alignment: .leading, spacing: 8) {
                        ForEach(Force.allCases) { item in Chip(title: item.title, symbol: item.symbol, selected: force == item) { withAnimation(.smooth) { force = item } } }
                    }
                    note(force.about)
                case .antimatter:
                    Text("Mirror twins").font(.title3.bold()).foregroundStyle(Theme.ink)
                    note("Every quark and lepton has an antiparticle with the same mass and the opposite charge. When the two meet, both vanish in a flash of energy.")
                    note("The photon, the Z and the Higgs are their own antiparticles.")
                }
            }
        }
        .card()
        .animation(.smooth, value: mode)
    }

    private func note(_ text: String) -> some View { Text(text).foregroundStyle(Theme.ink).fixedSize(horizontal: false, vertical: true) }

    private func legend(_ color: Color, _ title: String, _ text: String) -> some View {
        HStack(spacing: 10) {
            RoundedRectangle(cornerRadius: 7, style: .continuous).fill(color).frame(width: 26, height: 26)
            VStack(alignment: .leading, spacing: 0) {
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.ink)
                Text(text).font(.caption).foregroundStyle(Theme.muted)
            }
        }
        .accessibilityElement(children: .combine)
    }
    private func swatch(_ color: Color, _ title: String) -> some View {
        HStack(spacing: 6) { Circle().fill(color).frame(width: 14, height: 14); Text(title).font(.subheadline).foregroundStyle(Theme.muted) }
    }
}

/// One square of the chart. Text scales with the square.
struct Tile: View {
    let particle: Particle
    var anti = false
    var fill: Color?
    var ink = Theme.onEmber
    var caption: String?

    var body: some View {
        GeometryReader { box in
            let side = box.size.width
            VStack(spacing: side * 0.02) {
                particle.symbolText(size: side * 0.4, anti: anti).frame(height: side * 0.46)
                if caption != "" { Text(caption ?? (anti && !particle.isOwnAntiparticle ? particle.shortAntiName : particle.shortName))
                    .font(.system(size: max(side * 0.145, 10), weight: .semibold)).multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.7)
                    .frame(height: side * 0.34, alignment: .top) }
            }
            .padding(.horizontal, 3)
            .frame(width: side, height: box.size.height)
        }
        .foregroundStyle(ink)
        .aspectRatio(0.92, contentMode: .fit)
        .background(fill ?? particle.family.color, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(anti && !particle.isOwnAntiparticle ? particle.antiName : particle.name)\(caption.map { $0.isEmpty ? "" : ", \($0)" } ?? "")")
        .accessibilityAddTraits(.isButton)
    }
}

struct TileStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.scaleEffect(configuration.isPressed ? 0.92 : 1).animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}
