import SwiftUI

enum Family: String, Codable, CaseIterable, Identifiable {
    case quark, lepton, gauge, higgs
    var id: Self { self }
    var title: String {
        switch self {
        case .quark: "Quark"
        case .lepton: "Lepton"
        case .gauge: "Gauge boson"
        case .higgs: "Higgs boson"
        }
    }
    var plural: String { self == .higgs ? "Higgs boson" : title + "s" }
    var about: String {
        switch self {
        case .quark: "Build protons and neutrons"
        case .lepton: "The electron and its relatives"
        case .gauge: "Carry the forces"
        case .higgs: "Its field gives particles mass"
        }
    }
    /// Tile fill. Text on it is dark in both appearances.
    var color: Color {
        switch self {
        case .quark: Color(hex: 0xF4A67C)
        case .lepton: Color(hex: 0xA9D08E)
        case .gauge: Color(hex: 0x9CC3E6)
        case .higgs: Color(hex: 0xF2CC63)
        }
    }
}

enum Force: String, Codable, CaseIterable, Identifiable {
    case strong, electromagnetic, weak, gravity
    var id: Self { self }
    var title: String { rawValue.capitalized }
    var symbol: String {
        switch self {
        case .strong: "link"
        case .electromagnetic: "bolt.fill"
        case .weak: "arrow.triangle.2.circlepath"
        case .gravity: "arrow.down.circle.fill"
        }
    }
    var carriers: [String] {
        switch self {
        case .strong: ["g"]
        case .electromagnetic: ["gamma"]
        case .weak: ["w", "z"]
        case .gravity: []
        }
    }
    var about: String {
        switch self {
        case .strong: "Holds quarks together inside protons and neutrons. Gluons carry it, and only quarks and gluons feel it."
        case .electromagnetic: "Acts on everything with an electric charge. Photons carry it. It holds atoms together and makes light."
        case .weak: "Turns one kind of particle into another. The W and Z carry it, and it is the only force besides gravity that neutrinos feel."
        case .gravity: "Pulls on everything, but it is far too weak to notice between particles. If it has a carrier, nobody has found it."
        }
    }
}

struct Particle: Codable, Identifiable, Hashable {
    let id, name, symbol, sub, sup: String
    let family: Family
    /// 1 to 3 for quarks and leptons, 0 for bosons.
    let generation: Int
    let column, row: Int
    /// In MeV. Nil when nobody has measured it yet.
    let mass: Double?
    let massText: String
    /// In thirds of the proton's charge.
    let charge: Int
    let spin, colour: String
    let forces: [Force]
    let lifetime, antiName, antiNote, summary, role, fact: String
    let predictedYear: Int?
    let predictedBy: String?
    let year: Int
    let by, `where`, how: String

    var shortName: String { name.replacingOccurrences(of: " quark", with: "").replacingOccurrences(of: " boson", with: "") }
    var shortAntiName: String { family == .quark ? "Anti-" + shortName.lowercased() : antiName }
    /// The name inside a sentence: "the up quark", "the Z boson".
    var inline: String { ["z", "w", "h"].contains(id) ? name : name.prefix(1).lowercased() + name.dropFirst() }
    var isNeutrino: Bool { family == .lepton && charge == 0 }
    var isOwnAntiparticle: Bool { family == .gauge || family == .higgs }
    var generationText: String { generation == 0 ? "None" : ["First", "Second", "Third"][generation - 1] }

    func chargeText(anti: Bool = false) -> String {
        if id == "w" { return "+1 or \u{2212}1" }
        return Particle.chargeText(anti ? -charge : charge)
    }
    static func chargeText(_ thirds: Int) -> String {
        if thirds == 0 { return "0" }
        let sign = thirds > 0 ? "+" : "\u{2212}", size = abs(thirds)
        return size.isMultiple(of: 3) ? "\(sign)\(size / 3)" : "\(sign)\(size)/3"
    }

