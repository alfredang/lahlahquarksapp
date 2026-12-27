#!/usr/bin/env python3
"""Writes quarks.json for the iOS and Android apps. Edit the data here, never the JSON.

Masses and lifetimes: Particle Data Group, 2026 edition (pdg.lbl.gov). Prizes: nobelprize.org.
Usage (from the iOS repo): python3 scripts/build_data.py
"""
import json, pathlib

MINUS = "\u2212"


def particle(id, name, symbol, family, generation, column, row, mass, mass_text, charge, spin, colour, forces, life,
             anti, summary, role, fact, predicted, year, by, where, how, sub="", sup="", anti_note=""):
    """charge is in thirds of the proton's charge. mass is in MeV, or None when it has not been measured."""
    return dict(id=id, name=name, symbol=symbol, sub=sub, sup=sup, family=family, generation=generation, column=column, row=row,
                mass=mass, massText=mass_text, charge=charge, spin=spin, colour=colour, forces=forces, lifetime=life,
                antiName=anti, antiNote=anti_note, summary=summary, role=role, fact=fact,
                predictedYear=predicted[0] if predicted else None, predictedBy=predicted[1] if predicted else None,
                year=year, by=by, where=where, how=how)


ALL = ["strong", "electromagnetic", "weak", "gravity"]
EW = ["electromagnetic", "weak", "gravity"]
WEAK = ["weak", "gravity"]
RGB = "Red, green or blue"
NO = "None"

