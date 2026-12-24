//
//  AuroraHoldButton.swift
//  AuroraGlass
//

import SwiftUI
import UIKit

/// A press-and-hold button on the aurora, for actions that should feel
/// deliberate: confirm, unlock, finish.
///
/// While held, the light gathers in the middle and haptic taps grow
/// stronger and closer together; after `duration` the action runs, a
/// success haptic plays and the gathered light stays for a moment. Letting
/// go early cancels: the light springs back and `onCancel` runs.
///
/// VoiceOver reads it as one button; its default action (double-tap) runs
/// the action directly, without a hold. The aurora is hidden from
/// VoiceOver.
///
///     AuroraHoldButton("Hold to confirm", systemImage: "checkmark") {
///         confirmOrder()
///     } onCancel: {
///         hint = "Keep holding to confirm"
///     }
public struct AuroraHoldButton<Label: View>: View {
    private let duration: Double?
    private let resetsAfterCompletion: Bool
    private let action: () -> Void
    private let onCancel: (() -> Void)?
    private let label: Label

    @Environment(\.auroraGlassStyle) private var style
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion

    @State private var isHolding = false
    @State private var pressStart: Date?
    @State private var isDone = false
    @State private var hapticsTask: Task<Void, Never>?

    /// Creates a hold button with your own label.
    ///
    /// - Parameters:
    ///   - duration: seconds the button must be held. Defaults to the
    ///     style's ``AuroraGlassStyle/holdDuration`` (1.8 s).
    ///   - resetsAfterCompletion: whether the button returns to rest about
    ///     a second after it completed, ready for the next hold. When
    ///     false it stays complete (a one-time confirmation). Default: true.
    ///   - action: runs once the hold completes (or on VoiceOver's
    ///     activation).
    ///   - onCancel: runs when a hold is let go before it completed.
    ///   - label: the button's content. It is read by VoiceOver as the
    ///     button's label; the aurora sets its ink colour.
    public init(
        duration: Double? = nil,
        resetsAfterCompletion: Bool = true,
        action: @escaping () -> Void,
        onCancel: (() -> Void)? = nil,
        @ViewBuilder label: () -> Label
    ) {
        self.duration = duration
        self.resetsAfterCompletion = resetsAfterCompletion
        self.action = action
        self.onCancel = onCancel
        self.label = label()
    }

    private var holdDuration: Double {
        duration.map { AuroraGlassStyle.positive($0, fallback: style.resolvedHoldDuration) }
            ?? style.resolvedHoldDuration
    }

