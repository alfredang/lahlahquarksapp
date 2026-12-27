import SwiftUI

struct QuizQuestion: Equatable {
    enum Kind: CaseIterable { case picture, family, generation, charge, year, carrier, heaviest, prize, baryon, meson }

    let kind: Kind
    let prompt: String
    /// The particle shown in a moving picture.
    var picture: Particle?
    let answer: String
    let options: [String]
    let fact: String

    /// Ten questions, one of each kind, in a mixed order.
    static func round() -> [QuizQuestion] { Kind.allCases.shuffled().map(make) }

    static func make(_ kind: Kind) -> QuizQuestion {
        let all = Library.particles, fermions = all.filter { $0.generation > 0 }
        func build(_ prompt: String, _ answer: String, _ wrong: [String], _ fact: String, picture: Particle? = nil) -> QuizQuestion {
            let others = Array(Set(wrong).subtracting([answer])).shuffled().prefix(3)
            return .init(kind: kind, prompt: prompt, picture: picture, answer: answer, options: ([answer] + others).shuffled(), fact: fact)
        }
        switch kind {
        case .picture:
            let p = all.randomElement()!
            return build("Which particle is this?", p.name, all.map(\.name), p.fact, picture: p)
        case .family:
            let family = [Family.quark, .lepton, .gauge].randomElement()!, p = all.filter { $0.family == family }.randomElement()!
            return build("Which of these is a \(family.title.lowercased())?", p.name, all.filter { $0.family != family }.map(\.name), p.fact)
        case .generation:
            let p = fermions.randomElement()!
            return build("Which of these is in the \(p.generationText.lowercased()) generation?", p.name, fermions.filter { $0.generation != p.generation }.map(\.name), p.fact)
        case .charge:
            let p = fermions.randomElement()!
            return build("What is the electric charge of the \(p.inline)?", p.chargeText(), ["+2/3", "\u{2212}1/3", "\u{2212}1", "0", "+1"], p.summary)
        case .year:
            let p = all.randomElement()!
            return build("When was the \(p.inline) found?", String(p.year), all.map { String($0.year) }, p.how)
        case .carrier:
            let force = [Force.strong, .electromagnetic, .weak].randomElement()!, p = Library.particle(force.carriers.randomElement()!)!
            return build("Which particle carries the \(force.rawValue) force?", p.name, all.filter { !force.carriers.contains($0.id) }.map(\.name), force.about)
        case .heaviest:
            let picks = all.filter { ($0.mass ?? 0) > 0 }.shuffled().prefix(4), p = picks.max { $0.mass! < $1.mass! }!
            return build("Which of these is the heaviest?", p.name, picks.map(\.name), "The \(p.inline) has a mass of \(p.massText).")
        case .prize:
            let direct = Library.prizes.filter { !$0.found.isEmpty }, prize = direct.randomElement()!, p = Library.particle(prize.found.randomElement()!)!
            // Two prizes in one year or for one particle must not both be on offer.
            return build("Who won a Nobel Prize for work that revealed the \(p.inline)?", prize.who, direct.filter { !$0.found.contains(p.id) }.map(\.who), "\(prize.year): \(prize.reason)")
        case .baryon, .meson:
            let group = Library.hadrons.filter { $0.kind == (kind == .baryon ? .baryon : .meson) && !$0.quarks.contains(where: { "cb".contains($0) }) && $0.name != "Neutral pion" }, h = group.randomElement()!
            let quarks = h.quarks.compactMap { Library.particle(String($0)) }
            let mix = kind == .baryon ? quarks.map { $0.shortName.lowercased() }.joined(separator: " + ") : "\(quarks[0].shortName.lowercased()) + anti\(quarks[1].shortName.lowercased())"
            return build("What do you get from \(mix)?", h.name, group.map(\.name), h.note)
        }
    }
}