particles = [
    particle("u", "Up quark", "u", "quark", 1, 0, 0, 2.16, "2.16 MeV", 2, "1/2", RGB, ALL, "Stable inside a proton", "Up antiquark",
             "The lightest quark. Two up quarks and one down quark make a proton.",
             "Builds protons and neutrons, so it is in every atom of your body.",
             "The three quarks in a proton add up to only about 1% of its mass. The rest is the energy of the strong force holding them together.",
             (1964, "Murray Gell-Mann and George Zweig"), 1968, "MIT and SLAC team led by Friedman, Kendall and Taylor", "SLAC, California",
             "Fast electrons fired at protons bounced off small, hard points inside: quarks."),
    particle("d", "Down quark", "d", "quark", 1, 0, 1, 4.7, "4.70 MeV", -1, "1/2", RGB, ALL, "Stable in most nuclei", "Down antiquark",
             "The up quark's slightly heavier partner. Two down quarks and one up quark make a neutron.",
             "Builds neutrons and protons. When a down quark turns into an up quark, a neutron becomes a proton.",
             "Because the down quark is a little heavier than the up quark, neutrons decay into protons and not the other way round. That is why hydrogen exists.",
             (1964, "Murray Gell-Mann and George Zweig"), 1968, "MIT and SLAC team led by Friedman, Kendall and Taylor", "SLAC, California",
             "The same electron experiments that revealed the up quark showed both kinds inside protons and neutrons."),
    particle("c", "Charm quark", "c", "quark", 2, 1, 0, 1273, "1.273 GeV", 2, "1/2", RGB, ALL, "About 1 trillionth of a second", "Charm antiquark",
             "A heavy cousin of the up quark, about 590 times its mass.",
             "Appears briefly in cosmic rays and particle colliders.",
             "Two teams found it at almost the same moment in November 1974. One called the new particle J, the other psi, so it is still called J/psi.",
             (1970, "Sheldon Glashow, John Iliopoulos and Luciano Maiani"), 1974, "Teams led by Burton Richter and Samuel Ting", "SLAC, California, and Brookhaven, New York",
             "Both teams saw a sharp new peak: the J/psi, a charm quark bound to its antiquark."),
    particle("s", "Strange quark", "s", "quark", 2, 1, 1, 92.9, "92.9 MeV", -1, "1/2", RGB, ALL, "About 10 billionths of a second", "Strange antiquark",
             "A heavier cousin of the down quark, found inside kaons and other strange particles.",
             "Made when cosmic rays hit the air. It may also exist deep inside neutron stars.",
             "It got its name because particles containing it lived strangely long: about 10 trillion times longer than expected.",
             (1964, "Murray Gell-Mann and George Zweig"), 1947, "George Rochester and Clifford Butler", "University of Manchester, England",
             "Cosmic rays left V-shaped tracks in a cloud chamber. They came from kaons, the first known particles with a strange quark."),
    particle("t", "Top quark", "t", "quark", 3, 2, 0, 172600, "172.6 GeV", 2, "1/2", RGB, ALL, "About 5 × 10⁻²⁵ seconds", "Top antiquark",
             "The heaviest known fundamental particle. One top quark weighs about as much as a whole gold atom's worth of matter: roughly 180 protons.",
             "Made only in the most powerful colliders. Its huge mass helps physicists test the Higgs field.",
             "It decays so fast that it has no time to join other quarks, so it is the one quark we can study on its own.",
             (1973, "Makoto Kobayashi and Toshihide Maskawa"), 1995, "CDF and D0 collaborations", "Fermilab, Illinois",
             "Protons and antiprotons smashed together in the Tevatron made a few top and antitop pairs among trillions of collisions."),
    particle("b", "Bottom quark", "b", "quark", 3, 2, 1, 4186, "4.186 GeV", -1, "1/2", RGB, ALL, "About 1.5 trillionths of a second", "Bottom antiquark",
             "The heaviest quark that can join others, at more than four times the mass of a proton.",
             "Studied to learn why the universe holds more matter than antimatter.",
             "It is also called beauty, and one of the experiments at CERN is named LHCb after it.",
             (1973, "Makoto Kobayashi and Toshihide Maskawa"), 1977, "E288 team led by Leon Lederman", "Fermilab, Illinois",
             "A bump in pairs of muons revealed the upsilon, a bottom quark bound to its antiquark."),

    particle("e", "Electron", "e", "lepton", 1, 0, 2, 0.51099895, "0.511 MeV", -3, "1/2", NO, EW, "Stable", "Positron",
             "The light, negative particle that surrounds every atom.",
             "Carries electric current, forms chemical bonds and lights up your screen.",
             "It was the first fundamental particle ever found. As far as anyone can measure, it has no size at all.",
             (1874, "George Johnstone Stoney"), 1897, "J.J. Thomson", "Cavendish Laboratory, Cambridge",
             "Thomson bent cathode rays with electric and magnetic fields and showed they were particles far lighter than any atom.",
             anti_note="Found by Carl Anderson in 1932. Hospitals use positrons in PET scans."),
    particle("mu", "Muon", "μ", "lepton", 2, 1, 2, 105.6583755, "105.7 MeV", -3, "1/2", NO, EW, "2.2 millionths of a second", "Antimuon",
             "The electron's heavier cousin, 207 times its mass.",
             "Rains down from cosmic rays all the time. Muons have been used to look inside pyramids and volcanoes.",
             "About one muon passes through your hand every second. When it was found, the physicist Isidor Rabi asked: \"Who ordered that?\"",
             None, 1936, "Carl Anderson and Seth Neddermeyer", "Caltech, California",
             "Cosmic-ray tracks bent less than an electron's and more than a proton's, so they came from something in between."),
    particle("tau", "Tau", "τ", "lepton", 3, 2, 2, 1776.93, "1.777 GeV", -3, "1/2", NO, EW, "0.29 trillionths of a second", "Antitau",
             "The heaviest lepton, nearly twice the mass of a proton.",
             "Made in colliders. It is the only lepton heavy enough to decay into particles made of quarks.",
             "Its name comes from triton, the Greek word for third: it was the third charged lepton to be found.",
             (1971, "Yung-su Tsai"), 1975, "Martin Perl and his team", "SLAC, California",
             "Electron and positron collisions gave pairs of one electron and one muon, with energy missing. A new, heavy lepton explained them."),
    particle("nue", "Electron neutrino", "ν", "lepton", 1, 0, 3, None, "Under 0.45 eV", 0, "1/2", NO, WEAK, "Stable, as far as we know", "Electron antineutrino",
             "A ghostly particle with almost no mass that hardly ever touches matter.",
             "Pours out of the Sun and nuclear reactors. It is made whenever a neutron decays.",
             "Tens of billions of neutrinos from the Sun pass through your thumbnail every second, and you never feel one.",
             (1930, "Wolfgang Pauli"), 1956, "Clyde Cowan and Frederick Reines", "Savannah River, South Carolina",
             "Antineutrinos from a nuclear reactor turned a few protons in a water tank into neutrons and positrons, with a telltale double flash.", sub="e"),
    particle("numu", "Muon neutrino", "ν", "lepton", 2, 1, 3, None, "Under 0.45 eV", 0, "1/2", NO, WEAK, "Stable, as far as we know", "Muon antineutrino",
             "The muon's ghostly partner. It proved that there is more than one kind of neutrino.",
             "Made when cosmic rays hit the air. Physicists send beams of them hundreds of kilometres through the Earth.",
             "Neutrinos change type as they fly. One that starts as a muon neutrino can arrive as a tau neutrino.",
             None, 1962, "Leon Lederman, Melvin Schwartz and Jack Steinberger", "Brookhaven, New York",
             "A neutrino beam passed through 13 metres of steel made muons, not electrons, so these neutrinos were a different kind.", sub="μ"),
    particle("nutau", "Tau neutrino", "ν", "lepton", 3, 2, 3, None, "Under 0.45 eV", 0, "1/2", NO, WEAK, "Stable, as far as we know", "Tau antineutrino",
             "The last lepton to be found, and one of the hardest particles to catch.",
             "Appears when other neutrinos change type on long journeys.",
             "The first claim rested on just four events, picked out of millions of recorded events.",
             (1975, "Expected once the tau was found"), 2000, "DONUT collaboration", "Fermilab, Illinois",
             "Tau neutrinos hit layers of iron and photographic film and left short tracks with a kink, the mark of a tau.", sub="τ"),

    particle("g", "Gluon", "g", "gauge", 0, 3, 0, 0, "0", 0, "1", "A colour and an anticolour", ["strong", "gravity"], "Never seen alone", "Itself, with its colours swapped",
             "The carrier of the strong force. Gluons glue quarks together.",
             "Holds quarks inside protons and neutrons, and so holds every atomic nucleus together.",
             "Pull two quarks apart and the gluon link does not weaken. It stores energy until it snaps and makes two new quarks.",
             (1973, "Harald Fritzsch, Murray Gell-Mann and Heinrich Leutwyler"), 1979, "TASSO, JADE, MARK J and PLUTO collaborations", "DESY, Hamburg",
             "Some electron and positron collisions sprayed out three jets of particles where two were expected. The third came from a gluon."),
    particle("gamma", "Photon", "γ", "gauge", 0, 3, 1, 0, "0", 0, "1", NO, ["electromagnetic", "gravity"], "Stable", "Itself",
             "A particle of light, and the carrier of the electromagnetic force.",
             "Brings sunlight, radio, Wi-Fi and X-rays. It also holds electrons to atoms.",
             "Photons from the edge of the visible universe have travelled for more than 13 billion years to reach us.",
             (1905, "Albert Einstein"), 1923, "Arthur Compton", "Washington University, St Louis",
             "X-rays bouncing off electrons lost energy just as one billiard ball does when it hits another. Light acts as particles too."),
    particle("z", "Z boson", "Z", "gauge", 0, 3, 2, 91188, "91.19 GeV", 0, "1", NO, WEAK, "About 3 × 10⁻²⁵ seconds", "Itself",
             "A neutral carrier of the weak force, almost 100 times as heavy as a proton.",
             "Lets neutrinos bounce off matter without changing into anything else.",
             "Counting how Z bosons decay showed that there are exactly three kinds of light neutrino, so there are most likely only three generations.",
             (1968, "Glashow, Weinberg and Salam"), 1983, "UA1 and UA2 collaborations, led by Carlo Rubbia and Pierre Darriulat", "CERN, Geneva",
             "Proton and antiproton collisions gave a few pairs of electrons whose energies added up to about 91 GeV."),
    particle("w", "W boson", "W", "gauge", 0, 3, 3, 80362.5, "80.36 GeV", 3, "1", NO, EW, "About 3 × 10⁻²⁵ seconds", "W⁺ and W⁻ are each other's antiparticle",
             "A charged carrier of the weak force. It can turn one kind of quark or lepton into another.",
             "Drives radioactive beta decay and the fusion that makes the Sun shine.",
             "It is the only particle that changes a quark's flavour. Without it the Sun could not turn hydrogen into helium.",
             (1968, "Glashow, Weinberg and Salam"), 1983, "UA1 and UA2 collaborations, led by Carlo Rubbia and Pierre Darriulat", "CERN, Geneva",
             "A single high-energy electron flew out one side and nothing showed on the other: an unseen neutrino had left with it.", sup="±"),
    particle("h", "Higgs boson", "H", "higgs", 0, 4, 0, 125130, "125.1 GeV", 0, "0", NO, WEAK, "About 10⁻²² seconds", "Itself",
             "A ripple in the Higgs field, which fills all of space and gives fundamental particles their mass.",
             "Without its field, electrons would have no mass and atoms could not form.",
             "It is the only fundamental particle with no spin. Finding it took 48 years and the largest machine ever built.",
             (1964, "Robert Brout, François Englert, Peter Higgs and others"), 2012, "ATLAS and CMS collaborations", "CERN, Geneva",
             "Proton collisions in the Large Hadron Collider gave extra pairs of photons and Z bosons at about 125 GeV."),
]
next(p for p in particles if p["id"] == "t")["summary"] = "The heaviest known fundamental particle. One top quark has about the mass of 184 protons, close to a whole tungsten atom."


