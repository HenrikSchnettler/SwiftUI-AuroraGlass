//
//  AuroraButton.swift
//  AuroraGlass
//

import SwiftUI

/// A tap button on the aurora.
///
/// Pressed, the shape gives way a little and the aurora starts to gather
/// in the middle; it reaches full only after the style's
/// ``AuroraGlassStyle/pressGatherDuration``, so a quick tap is a short glow
/// that springs back. It is a real `Button`: VoiceOver reads one element
/// whose default action runs it, keyboard and pointer work, `.disabled(_:)`
/// dims it.
///
///     AuroraButton("Continue", systemImage: "arrow.right") {
///         next()
///     }
///
/// With your own label (it gets the style's padding and height):
///
///     AuroraButton(action: subscribe) {
///         Label("Go Pro", systemImage: "sparkles")
///             .font(.title3.bold())
///     }
public struct AuroraButton<Label: View>: View {
    private let role: ButtonRole?
    private let action: () -> Void
    private let label: Label

    /// Creates a button with your own label.
    ///
    /// - Parameters:
    ///   - role: an optional semantic role, as for `Button`.
    ///   - action: runs when the button is tapped.
    ///   - label: the button's content. The aurora sets its ink colour.
    public init(role: ButtonRole? = nil, action: @escaping () -> Void, @ViewBuilder label: () -> Label) {
        self.role = role
        self.action = action
        self.label = label()
    }

    public var body: some View {
        Button(role: role, action: action) {
            label
        }
        .buttonStyle(AuroraButtonStyle())
    }
}

extension AuroraButton where Label == AuroraButtonLabel {
    /// Creates a button with a localized title and an optional SF Symbol.
    ///
    /// - Parameters:
    ///   - titleKey: the title, looked up in your app's strings.
    ///   - systemImage: the name of an SF Symbol shown next to the title.
    ///   - role: an optional semantic role, as for `Button`.
    ///   - action: runs when the button is tapped.
    public init(
        _ titleKey: LocalizedStringKey,
        systemImage: String? = nil,
        role: ButtonRole? = nil,
        action: @escaping () -> Void
    ) {
        self.init(role: role, action: action) {
            AuroraButtonLabel(titleKey, systemImage: systemImage)
        }
    }

    /// Creates a button with a title shown verbatim and an optional SF Symbol.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        systemImage: String? = nil,
        role: ButtonRole? = nil,
        action: @escaping () -> Void
    ) {
        self.init(role: role, action: action) {
            AuroraButtonLabel(title, systemImage: systemImage)
        }
    }
}

/// The button style behind ``AuroraButton``: puts any `Button`'s label on
/// the aurora with the style's size, gives way while pressed and lets the
/// press gather the light.
///
///     Button("Continue", action: next)
///         .buttonStyle(.aurora)
public struct AuroraButtonStyle: ButtonStyle {
    /// Creates the style.
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        AuroraButtonStyleBody(configuration: configuration)
    }
}

extension ButtonStyle where Self == AuroraButtonStyle {
    /// The aurora button style; see ``AuroraButtonStyle``.
    public static var aurora: AuroraButtonStyle { AuroraButtonStyle() }
}

private struct AuroraButtonStyleBody: View {
    let configuration: ButtonStyleConfiguration

    @Environment(\.auroraGlassStyle) private var style
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

    var body: some View {
        configuration.label
            .modifier(AuroraLabelFrame(label: style.label))
            .auroraGlass(
                isHolding: configuration.isPressed,
                holdDuration: style.resolvedPressGatherDuration
            )
            .scaleEffect(configuration.isPressed ? style.resolvedPressedScale : 1)
            .animation(
                systemReduceMotion || style.forcesReducedMotion ? nil : .spring(response: 0.25, dampingFraction: 0.7),
                value: configuration.isPressed
            )
            .opacity(isEnabled ? 1 : 0.45)
            .animation(.easeInOut(duration: 0.25), value: isEnabled)
    }
}
