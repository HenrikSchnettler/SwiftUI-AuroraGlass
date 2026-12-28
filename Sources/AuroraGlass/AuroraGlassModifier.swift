//
//  AuroraGlassModifier.swift
//  AuroraGlass
//
//  The effect itself: Liquid Glass with three curtains of aurora light
//  whose hems wave, whose light breathes and whose fine rays drift, on a
//  seamless loop. Held, the light gathers in the middle; released early, it
//  springs back. It never fills.
//
//  Cost: one clock for everything (a `TimelineView` capped at 30 fps). The
//  hold progress is computed from that clock rather than animated by
//  SwiftUI, so the cap also holds while the progress changes. The clock
//  stops when the view disappears or is scrolled out of its scroll view,
//  while the app is not active, at rest with Reduce Motion and once the
//  action is complete. Per frame, one blur runs over the curtains inside
//  the canvas (the size of the shape); the halo's blur exists only while
//  there is progress, and the light-mode lift is drawn outside the clock.
//

import SwiftUI
import UIKit

extension View {
    /// Puts this view on an aurora: Liquid Glass with three curtains of
    /// light from the current ``AuroraGlassStyle``'s palette, waving on a
    /// seamless loop. The modifier also sets the ink (the foreground style)
    /// for the appearance.
    ///
    /// ``AuroraButton`` and ``AuroraHoldButton`` use this modifier; use it
    /// directly for your own views, gestures or progress. Give the view its
    /// final size before applying it; the aurora fills that size.
    ///
    ///     VStack { … }
    ///         .padding()
    ///         .frame(maxWidth: .infinity, minHeight: 120)
    ///         .auroraGlass(progress: uploadProgress, shape: .roundedRectangle(cornerRadius: 24))
    ///
    /// The effect is purely decorative: it takes no gestures, adds no press
    /// effect of its own and is hidden from VoiceOver. The shape becomes the
    /// view's content shape, so it is the hit area for your gesture. Your
    /// view owns the gesture, the label, its traits and its accessibility.
    ///
    /// Light and dark mode, Reduce Motion, Reduce Transparency and Increase
    /// Contrast are handled for you:
    /// - Light mode draws the aurora on a pane of light glass with dark ink.
    /// - Dark mode draws it behind clear glass on a deep ground with light ink.
    /// - Reduce Transparency or Increase Contrast give an opaque variant: no
    ///   glass, the dark ground solid, the aurora quieter, a clearer rim.
    /// - Reduce Motion shows a balanced still picture; progress still reads
    ///   from strength (in dark mode the deepening ground and dimming
    ///   curtains), glow, rim and halo, and the clock rests.
    ///
    /// - Parameters:
    ///   - isHolding: whether a finger is on the view right now. While true,
    ///     the curtains calm and gather in the middle and a glow (in dark
    ///     mode one clear spot) and halo build up over `holdDuration`. When it turns false before
    ///     that, the light springs back to rest.
    ///   - progress: drives the gathering directly instead (0 … 1), for
    ///     example from a download or your own gesture. When set,
    ///     `isHolding` is ignored and changes show without a spring
    ///     (animate the value yourself if you want one).
    ///   - isComplete: set once the action ran. The gathered light then
    ///     stays as a still picture and the clock stops. Setting it back to
    ///     false springs the light back to rest.
    ///   - holdDuration: seconds from rest to fully gathered while
    ///     `isHolding`; match your gesture's minimum duration. Defaults to
    ///     the style's ``AuroraGlassStyle/holdDuration``.
    ///   - shape: the glass and clip shape. Defaults to the style's
    ///     ``AuroraGlassStyle/shape``.
    public func auroraGlass(
        isHolding: Bool = false,
        progress: Double? = nil,
        isComplete: Bool = false,
        holdDuration: Double? = nil,
        shape: AuroraShape? = nil
    ) -> some View {
        modifier(AuroraGlassModifier(
            isHolding: isHolding,
            progressOverride: progress,
            isComplete: isComplete,
            holdDuration: holdDuration,
            shapeOverride: shape
        ))
    }
}

struct AuroraGlassModifier: ViewModifier {
    let isHolding: Bool
    let progressOverride: Double?
    let isComplete: Bool
    let holdDuration: Double?
    let shapeOverride: AuroraShape?

