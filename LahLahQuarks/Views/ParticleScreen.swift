import SwiftUI

/// Everything about one particle: a moving picture, its characteristics, its discovery and its Nobel Prizes.
struct ParticleScreen: View {
    @State private var particle: Particle
    @Environment(\.horizontalSizeClass) private var width
    @State private var anti = false
    @State private var shown = false

    init(particle: Particle) { _particle = State(initialValue: particle) }

    var body: some View {
        ScrollViewReader { scroll in
            ScrollView {
                VStack(spacing: 18) {
                    if width == .regular {
                        HStack(alignment: .top, spacing: 18) {
                            VStack(spacing: 18) { hero; story; relatives }
                            VStack(spacing: 18) { characteristics; discovery; nobel }
                        }
                    } else {
                        hero; characteristics; discovery; nobel; relatives; story
                    }
                    neighbours
                }
                .id("top")
                .padding(16)
                .frame(maxWidth: 1100)
                .frame(maxWidth: .infinity)
            }
            .onChange(of: particle) { withAnimation(.smooth) { scroll.scrollTo("top", anchor: .top) } }
        }
        .background {
            LinearGradient(colors: [particle.family.color.opacity(0.5), Theme.background], startPoint: .top, endPoint: .init(x: 0.5, y: 0.5))
                .background(Theme.background).ignoresSafeArea()
        }
        .navigationTitle(particle.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                ShareLink(item: "\(particle.name): \(particle.summary)\n\nFound in \(particle.year) by \(particle.by).\n\nDid you know? \(particle.fact)") {
                    Label("Share", systemImage: "square.and.arrow.up")
                }
            }
        }
        .onAppear { shown = true }
    }

    private func show(_ next: Particle) {
        withAnimation(.smooth) { particle = next; anti = false }
    }

    // MARK: Hero

    private var hero: some View {
        VStack(alignment: .leading, spacing: 14) {
            ParticleStage(particle: particle, anti: anti)
                .frame(height: width == .regular ? 360 : 280)
                .scaleEffect(shown ? 1 : 0.5).opacity(shown ? 1 : 0)
                .animation(.spring(duration: 0.8, bounce: 0.3), value: shown)
                .id(particle.id)
            Text(ParticleStage.hint(particle)).font(.footnote).foregroundStyle(Theme.muted).frame(maxWidth: .infinity).multilineTextAlignment(.center)
            VStack(alignment: .leading, spacing: 2) {
                Text(anti ? particle.antiName : particle.name).font(.largeTitle.bold()).foregroundStyle(Theme.ink).lineLimit(1).minimumScaleFactor(0.6)
                Text(particle.family == .higgs ? "Scalar boson" : particle.generation == 0 ? particle.family.title : "\(particle.family.title) · \(particle.generationText.lowercased()) generation").font(.subheadline).foregroundStyle(Theme.muted)
            }
            Text(anti ? antiSummary : particle.summary).foregroundStyle(Theme.ink).fixedSize(horizontal: false, vertical: true)
            if !particle.isOwnAntiparticle {
                Picker("Matter or antimatter", selection: $anti.animation(.smooth)) {
                    Text("Matter").tag(false)
                    Text("Antimatter").tag(true)
                }
                .pickerStyle(.segmented)
                .sensoryFeedback(.selection, trigger: anti)
            }
        }
        .card()
    }

    private var antiSummary: String {
        let start = particle.charge == 0 ? "The antimatter twin of the \(particle.inline). It has the same mass."
            : "The antimatter twin of the \(particle.inline), with the same mass and a charge of \(particle.chargeText(anti: true))."
        return particle.antiNote.isEmpty ? start : start + " " + particle.antiNote
    }

    // MARK: Characteristics

    private var characteristics: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Characteristics").font(.title3.bold()).foregroundStyle(Theme.ink)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 10)], spacing: 10) {
                fact("Mass", particle.mass == 0 ? "None" : particle.massText)
                fact("Electric charge", particle.chargeText(anti: anti))
                fact("Spin", particle.spin)
                fact("Colour charge", anti && particle.family == .quark ? "Antired, antigreen or antiblue" : particle.colour)
                fact("Generation", particle.generationText)
                fact("Lifetime", particle.lifetime)
                fact("Antiparticle", anti ? particle.name : particle.antiName)
                if let weight = particle.electronMasses { fact("Same mass as", weight) }
            }
            Text("Forces it takes part in").font(.caption).foregroundStyle(Theme.muted).padding(.top, 4)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 140), spacing: 8)], alignment: .leading, spacing: 8) {
                ForEach(Force.allCases) { force in
                    let feels = particle.forces.contains(force)
                    HStack(spacing: 8) {
                        Image(systemName: feels ? force.symbol : "minus").frame(width: 20)
                        Text(force.title).lineLimit(1).minimumScaleFactor(0.7)
                        Spacer(minLength: 0)
                    }
                    .font(.subheadline.weight(.medium))
                    .foregroundStyle(feels ? Theme.onEmber : Theme.muted)
                    .padding(.horizontal, 12).frame(minHeight: 40)
                    .background(feels ? particle.family.color : Theme.background, in: Capsule())
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel("\(force.title): \(feels ? "yes" : "no")")
                }
            }
            line("wrench.and.screwdriver.fill", "What it does", particle.role).padding(.top, 4)
        }
        .card()
    }

    private func fact(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.caption).foregroundStyle(Theme.muted)
            Text(value).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.ink).lineLimit(3).minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
        .padding(12)
        .background(Theme.background, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
        .accessibilityElement(children: .combine)
    }

    private func line(_ symbol: String, _ title: String, _ text: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: symbol).foregroundStyle(Theme.accent).frame(width: 24)
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(.subheadline.weight(.semibold)).foregroundStyle(Theme.ink)
                Text(text).font(.subheadline).foregroundStyle(Theme.muted).fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    // MARK: Discovery

    private var discovery: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Discovery").font(.title3.bold()).foregroundStyle(Theme.ink)
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(String(particle.year)).font(.system(size: 46, weight: .bold)).foregroundStyle(Theme.accent)
                if let predicted = particle.predictedYear, predicted < particle.year {
                    Text("\(particle.year - predicted) years after it was predicted").font(.subheadline).foregroundStyle(Theme.muted)
                }
            }
            .accessibilityElement(children: .combine)
            line("person.2.fill", "Found by", particle.by)
            line("mappin.and.ellipse", "Where", particle.where)
            line("eye.fill", "How", particle.how)
            if let year = particle.predictedYear, let by = particle.predictedBy { line("lightbulb.fill", year < particle.year ? "Predicted in \(String(year))" : "Named as a quark in \(String(year))", by) }
        }
        .card()
    }

    // MARK: Nobel Prize

    private var nobel: some View {
        let prizes = Library.prizes(for: particle), found = prizes.contains { $0.found.contains(particle.id) }
        return VStack(alignment: .leading, spacing: 14) {
            Label("Nobel Prize in Physics", systemImage: "medal.fill").font(.title3.bold()).foregroundStyle(Theme.ink)
            if !found { Text("No prize was given for finding the \(particle.inline) itself.").font(.subheadline).foregroundStyle(Theme.muted) }
            ForEach(prizes) { PrizeRow(prize: $0, tag: $0.found.contains(particle.id) ? "For this discovery" : "Related work") }
        }
        .card()
    }

    // MARK: Relatives

    @ViewBuilder private var relatives: some View {
        let siblings = Library.siblings(of: particle)
        if !siblings.isEmpty {
            VStack(alignment: .leading, spacing: 14) {
                Text("Across the generations").font(.title3.bold()).foregroundStyle(Theme.ink)
                HStack(alignment: .bottom, spacing: 10) {
                    ForEach(siblings) { sibling in
                        Button { show(sibling) } label: {
                            VStack(spacing: 6) {
                                Text(sibling.massText).font(.caption.weight(.semibold)).foregroundStyle(Theme.muted).lineLimit(1).minimumScaleFactor(0.7)
                                RoundedRectangle(cornerRadius: 6, style: .continuous).fill(sibling == particle ? Theme.ember : Theme.hairline)
                                    .frame(height: shown && !sibling.isNeutrino ? 10 + 80 * sibling.massLevel : 10)
                                    .animation(.spring(duration: 0.7, bounce: 0.3).delay(0.2), value: shown)
                                Tile(particle: sibling).frame(maxWidth: 96)
                            }
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(TileStyle())
                        .disabled(sibling == particle)
                        .accessibilityLabel("\(sibling.name), \(sibling.massText)")
                    }
                }
                Text(particle.isNeutrino ? "The three neutrinos mix, and nobody has measured their separate masses yet." : "Same charge and spin, very different mass. Each step on the bars is a big jump.").font(.footnote).foregroundStyle(Theme.muted)
            }
            .card()
        }
    }

    private var story: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Did you know?", systemImage: "lightbulb.fill").font(.title3.bold()).foregroundStyle(Theme.ink)
            Text(particle.fact).foregroundStyle(Theme.ink).fixedSize(horizontal: false, vertical: true)
        }
        .card()
    }

    private var neighbours: some View {
        let all = Library.particles, index = all.firstIndex(of: particle) ?? 0
        return HStack(spacing: 12) {
            ForEach([-1, 1], id: \.self) { step in
                if all.indices.contains(index + step) {
                    let next = all[index + step]
                    Button { show(next) } label: {
                        HStack(spacing: 8) {
                            if step < 0 { Image(systemName: "chevron.left") }
                            Text(next.name).font(.subheadline.weight(.semibold)).lineLimit(1).minimumScaleFactor(0.7)
                            if step > 0 { Image(systemName: "chevron.right") }
                        }
                        .foregroundStyle(Theme.ink)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(Theme.card, in: Theme.shape)
                        .overlay(Theme.shape.strokeBorder(Theme.hairline))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

struct PrizeRow: View {
    let prize: Prize
    var tag: String?

    var body: some View {
        HStack(alignment: .top, spacing: 14) {
            Text(String(prize.year)).font(.subheadline.bold().monospacedDigit()).foregroundStyle(Theme.onEmber)
                .frame(width: 58, height: 58)
                .background(Family.higgs.color, in: Circle())
                .overlay(Circle().strokeBorder(Theme.onEmber.opacity(0.18), lineWidth: 3).padding(4))
            VStack(alignment: .leading, spacing: 3) {
                if let tag { Text(tag).font(.caption.weight(.semibold)).foregroundStyle(Theme.accent) }
                Text(prize.who).font(.headline).foregroundStyle(Theme.ink).fixedSize(horizontal: false, vertical: true)
                Text(prize.reason).font(.subheadline).foregroundStyle(Theme.muted).fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}
