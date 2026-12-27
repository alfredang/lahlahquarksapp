import Testing
@testable import LahLahQuarks

struct DataTests {
    @Test func theStandardModelIsComplete() {
        let all = Library.particles
        #expect(all.count == 17 && Set(all.map(\.id)).count == 17)
        #expect(Set(all.map { $0.column * 10 + $0.row }).count == 17)
        for generation in 1...3 { #expect(all.count { $0.generation == generation && $0.family == .quark } == 2 && all.count { $0.generation == generation && $0.family == .lepton } == 2) }
        #expect(all.count { $0.family == .gauge } == 4 && all.count { $0.family == .higgs } == 1)
        for p in all {
            #expect((1897...2012).contains(p.year) && p.forces.contains(.gravity), "\(p.name)")
            #expect([p.summary, p.role, p.fact, p.by, p.where, p.how, p.lifetime].allSatisfy { !$0.isEmpty }, "\(p.name)")
        }
    }

    @Test func forcesFollowTheRules() {
        for p in Library.particles {
            #expect(p.forces.contains(.strong) == (p.family == .quark || p.id == "g"), "\(p.name)")
            #expect(p.forces.contains(.electromagnetic) == (p.charge != 0 || p.id == "gamma"), "\(p.name)")
            #expect(p.spin == (p.family == .higgs ? "0" : p.family == .gauge ? "1" : "1/2"), "\(p.name)")
        }
        for force in Force.allCases { for id in force.carriers { #expect(Library.particle(id)?.family == .gauge) } }
    }

    @Test func eachGenerationIsHeavier() {
        for row in 0...2 { let masses = Library.particles.filter { $0.row == row && $0.generation > 0 }.sorted { $0.generation < $1.generation }.compactMap(\.mass); #expect(masses.count == 3 && masses == masses.sorted()) }
        #expect(Library.particle("t")?.massLevel == 1 && Library.particle("e")?.massLevel == 0)
    }

    @Test func textFormats() {
        #expect(Library.particle("u")?.chargeText() == "+2/3" && Library.particle("u")?.chargeText(anti: true) == "−2/3")
        #expect(Library.particle("e")?.chargeText() == "−1" && Library.particle("gamma")?.chargeText() == "0")
        #expect(Library.particle("mu")?.electronMasses == "207 electrons" && Library.particle("nue")?.electronMasses == nil)
        #expect(Library.particle("e")?.marks(anti: true).sup == "+")
    }

    @Test func prizesPointAtParticles() {
        for prize in Library.prizes { #expect(!prize.particles.isEmpty && prize.particles.count == prize.found.count + prize.related.count, "\(prize.id)") }
        #expect(Library.prizes(for: Library.particle("h")!).map(\.year) == [2013])
        #expect(Library.prizes(for: Library.particle("mu")!).isEmpty)
        #expect(Library.byDiscovery.first?.id == "e" && Library.byDiscovery.last?.id == "h")
    }
}

struct BuildTests {
    private func make(_ kind: Hadron.Kind, _ letters: String) -> (String?, String) {
        let quarks = letters.compactMap { Library.particle(String($0)) }
        return (Library.hadron(kind, quarks)?.name, Particle.chargeText(Library.charge(kind, quarks)))
    }

    @Test func buildsWellKnownParticles() {
        for order in ["uud", "udu", "duu"] { #expect(make(.baryon, order) == ("Proton", "+1")) }
        #expect(make(.baryon, "udd") == ("Neutron", "0"))
        #expect(make(.baryon, "sss") == ("Omega minus", "−1"))
        #expect(make(.meson, "ud") == ("Pion plus", "+1") && make(.meson, "du") == ("Pion minus", "−1"))
        #expect(make(.meson, "cc") == ("J/psi", "0"))
        #expect(make(.baryon, "uut").0 == nil && make(.meson, "tt").0 == nil)
    }

    @Test func hadronsHaveWholeChargesAndOutweighTheirQuarks() {
        for h in Library.hadrons {
            let quarks = h.quarks.compactMap { Library.particle(String($0)) }
            #expect(Library.charge(h.kind, quarks) % 3 == 0 && h.quarkMass < h.mass, "\(h.name)")
        }
    }
}

struct QuizTests {
    @Test func roundsAreFair() {
        for _ in 0..<200 {
            let round = QuizQuestion.round()
            #expect(round.count == 10)
            for q in round { #expect(q.options.count == 4 && Set(q.options).count == 4 && q.options.contains(q.answer) && !q.fact.isEmpty, "\(q.prompt)") }
        }
    }
}