    /// How many electrons weigh as much as this particle.
    var electronMasses: String? {
        guard let mass, mass > 0, id != "e" else { return nil }
        let ratio = mass / 0.51099895
        return (ratio < 100 ? ratio.formatted(.number.precision(.significantDigits(2))) : ratio.formatted(.number.precision(.significantDigits(3)))) + " electrons"
    }
    /// 0 for the lightest measured mass (the electron) to 1 for the heaviest (the top quark).
    var massLevel: Double {
        guard let mass, mass > 0 else { return 0 }
        return log(mass / 0.51099895) / log(172_600 / 0.51099895)
    }

    func marks(anti: Bool) -> (base: String, sub: String, sup: String) {
        if family == .lepton, charge != 0 { return (symbol, sub, anti ? "+" : "\u{2212}") }
        return (anti && !isOwnAntiparticle ? symbol + "\u{0304}" : symbol, sub, sup)
    }
    func symbolText(size: CGFloat, anti: Bool = false) -> Text {
        let marks = marks(anti: anti)
        let small = Font.system(size: size * 0.52, weight: .bold)
        return Text("\(Text(marks.base).font(.system(size: size, weight: .bold)))\(Text(marks.sub).font(small).baselineOffset(-size * 0.16))\(Text(marks.sup).font(small).baselineOffset(size * 0.36))")
    }
}

struct Prize: Codable, Hashable, Identifiable {
    let year: Int
    let who, reason: String
    /// Particles this prize-winning work revealed, and particles it is about in another way.
    let found, related: [String]
    var id: String { "\(year) \(who)" }
    var particles: [Particle] { (found + related).compactMap(Library.particle) }
}

struct Hadron: Codable, Hashable {
    enum Kind: String, Codable, CaseIterable { case baryon, meson }
    let kind: Kind
    let quarks, symbol, name: String
    let mass: Double
    let note: String

    /// Mass of the quarks alone, in MeV.
    var quarkMass: Double { quarks.compactMap { Library.particle(String($0))?.mass }.reduce(0, +) }
}

/// Everything the app knows, loaded once from quarks.json.
enum Library {
    private struct File: Decodable { let particles: [Particle]; let prizes: [Prize]; let hadrons: [Hadron] }
    private static let file: File = {
        guard let url = Bundle.main.url(forResource: "quarks", withExtension: "json"), let data = try? Data(contentsOf: url),
              let file = try? JSONDecoder().decode(File.self, from: data)
        else { fatalError("quarks.json is missing or damaged") }
        return file
    }()

    static var particles: [Particle] { file.particles }
    static var prizes: [Prize] { file.prizes }
    static var hadrons: [Hadron] { file.hadrons }
    static let byDiscovery = file.particles.enumerated().sorted { ($0.element.year, $0.offset) < ($1.element.year, $1.offset) }.map(\.element)
    static let quarks = file.particles.filter { $0.family == .quark }

    static func particle(_ id: String) -> Particle? { file.particles.first { $0.id == id } }
    static func prizes(for particle: Particle) -> [Prize] { file.prizes.filter { ($0.found + $0.related).contains(particle.id) } }

    /// The hadron three quarks make, or a quark and an antiquark (the second one). Nil when the mix has no entry.
    static func hadron(_ kind: Hadron.Kind, _ quarks: [Particle]) -> Hadron? {
        let letters = quarks.map(\.id), key = (kind == .baryon ? letters.sorted() : letters).joined()
        return file.hadrons.first { $0.kind == kind && $0.quarks == key }
    }
    /// Total charge in thirds.
    static func charge(_ kind: Hadron.Kind, _ quarks: [Particle]) -> Int {
        kind == .baryon ? quarks.map(\.charge).reduce(0, +) : (quarks.first?.charge ?? 0) - (quarks.last?.charge ?? 0)
    }
    /// The same particle in each generation, such as electron, muon and tau.
    static func siblings(of particle: Particle) -> [Particle] {
        particle.generation == 0 ? [] : file.particles.filter { $0.generation > 0 && $0.row == particle.row }.sorted { $0.generation < $1.generation }
    }
}