struct QuizScreen: View {
    @Environment(AppRouter.self) private var router
    @AppStorage("quiz.best") private var best = 0
    @State private var questions: [QuizQuestion] = []
    @State private var index = 0
    @State private var score = 0
    @State private var streak = 0
    @State private var picked: String?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 18) {
                    if questions.isEmpty { start }
                    else if index < questions.count { round(questions[index]) }
                    else { finish }
                }
                .padding(16)
                .readableWidth(620)
            }
            .background(Theme.background)
            .navigationTitle("Quiz")
            .navigationBarTitleDisplayMode(.inline)
        }
        .sensoryFeedback(trigger: picked) { _, new in
            guard let new, index < questions.count else { return nil }
            return new == questions[index].answer ? .success : .error
        }
    }

    private var start: some View {
        VStack(spacing: 18) {
            HadronView(kind: .baryon, quarks: ["u", "u", "d"].compactMap(Library.particle)).frame(height: 260)
            Text("How well do you know the particles?").font(.title.bold()).multilineTextAlignment(.center).foregroundStyle(Theme.ink)
            Text(best > 0 ? "Ten questions. Your best score is \(best)." : "Ten questions on families, charge, history and Nobel Prizes.")
                .multilineTextAlignment(.center).foregroundStyle(Theme.muted)
            Button("Start quiz", action: begin).buttonStyle(EmberButtonStyle())
        }
        .padding(.vertical, 20)
    }

    private func round(_ question: QuizQuestion) -> some View {
        VStack(spacing: 18) {
            HStack {
                Text("Question \(index + 1) of \(questions.count)")
                Spacer()
                if streak > 1 { Label("\(streak) in a row", systemImage: "flame.fill").foregroundStyle(Theme.accent).transition(.scale) }
                Text("Score \(score)").monospacedDigit()
            }
            .font(.subheadline.weight(.medium)).foregroundStyle(Theme.muted)
            ProgressView(value: Double(index + (picked == nil ? 0 : 1)), total: Double(questions.count)).tint(Theme.ember)

            VStack(spacing: 14) {
                if let particle = question.picture { ParticleStage(particle: particle).frame(height: 220).accessibilityLabel(ParticleStage.hint(particle)) }
                Text(question.prompt).font(.title2.bold()).multilineTextAlignment(.center).foregroundStyle(Theme.ink)
            }
            .frame(maxWidth: .infinity, minHeight: 120)
            .card()

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 12), GridItem(.flexible())], spacing: 12) {
                ForEach(question.options, id: \.self) { option in choice(option, question) }
            }

            if picked != nil {
                VStack(alignment: .leading, spacing: 10) {
                    Text(picked == question.answer ? "Correct!" : "The answer is \(question.answer).").font(.headline).foregroundStyle(Theme.ink)
                    Text(question.fact).font(.subheadline).foregroundStyle(Theme.muted)
                    Button(index + 1 < questions.count ? "Next question" : "See my score", action: advance).buttonStyle(EmberButtonStyle())
                }
                .card()
                .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .id(index)
        .transition(.asymmetric(insertion: .move(edge: .trailing), removal: .move(edge: .leading)).combined(with: .opacity))
    }

    private func choice(_ option: String, _ question: QuizQuestion) -> some View {
        let revealed = picked != nil, right = option == question.answer
        let fill: Color = !revealed ? Theme.card : right ? Color(hex: 0x9CCB72) : option == picked ? Color(hex: 0xF3A6AE) : Theme.card
        return Button { pick(option, question) } label: {
            HStack(spacing: 6) {
                if revealed, right { Image(systemName: "checkmark.circle.fill") }
                if revealed, !right, option == picked { Image(systemName: "xmark.circle.fill") }
                Text(option).lineLimit(4).multilineTextAlignment(.center).minimumScaleFactor(0.7)
            }
            .font(option.count > 24 ? .subheadline.weight(.semibold) : .headline)
            .padding(.horizontal, 8).padding(.vertical, 6)
            .foregroundStyle(revealed && (right || option == picked) ? Theme.onEmber : Theme.ink)
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(fill, in: Theme.shape)
            .overlay(Theme.shape.strokeBorder(Theme.hairline))
            .scaleEffect(revealed && right ? 1.03 : 1)
        }
        .buttonStyle(.plain)
        .disabled(revealed)
        .accessibilityIdentifier("option")
    }

    private var finish: some View {
        VStack(spacing: 18) {
            ZStack {
                Circle().stroke(Theme.hairline, lineWidth: 18)
                Circle().trim(from: 0, to: Double(score) / Double(questions.count))
                    .stroke(Theme.ember, style: StrokeStyle(lineWidth: 18, lineCap: .round)).rotationEffect(.degrees(-90))
                VStack { Text("\(score)").font(.system(size: 72, weight: .bold)); Text("out of \(questions.count)").foregroundStyle(Theme.muted) }
            }
            .frame(width: 220, height: 220).padding(.top, 24)
            Text(score >= 8 ? "Brilliant work!" : score >= 5 ? "Nice going!" : "Every expert started here.").font(.title.bold()).foregroundStyle(Theme.ink)
            Text("Best score: \(best)").foregroundStyle(Theme.muted)
            Button("Play again", action: begin).buttonStyle(EmberButtonStyle())
            Button("Back to the particles") { questions = []; router.tab = .chart }.frame(minHeight: 44)
        }
        .overlay { if score >= 5 { Confetti().allowsHitTesting(false) } }
    }

    private func begin() { withAnimation(.smooth) { questions = QuizQuestion.round(); index = 0; score = 0; streak = 0; picked = nil } }

    private func pick(_ option: String, _ question: QuizQuestion) {
        withAnimation(.spring(duration: 0.4, bounce: 0.35)) {
            picked = option
            if option == question.answer { score += 1; streak += 1 } else { streak = 0 }
        }
    }

    private func advance() {
        withAnimation(.smooth(duration: 0.4)) {
            picked = nil
            index += 1
            if index == questions.count { best = max(best, score) }
        }
    }
}

/// Particle-coloured dots raining down once.
private struct Confetti: View {
    @State private var start = Date.now
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        if !reduceMotion {
            TimelineView(.animation) { timeline in
                let t = timeline.date.timeIntervalSince(start)
                Canvas { context, size in
                    guard t < 5 else { return }
                    for index in 0..<70 {
                        let seed = Double(index), speed = 130 + (seed * 37).truncatingRemainder(dividingBy: 160)
                        let x = (seed * 0.618).truncatingRemainder(dividingBy: 1) * size.width + sin(t * 2 + seed) * 16
                        let y = -30 - (seed * 13).truncatingRemainder(dividingBy: 200) + t * speed
                        let r = 4 + seed.truncatingRemainder(dividingBy: 4)
                        context.fill(Path(ellipseIn: CGRect(x: x, y: y, width: r * 2, height: r * 2)),
                                     with: .color(Family.allCases[index % 4].color.opacity(max(0, 1 - t / 5))))
                    }
                }
            }
            .accessibilityHidden(true)
        }
    }
}
