//
//  AuroraButtonLabel.swift
//  AuroraGlass
//

import SwiftUI

/// The standard label of ``AuroraButton`` and ``AuroraHoldButton``: a
/// title and an optional SF Symbol, laid out by the style's
/// ``AuroraLabelStyle``.
///
/// The symbol is decorative and hidden from VoiceOver; the title is what
/// VoiceOver reads.
public struct AuroraButtonLabel: View {
    let title: Text
    let systemImage: String?

    @Environment(\.auroraGlassStyle) private var style

    /// Creates a label from a localized title key.
    public init(_ titleKey: LocalizedStringKey, systemImage: String? = nil) {
        self.title = Text(titleKey)
        self.systemImage = systemImage
    }

    /// Creates a label from a string, shown verbatim.
    @_disfavoredOverload
    public init<S: StringProtocol>(_ title: S, systemImage: String? = nil) {
        self.title = Text(title)
        self.systemImage = systemImage
    }

    /// Creates a label from a text view.
    public init(_ title: Text, systemImage: String? = nil) {
        self.title = title
        self.systemImage = systemImage
    }

    public var body: some View {
        let label = style.label
        HStack(spacing: label.spacing) {
            if label.symbolPlacement == .leading { symbol(label) }

            title
                .font(label.font)
                .lineLimit(1)
                .minimumScaleFactor(0.85)

            if label.symbolPlacement == .trailing { symbol(label) }
        }
    }

    @ViewBuilder
    private func symbol(_ label: AuroraLabelStyle) -> some View {
        if let systemImage {
            Image(systemName: systemImage)
                .font(label.symbolFont)
                .accessibilityHidden(true)
        }
    }
}

/// Gives a button label the size of an aurora button: the style's
/// padding, minimum height and width.
struct AuroraLabelFrame: ViewModifier {
    let label: AuroraLabelStyle

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, label.horizontalPadding)
            .frame(maxWidth: label.fillsWidth ? .infinity : nil, minHeight: label.minHeight)
    }
}
