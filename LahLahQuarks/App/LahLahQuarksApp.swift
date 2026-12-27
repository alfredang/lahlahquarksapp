import SwiftUI

@main
struct LahLahQuarksApp: App {
    @AppStorage(Appearance.key) private var appearance = Appearance.light

    var body: some Scene {
        WindowGroup {
            RootView().background(WindowAppearance(appearance: appearance))
        }
    }
}

/// Where the app is, shared by the screens.
@MainActor @Observable
final class AppRouter {
    enum Tab: String, Hashable { case chart, build, timeline, quiz, more }

    var tab = Tab.chart
    /// Particles opened from the chart.
    var path: [Particle] = []
    /// Set by the debug launch hook only.
    var demoMode: String?
    var demoQuarks: String?
    var demoPrizes = false
}

struct RootView: View {
    @State private var router = AppRouter()

    var body: some View {
        TabView(selection: $router.tab) {
            Tab("Particles", systemImage: "square.grid.3x3.fill", value: AppRouter.Tab.chart) { ChartScreen() }
            Tab("Build", systemImage: "circle.hexagongrid.fill", value: AppRouter.Tab.build) { BuildScreen() }
            Tab("Timeline", systemImage: "clock.arrow.circlepath", value: AppRouter.Tab.timeline) { TimelineScreen() }
            Tab("Quiz", systemImage: "gamecontroller.fill", value: AppRouter.Tab.quiz) { QuizScreen() }
            Tab("More", systemImage: "ellipsis.circle.fill", value: AppRouter.Tab.more) { MoreScreen() }
        }
        .tint(Theme.accent)
        .environment(router)
    }

    init() {
        #if DEBUG
        // LLQ_SCREEN opens a screen directly for tests and screenshots: "particle:t", "build:duu", "timeline:nobel", "quiz", "more".
        // LLQ_MODE picks a chart mode: charge, mass, forces or antimatter.
        let router = AppRouter(), environment = ProcessInfo.processInfo.environment
        router.demoMode = environment["LLQ_MODE"]
        if let value = environment["LLQ_SCREEN"] {
            let parts = value.split(separator: ":", maxSplits: 1).map(String.init)
            switch parts[0] {
            case "particle": if let particle = Library.particle(parts.last ?? "") { router.path = [particle] }
            case "build": router.tab = .build; router.demoQuarks = parts.count > 1 ? parts[1] : nil
            case "timeline": router.tab = .timeline; router.demoPrizes = parts.count > 1
            default: router.tab = AppRouter.Tab(rawValue: parts[0]) ?? .chart
            }
        }
        _router = State(initialValue: router)
        #endif
    }
}