def prize(year, who, reason, found=(), related=()):
    return dict(year=year, who=who, reason=reason, found=list(found), related=list(related))


# found: the prize was for work that revealed the particle. related: for theory or other work around it.
prizes = [
    prize(1906, "J.J. Thomson", "Studies of how gases conduct electricity, the work that revealed the electron.", ["e"]),
    prize(1921, "Albert Einstein", "The law of the photoelectric effect, which he explained with particles of light.", (), ["gamma"]),
    prize(1927, "Arthur H. Compton", "The Compton effect: X-rays bouncing off electrons like particles. Shared with C.T.R. Wilson, for the cloud chamber.", ["gamma"]),
    prize(1936, "Carl D. Anderson", "The positron, the electron's antiparticle. Shared with Victor F. Hess, for cosmic rays.", (), ["e"]),
    prize(1965, "Sin-Itiro Tomonaga, Julian Schwinger and Richard P. Feynman", "Quantum electrodynamics, the theory of how light and charged particles interact.", (), ["gamma", "e"]),
    prize(1969, "Murray Gell-Mann", "Sorting the elementary particles into families, the work that led to quarks.", (), ["u", "d", "s"]),
    prize(1976, "Burton Richter and Samuel C.C. Ting", "The discovery of the J/psi, a heavy particle of a new kind, made of charm quarks.", ["c"]),
    prize(1979, "Sheldon Glashow, Abdus Salam and Steven Weinberg", "Uniting the weak and electromagnetic forces in one theory, which called for the W and Z.", (), ["w", "z"]),
    prize(1984, "Carlo Rubbia and Simon van der Meer", "Their part in the project that discovered the W and Z bosons.", ["w", "z"]),
    prize(1988, "Leon M. Lederman, Melvin Schwartz and Jack Steinberger", "The neutrino beam method and the discovery of the muon neutrino.", ["numu"]),
    prize(1990, "Jerome I. Friedman, Henry W. Kendall and Richard E. Taylor", "Firing electrons deep into protons and neutrons, which showed quarks inside.", ["u", "d"]),
    prize(1995, "Martin L. Perl", "The discovery of the tau. Shared with Frederick Reines.", ["tau"]),
    prize(1995, "Frederick Reines", "The detection of the neutrino. Shared with Martin L. Perl. Clyde Cowan had died in 1974.", ["nue"]),
    prize(1999, "Gerardus 't Hooft and Martinus J.G. Veltman", "Showing that the theory of the weak and electromagnetic forces gives exact answers.", (), ["w", "z"]),
    prize(2004, "David J. Gross, H. David Politzer and Frank Wilczek", "Asymptotic freedom: the strong force gets weaker when quarks are very close together.", (), ["g"]),
    prize(2008, "Makoto Kobayashi and Toshihide Maskawa", "Broken symmetry that predicted at least three families of quarks. Shared with Yoichiro Nambu.", (), ["b", "t"]),
    prize(2013, "François Englert and Peter Higgs", "The mechanism that gives particles mass, confirmed when the Higgs boson was found.", (), ["h"]),
    prize(2015, "Takaaki Kajita and Arthur B. McDonald", "Neutrino oscillations, which show that neutrinos have mass.", (), ["nue", "numu", "nutau"]),
]

