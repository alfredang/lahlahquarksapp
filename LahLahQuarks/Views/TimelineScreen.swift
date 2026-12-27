import SwiftUI

/// The century it took to fill the chart, and the Nobel Prizes along the way.
struct TimelineScreen: View {
    @Environment(AppRouter.self) private var router
    @State private var prizes = false
    @State private var year = 2012.0
    @State private var playing = false
    @State private var path: [Particle] = []

    private var now: Int { Int(year.rounded()) }

    var body: some View {
        NavigationStack(path: $path) {
            ScrollView {
                VStack(spacing: 16) {
                    Picker("Show", selection: $prizes.animation(.smooth)) {
                        Text("Discoveries").tag(false)
                        Text("Nobel Prizes").tag(true)
                    }
                    .pickerStyle(.segmented)
                    if prizes { prizeList } else { player; discoveries }
                }
                .padding(16)
                .readableWidth()
            }
            .background(Theme.background)
            .navigationTitle("Timeline")
            .navigationBarTitleDisplayMode(.inline)
            .navigationDestination(for: Particle.self) { ParticleScreen(particle: $0) }
        }
        .onAppear { if router.demoPrizes { prizes = true; router.demoPrizes = false } }
        .onDisappear { playing = false }
        .task(id: playing) {
            guard playing else { return }
            if now >= 2012 { year = 1896 }
            while playing, year < 2012, !Task.isCancelled {
                try? await Task.sleep(for: .milliseconds(Library.particles.contains { $0.year == now } ? 420 : 45))
                if !Task.isCancelled { year = min(year.rounded() + 1, 2012) }
            }
            if !Task.isCancelled { playing = false }
        }
        .sensoryFeedback(.impact, trigger: Library.particles.count { $0.year <= now })
    }

    // MARK: The chart filling up

    private var player: some View {
        let count = Library.particles.count { $0.year <= now }
        return VStack(spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 0) {
                    Text(String(now)).font(.system(size: 46, weight: .bold).monospacedDigit()).foregroundStyle(Theme.accent).contentTransition(.numericText())
                    Text("\(count) of 17 particles found").font(.subheadline).foregroundStyle(Theme.muted)
                }
                .accessibilityElement(children: .combine)
                Spacer()
                Button { playing.toggle() } label: {
                    Image(systemName: playing ? "pause.fill" : "play.fill").font(.title2).foregroundStyle(Theme.onEmber).frame(width: 60, height: 60).background(Theme.ember, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(playing ? "Pause" : "Play the century")
            }
            Grid(horizontalSpacing: 5, verticalSpacing: 5) {
                ForEach(0..<4, id: \.self) { row in
                    GridRow {
                        ForEach(0..<5, id: \.self) { column in
                            if let particle = Library.particles.first(where: { $0.row == row && $0.column == column }) {
                                let found = particle.year <= now
                                RoundedRectangle(cornerRadius: 10, style: .continuous).fill(found ? particle.family.color : Theme.background)
                                    .overlay { if found { particle.symbolText(size: 18).foregroundStyle(Theme.onEmber).transition(.scale.combined(with: .opacity)) } }
                                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(particle.year == now ? Theme.ember : Theme.hairline, lineWidth: particle.year == now ? 3 : 1))
                                    .scaleEffect(particle.year == now && playing ? 1.12 : 1)
                                    .frame(height: 44)
                                    .animation(.spring(duration: 0.4, bounce: 0.45), value: now)
                            } else { Color.clear.frame(height: 1) }
                        }
                    }
                }
            }
            .accessibilityHidden(true)
            Slider(value: $year, in: 1896...2012, step: 1) { editing in if editing { playing = false } }
                .accessibilityLabel("Year").accessibilityValue(String(now))
        }
        .card()
    }

    private var discoveries: some View {
        VStack(spacing: 10) {
            ForEach(Library.byDiscovery) { particle in
                let found = particle.year <= now, prize = Library.prizes.first { $0.found.contains(particle.id) }
                NavigationLink(value: particle) {
                    HStack(spacing: 14) {
                        Tile(particle: particle, caption: "").frame(width: 58)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(String(particle.year)).font(.subheadline.bold().monospacedDigit()).foregroundStyle(Theme.accent)
                            Text(particle.name).font(.headline).foregroundStyle(Theme.ink)
                            Text(particle.by).font(.caption).foregroundStyle(Theme.muted).lineLimit(2).multilineTextAlignment(.leading)
                        }
                        Spacer(minLength: 0)
                        if let prize {
                            VStack(spacing: 2) {
                                Image(systemName: "medal.fill").font(.title3)
                                Text(String(prize.year)).font(.caption2.bold().monospacedDigit())
                            }
                            .foregroundStyle(Theme.accent)
                            .accessibilityElement(children: .ignore).accessibilityLabel("Nobel Prize \(String(prize.year))")
                        }
                        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Theme.muted)
                    }
                    .card(padding: 12)
                }
                .buttonStyle(TileStyle())
                .opacity(found ? 1 : 0.3)
                .animation(.smooth, value: found)
            }
        }
    }

    private var prizeList: some View {
        VStack(spacing: 12) {
            Text("Nobel Prizes in Physics for finding or explaining the fundamental particles.").font(.subheadline).foregroundStyle(Theme.muted).frame(maxWidth: .infinity, alignment: .leading)
            ForEach(Library.prizes) { prize in
                VStack(alignment: .leading, spacing: 12) {
                    PrizeRow(prize: prize)
                    HStack(spacing: 8) {
                        ForEach(prize.particles) { particle in
                            NavigationLink(value: particle) {
                                HStack(spacing: 5) {
                                    particle.symbolText(size: 18)
                                    if prize.particles.count < 3 { Text(particle.shortName).font(.subheadline.weight(.medium)).lineLimit(1).minimumScaleFactor(0.7) }
                                }
                                .foregroundStyle(Theme.onEmber).padding(.horizontal, 12).frame(minWidth: 48, minHeight: 44)
                                .background(particle.family.color, in: Capsule())
                            }
                            .buttonStyle(TileStyle())
                            .accessibilityLabel(particle.name)
                        }
                    }
                }
                .card()
            }
        }
    }
}