    @Environment(\.auroraGlassStyle) private var style
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.accessibilityReduceMotion) private var systemReduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.colorSchemeContrast) private var contrast

    @State private var isOnScreen = false
    /// False while the view is scrolled out of its scroll view; stays true
    /// outside scroll views.
    @State private var isScrollVisible = true
    /// From the app's activation notifications rather than `scenePhase`,
    /// which is not set in every window (for example an overlay `UIWindow`).
    /// No `UIApplication.shared`, so the package also works in extensions.
    @State private var isAppActive = true
    @State private var hold = AuroraHold()

    private var shape: AuroraShape { shapeOverride ?? style.shape }

    private var duration: Double {
        holdDuration.map { AuroraGlassStyle.positive($0, fallback: style.resolvedHoldDuration) }
            ?? style.resolvedHoldDuration
    }

    private var reduceMotion: Bool { systemReduceMotion || style.forcesReducedMotion }

    private var look: AuroraLook {
        AuroraLook.resolve(
            palette: style.palette,
            colorScheme: colorScheme,
            isOpaque: reduceTransparency || contrast == .increased || style.forcesOpaque,
            labelSpan: style.resolvedLabelSpan,
            intensity: style.resolvedIntensity,
            darkLook: style.darkLook
        )
    }

    /// The clock runs only while something on screen changes: the flow at
    /// rest (not with Reduce Motion), or a hold rising or springing back.
    private var isPaused: Bool {
        guard isOnScreen, isScrollVisible, isAppActive, !isComplete else { return true }
        return reduceMotion && !hold.isMoving
    }

    private func currentProgress(at date: Date) -> Double {
        if isComplete { return 1 }
        if let progressOverride {
            return progressOverride.isFinite ? min(max(progressOverride, 0), 1) : 0
        }
        return hold.progress(at: date, duration: duration)
    }

    func body(content: Content) -> some View {
        let look = look
        let shape = shape
        let period = style.resolvedLoopDuration
        let isStill = reduceMotion
        return TimelineView(.animation(minimumInterval: 1.0 / 30.0, paused: isPaused)) { timeline in
            let progress = currentProgress(at: timeline.date)
            let aurora = AuroraCanvas(
                shape: shape,
                look: look,
                time: timeline.date.timeIntervalSinceReferenceDate,
                period: period,
                progress: progress,
                isStill: isStill
            )

            content
                .foregroundStyle(look.ink)
                // Keeps the ink sharp on the aurora: light ink gets a fine
                // shadow in the ground colour, dark ink a faint white one.
                .shadow(color: look.inkShadow, radius: 1.5, y: 0.5)
                .background {
                    // Light mode: the aurora on its own pane of glass, under
                    // the label. Behind (or inside) light-mode glass it
                    // washes out.
                    if look.auroraOverGlass { aurora }
                }
                .background {
                    if look.auroraOverGlass && look.hasGlass {
                        shape
                            .fill(Color.clear)
                            .modifier(AuroraGlassLayer(shape: shape, hasGlass: true, tint: look.glassTint))
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
                .modifier(AuroraGlassLayer(shape: shape, hasGlass: look.hasGlass && !look.auroraOverGlass, tint: look.glassTint))
                .overlay {
                    // Light mode only: the edges of a glass object.
                    if look.lightEdge > 0 || look.shadeEdge > 0 {
                        AuroraGlassEdges(shape: shape, light: look.lightEdge, shade: look.shadeEdge, shadeColor: look.shadeColor)
                    }
                }
                .overlay {
                    // A faint tinted rim, like light caught in the glass
                    // edge; brighter with progress.
                    shape
                        .strokeBorder(
                            LinearGradient(colors: look.rimColors, startPoint: .leading, endPoint: .trailing),
                            lineWidth: 1
                        )
                        .opacity(look.rim + look.rimHeld * progress)
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                .background {
                    // Dark mode: the aurora behind the clear glass. The
                    // opaque variant has no glass; the aurora is the fill.
                    if !look.auroraOverGlass { aurora }
                }
                .background {
                    // The halo outside the shape, only while there is
                    // progress: no blur layer at all at rest.
                    if progress > 0.001 {
                        shape
                            .fill(look.haloColor)
                            .blur(radius: 14)
                            .opacity(0.2 * progress)
                            .allowsHitTesting(false)
                            .accessibilityHidden(true)
                    }
                }
        }
        .background {
            // Light mode only: a soft shadow that lifts the glass off the
            // light screen. Outside the clock, so it is drawn once.
            if look.lift > 0 {
                AuroraLift(shape: shape, color: look.shadeColor, opacity: look.lift)
            }
        }
        .contentShape(shape)
        .onAppear { isOnScreen = true }
        .onDisappear { isOnScreen = false }
        .onScrollVisibilityChange(threshold: 0.01) { isVisible in
            isScrollVisible = isVisible
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            isAppActive = false
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            isAppActive = true
        }
        .onChange(of: isHolding, initial: false) { _, holding in
            // With a progress override the hold is not shown; keep the
            // clock out of it.
            guard !isComplete, progressOverride == nil else { return }
            if holding {
                hold.press(at: .now, duration: duration)
            } else {
                hold.release(at: .now, duration: duration)
            }
        }
        .onChange(of: isComplete, initial: false) { _, complete in
            guard !complete, progressOverride == nil else { return }
            // A completion was reset: spring back from the full picture,
            // unless a new hold is already under way.
            if isHolding {
                hold.press(at: .now, duration: duration)
            } else {
                hold.springBackFromComplete(at: .now)
            }
        }
        .task(id: hold.releaseStart) {
            // Lets the clock rest again with Reduce Motion once the spring
            // back has settled.
            guard let start = hold.releaseStart else { return }
            let remaining = AuroraHold.settleTime - Date.now.timeIntervalSince(start)
            guard (try? await Task.sleep(for: .seconds(max(remaining, 0)))) != nil else { return }
            hold.settle()
        }
    }
}