# Baryons: three quarks, letters in alphabetical order. Mass in MeV.
baryons = {
    "duu": ("p", "Proton", 938.27, "The heart of every hydrogen atom. As far as we know, it lives for ever."),
    "ddu": ("n", "Neutron", 939.57, "Sits in the nucleus beside the proton. On its own it lasts about 15 minutes."),
    "uuu": ("Δ⁺⁺", "Delta plus plus", 1232, "Three up quarks side by side. It helped show that quarks need a colour charge."),
    "ddd": ("Δ⁻", "Delta minus", 1232, "Three down quarks. It falls apart almost at once."),
    "dsu": ("Λ⁰", "Lambda", 1115.68, "The lightest baryon with a strange quark. It has been put inside nuclei to make hypernuclei."),
    "suu": ("Σ⁺", "Sigma plus", 1189.37, "A proton with its down quark swapped for a strange one."),
    "dds": ("Σ⁻", "Sigma minus", 1197.45, "A neutron with its up quark swapped for a strange one."),
    "ssu": ("Ξ⁰", "Xi zero", 1314.86, "Called a cascade particle, because it decays step by step."),
    "dss": ("Ξ⁻", "Xi minus", 1321.71, "Two strange quarks and a down. It decays in a cascade of steps."),
    "sss": ("Ω⁻", "Omega minus", 1672.45, "Gell-Mann predicted it, and in 1964 it was found just as he had said."),
    "cdu": ("Λc⁺", "Charmed lambda", 2286.46, "The lightest baryon with a charm quark."),
    "cuu": ("Σc⁺⁺", "Charmed sigma plus plus", 2454, "Two up quarks and a charm, with twice the charge of a proton."),
    "cdd": ("Σc⁰", "Charmed sigma zero", 2454, "Two down quarks and a charm quark. It carries no charge."),
    "csu": ("Ξc⁺", "Charmed xi plus", 2467.79, "Three different quarks: up, strange and charm."),
    "cds": ("Ξc⁰", "Charmed xi zero", 2470.5, "Three different quarks: down, strange and charm."),
    "css": ("Ωc⁰", "Charmed omega", 2695, "Two strange quarks and a charm quark."),
    "ccu": ("Ξcc⁺⁺", "Double-charmed xi", 3622, "Two heavy charm quarks and a light up quark, found at CERN in 2017."),
    "bdu": ("Λb⁰", "Bottom lambda", 5619.57, "The lightest baryon with a bottom quark. About six times as heavy as a proton."),
    "buu": ("Σb⁺", "Bottom sigma plus", 5811, "Two up quarks circling a heavy bottom quark."),
    "bdd": ("Σb⁻", "Bottom sigma minus", 5816, "Two down quarks circling a heavy bottom quark."),
    "bsu": ("Ξb⁰", "Bottom xi zero", 5792, "Up, strange and bottom: one quark from each generation."),
    "bds": ("Ξb⁻", "Bottom xi minus", 5797, "Down, strange and bottom, the lower quark of every generation."),
    "bss": ("Ωb⁻", "Bottom omega", 6045.8, "Two strange quarks and a bottom quark."),
}
# Mesons: quark first, then antiquark.
mesons = {
    "uu": ("π⁰", "Neutral pion", 134.98, "Really a mix of up-antiup and down-antidown. It turns into two photons."),
    "dd": ("π⁰", "Neutral pion", 134.98, "Really a mix of up-antiup and down-antidown. It turns into two photons."),
    "ud": ("π⁺", "Pion plus", 139.57, "The lightest charged particle made of quarks. Found in cosmic rays in 1947."),
    "du": ("π⁻", "Pion minus", 139.57, "The antiparticle of the pion plus. Pions help hold the nucleus together."),
    "us": ("K⁺", "Kaon plus", 493.68, "A strange particle that lives about 12 billionths of a second."),
    "su": ("K⁻", "Kaon minus", 493.68, "The antiparticle of the kaon plus."),
    "ds": ("K⁰", "Neutral kaon", 497.61, "It can turn into its own antiparticle and back again."),
    "sd": ("K̄⁰", "Neutral antikaon", 497.61, "Kaons gave the first proof, in 1964, that matter and antimatter do not behave exactly alike."),
    "ss": ("φ", "Phi", 1019.46, "A strange quark with its own antiquark. It usually splits into two kaons."),
    "cu": ("D⁰", "D zero", 1864.84, "The lightest meson with charm."),
    "uc": ("D̄⁰", "Anti-D zero", 1864.84, "The antiparticle of the D zero."),
    "cd": ("D⁺", "D plus", 1869.66, "It lives about 1 trillionth of a second."),
    "dc": ("D⁻", "D minus", 1869.66, "The antiparticle of the D plus."),
    "cs": ("Ds⁺", "Strange D plus", 1968.35, "Its decays make most of the tau neutrinos used in experiments."),
    "sc": ("Ds⁻", "Strange D minus", 1968.35, "The antiparticle of the strange D plus."),
    "cc": ("J/ψ", "J/psi", 3096.9, "Its discovery in 1974 proved that the charm quark is real."),
    "ub": ("B⁺", "B plus", 5279.41, "Made by the billion to compare matter with antimatter."),
    "bu": ("B⁻", "B minus", 5279.41, "The antiparticle of the B plus."),
    "db": ("B⁰", "B zero", 5279.72, "It can turn into its own antiparticle before it decays."),
    "bd": ("B̄⁰", "Anti-B zero", 5279.72, "The antiparticle of the B zero."),
    "sb": ("Bs⁰", "Strange B", 5366.93, "It flips to its antiparticle and back about 3 trillion times a second."),
    "bs": ("B̄s⁰", "Strange anti-B", 5366.93, "The antiparticle of the strange B."),
    "cb": ("Bc⁺", "Charmed B plus", 6274.47, "The only known kind of meson with two different heavy quarks."),
    "bc": ("Bc⁻", "Charmed B minus", 6274.47, "The antiparticle of the charmed B plus."),
    "bb": ("Υ", "Upsilon", 9460.4, "Its discovery in 1977 proved that the bottom quark is real."),
}


