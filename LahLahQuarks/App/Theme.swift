import SwiftUI

/// LahLah Ember, the look the LahLah apps share: warm paper, white cards, dark ink and one ember accent,
/// with a warm dark version. Change the look here, not inline.
enum Theme {
    static let background = Color(light: 0xF3F1EB, dark: 0x1C1B19)
    static let card = Color(light: 0xFFFFFF, dark: 0x2D2B28)
    static let hairline = Color(light: 0xE4E0D6, dark: 0x45423D)
    static let ink = Color(light: 0x1C1B19, dark: 0xF3F1EB)
    static let muted = Color(light: 0x6B6961, dark: 0xB3AFA5)
    /// The brand ember, for fills. Text on it is `onEmber`: white is too faint.
    static let ember = Color(hex: 0xE8743B)
    static let onEmber = Color(hex: 0x1C1B19)
    /// Ember for text, icons and controls.
    static let accent = Color(light: 0xB24A18, dark: 0xF2935F)

    static let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)
    static let readableWidth: CGFloat = 700

    /// Heat map colour for 0...1, from pale to ember to deep brown.
    static func heat(_ t: Double) -> Color {
        let stops: [(Double, Double, Double)] = [(0.980, 0.918, 0.855), (0.910, 0.455, 0.231), (0.470, 0.165, 0.050)]
        let x = min(max(t, 0), 1) * 2, i = min(Int(x), 1), f = x - Double(i)
        let a = stops[i], b = stops[i + 1]
        return Color(red: a.0 + (b.0 - a.0) * f, green: a.1 + (b.1 - a.1) * f, blue: a.2 + (b.2 - a.2) * f)
    }
}

extension Color {
    init(hex: UInt32) {
        self.init(red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
    init(light: UInt32, dark: UInt32) {
        self.init(uiColor: UIColor { UIColor(Color(hex: $0.userInterfaceStyle == .dark ? dark : light)) })
    }
}

extension View {
    func card(padding: CGFloat = 18) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.card, in: Theme.shape)
            .overlay(Theme.shape.strokeBorder(Theme.hairline))
    }
    func readableWidth(_ width: CGFloat = Theme.readableWidth) -> some View {
        frame(maxWidth: width).frame(maxWidth: .infinity)
    }
}

struct EmberButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .padding(.horizontal, 20)
            .frame(minHeight: 48)
            .foregroundStyle(enabled ? Theme.onEmber : Theme.muted)
            .background(enabled ? Theme.ember : Theme.hairline, in: Capsule())
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.snappy(duration: 0.15), value: configuration.isPressed)
    }
}

/// A selectable pill, used for every filter row.
struct Chip: View {
    let title: String
    var symbol: String?
    var dot: Color?
    var selected = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let dot { Circle().fill(dot).frame(width: 10, height: 10) }
                if let symbol { Image(systemName: symbol).font(.footnote) }
                Text(title).font(.subheadline.weight(.medium)).lineLimit(1)
            }
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .foregroundStyle(selected ? Theme.onEmber : Theme.ink)
            .background(selected ? Theme.ember : Theme.card, in: Capsule())
            .overlay(Capsule().strokeBorder(selected ? .clear : Theme.hairline))
            .fixedSize()
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// The theme chosen in More. Light unless the user picks another, as in every LahLah app.
enum Appearance: String, CaseIterable, Identifiable {
    case light, dark, system
    static let key = "appearance"
    var id: Self { self }
    var title: String { rawValue.capitalized }
    var style: UIUserInterfaceStyle {
        switch self {
        case .light: .light
        case .dark: .dark
        case .system: .unspecified
        }
    }
}

/// Sets the theme on the window, so sheets follow it and going back to System takes effect at once.
struct WindowAppearance: UIViewRepresentable {
    let appearance: Appearance
    func makeUIView(context: Context) -> Probe { Probe() }
    func updateUIView(_ view: Probe, context: Context) { view.style = appearance.style }

    final class Probe: UIView {
        var style: UIUserInterfaceStyle = .light { didSet { window?.overrideUserInterfaceStyle = style } }
        override func didMoveToWindow() {
            super.didMoveToWindow()
            window?.overrideUserInterfaceStyle = style
        }
    }
}
