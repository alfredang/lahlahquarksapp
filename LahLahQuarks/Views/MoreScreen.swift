import SwiftUI

struct MoreScreen: View {
    @AppStorage(Appearance.key) private var appearance = Appearance.light

    private var version: String {
        let info = Bundle.main.infoDictionary
        return "\(info?["CFBundleShortVersionString"] as? String ?? "") (\(info?["CFBundleVersion"] as? String ?? ""))"
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack(spacing: 14) {
                        Image("Logo").resizable().frame(width: 64, height: 64).accessibilityHidden(true)
                        VStack(alignment: .leading, spacing: 3) {
                            Text("LahLah Quarks").font(.title3.bold())
                            Text("The smallest things there are").font(.subheadline).foregroundStyle(Theme.muted)
                        }
                    }
                    .padding(.vertical, 4)
                }
                Section("Appearance") {
                    Picker("Theme", selection: $appearance) {
                        ForEach(Appearance.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                }
                Section("Help") {
                    NavigationLink { FeedbackScreen() } label: { Label("Send feedback", systemImage: "paperplane") }
                    Link(destination: URL(string: "https://www.tertiaryinfotech.com/privacy")!) { Label("Privacy Policy", systemImage: "hand.raised") }
                    Link(destination: URL(string: "https://www.tertiaryinfotech.com/terms")!) { Label("Terms of Use", systemImage: "doc.text") }
                }
                Section {
                    Link(destination: URL(string: "https://pdg.lbl.gov")!) { Label("Particle Data Group", systemImage: "books.vertical") }
                    Link(destination: URL(string: "https://www.nobelprize.org/prizes/lists/all-nobel-prizes-in-physics/")!) { Label("Nobel Prizes in Physics", systemImage: "medal") }
                } header: { Text("Data") } footer: {
                    Text("Masses and lifetimes come from the Particle Data Group, 2026 edition. Physicists write particle masses in MeV and GeV, short for MeV/c² and GeV/c². This app is not affiliated with the Particle Data Group or the Nobel Prize.")
                }
                Section {
                    Link(destination: URL(string: "https://www.tertiaryinfotech.com")!) { Label("Tertiary Infotech Academy Pte Ltd", systemImage: "building.2") }
                    LabeledContent("Version", value: version)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("More")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

/// A short note that opens in WhatsApp, as in our other apps.
struct FeedbackScreen: View {
    @Environment(\.openURL) private var openURL
    @State private var message = ""

    var body: some View {
        Form {
            Section {
                TextField("What do you like? What is missing?", text: $message, axis: .vertical).lineLimit(5...12)
            } footer: { Text("Opens WhatsApp to send your note to our team.") }
            Button("Send with WhatsApp") {
                var link = URLComponents(string: "https://wa.me/6588666375")!
                link.queryItems = [URLQueryItem(name: "text", value: "LahLah Quarks: \(message)")]
                if let url = link.url { openURL(url) }
            }
            .disabled(message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Feedback")
    }
}