    public var body: some View {
        label
            .modifier(AuroraLabelFrame(label: style.label))
            .auroraGlass(isHolding: isHolding, isComplete: isDone, holdDuration: holdDuration)
            .scaleEffect(isHolding ? style.resolvedPressedScale : 1)
            .animation(
                systemReduceMotion || style.forcesReducedMotion ? nil : .spring(response: 0.25, dampingFraction: 0.7),
                value: isHolding
            )
            .opacity(isEnabled ? 1 : 0.45)
            .animation(.easeInOut(duration: 0.25), value: isEnabled)
            .onLongPressGesture(minimumDuration: holdDuration, maximumDistance: 60) {
                // Only a press that this button saw begin may complete it,
                // so a press that started during the completed state (and
                // never gathered the light) cannot run the action again.
                guard isHolding else { return }
                finish()
            } onPressingChanged: { isPressing in
                if isPressing {
                    begin()
                } else {
                    // SwiftUI reports the end of a successful press too, and
                    // the order against `perform` is not documented. Decide
                    // one turn later, when `finish()` has had its chance.
                    Task { @MainActor in
                        await Task.yield()
                        cancel()
                    }
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction(.default) { finish() }
            .onChange(of: isEnabled) { _, enabled in
                if !enabled { cancel() }
            }
            .onDisappear {
                cancel()
                hapticsTask?.cancel()
                hapticsTask = nil
            }
            .task(id: isDone) {
                guard isDone, resetsAfterCompletion else { return }
                guard (try? await Task.sleep(for: .seconds(1.2))) != nil else { return }
                isDone = false
            }
    }

    private func begin() {
        guard !isDone, isEnabled else { return }
        isHolding = true
        pressStart = .now
        hapticsTask?.cancel()
        hapticsTask = nil
        if style.hapticsEnabled {
            let duration = holdDuration
            hapticsTask = Task { await Self.playRisingHaptics(duration: duration) }
        }
    }

    /// Ends a hold that did not complete. A touch shorter than
    /// `minimumCancelReport` (for example the start of a scroll) springs
    /// back too but is not reported as a cancel.
    private func cancel() {
        guard !isDone, isHolding else { return }
        let held = pressStart.map { Date.now.timeIntervalSince($0) } ?? 0
        isHolding = false
        pressStart = nil
        hapticsTask?.cancel()
        hapticsTask = nil
        if held >= Self.minimumCancelReport {
            onCancel?()
        }
    }

    /// Seconds a touch must last before letting go counts as a cancel.
    private static var minimumCancelReport: Double { 0.15 }

    /// Seconds before the rising haptics start, so a touch that turns into
    /// a scroll does not buzz.
    private static var hapticsDelay: Double { 0.12 }

    private func finish() {
        guard !isDone, isEnabled else { return }
        isDone = true
        isHolding = false
        pressStart = nil
        hapticsTask?.cancel()
        hapticsTask = nil
        if style.hapticsEnabled {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        }
        action()
    }

    /// Taps that start soft and sparse and end strong and close together,
    /// so the hold is felt building up. Ends when the task is cancelled.
    @MainActor
    private static func playRisingHaptics(duration: Double) async {
        let clock = ContinuousClock()
        let start = clock.now
        guard (try? await Task.sleep(for: .seconds(hapticsDelay))) != nil else { return }
        let generator = UIImpactFeedbackGenerator(style: .rigid)
        generator.prepare()

        while !Task.isCancelled {
            let elapsed = start.duration(to: clock.now).components
            let seconds = Double(elapsed.seconds) + Double(elapsed.attoseconds) / 1e18
            let fraction = min(1, seconds / duration)
            generator.impactOccurred(intensity: 0.2 + 0.8 * fraction)

            let interval = 0.16 - 0.11 * fraction
            guard (try? await Task.sleep(for: .seconds(interval))) != nil else { return }
        }
    }
}

extension AuroraHoldButton where Label == AuroraButtonLabel {
    /// Creates a hold button with a localized title and an optional SF Symbol.
    ///
    /// - Parameters:
    ///   - titleKey: the title, looked up in your app's strings; also
    ///     VoiceOver's label.
    ///   - systemImage: the name of an SF Symbol shown next to the title.
    ///   - duration: seconds the button must be held. Defaults to the
    ///     style's ``AuroraGlassStyle/holdDuration`` (1.8 s).
    ///   - resetsAfterCompletion: whether the button returns to rest after
    ///     it completed. Default: true.
    ///   - action: runs once the hold completes.
    ///   - onCancel: runs when a hold is let go before it completed.
    public init(
        _ titleKey: LocalizedStringKey,
        systemImage: String? = nil,
        duration: Double? = nil,
        resetsAfterCompletion: Bool = true,
        action: @escaping () -> Void,
        onCancel: (() -> Void)? = nil
    ) {
        self.init(duration: duration, resetsAfterCompletion: resetsAfterCompletion, action: action, onCancel: onCancel) {
            AuroraButtonLabel(titleKey, systemImage: systemImage)
        }
    }

    /// Creates a hold button with a title shown verbatim and an optional
    /// SF Symbol.
    @_disfavoredOverload
    public init<S: StringProtocol>(
        _ title: S,
        systemImage: String? = nil,
        duration: Double? = nil,
        resetsAfterCompletion: Bool = true,
        action: @escaping () -> Void,
        onCancel: (() -> Void)? = nil
    ) {
        self.init(duration: duration, resetsAfterCompletion: resetsAfterCompletion, action: action, onCancel: onCancel) {
            AuroraButtonLabel(title, systemImage: systemImage)
        }
    }
}