def hadron(kind, quarks, row):
    return dict(kind=kind, quarks=quarks, symbol=row[0], name=row[1], mass=row[2], note=row[3])


def check():
    by_id = {p["id"]: p for p in particles}
    assert len(by_id) == 17 and len({(p["column"], p["row"]) for p in particles}) == 17
    for kind, table in (("baryon", baryons), ("meson", mesons)):
        for key, row in table.items():
            assert kind == "meson" or key == "".join(sorted(key)), key
            charge = sum(by_id[q]["charge"] for q in key) if kind == "baryon" else by_id[key[0]]["charge"] - by_id[key[1]]["charge"]
            assert charge % 3 == 0, key
            sign = {"⁺⁺": 2, "⁺": 1, "⁻": -1, "⁰": 0}
            for mark, value in sign.items():
                if row[0].endswith(mark):
                    assert charge == value * 3, (key, row[0], charge)
                    break
    assert len(mesons) == 25
    for p in prizes:
        assert set(p["found"] + p["related"]) <= set(by_id)


check()
data = dict(particles=particles, prizes=prizes, hadrons=[hadron("baryon", k, v) for k, v in baryons.items()] + [hadron("meson", k, v) for k, v in mesons.items()])
text = json.dumps(data, ensure_ascii=False, indent=1) + "\n"
root = pathlib.Path(__file__).resolve().parent.parent
targets = [root / "LahLahQuarks/Resources/quarks.json"]
android = root.parent.parent / "Android/lahlahquarksapp"
if android.exists():
    targets.append(android / "app/src/main/assets/quarks.json")
for target in targets:
    target.parent.mkdir(parents=True, exist_ok=True)
    target.write_text(text)
    print("wrote", target)
