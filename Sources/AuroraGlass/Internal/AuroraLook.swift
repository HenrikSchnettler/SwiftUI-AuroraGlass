//
//  AuroraLook.swift
//  AuroraGlass
//
//  How strong every part of the aurora is in one appearance: the light
//  glass of light mode, the clear glass of dark mode, or the opaque variant
//  of Reduce Transparency and Increase Contrast. Only opacities and roles;
//  the colours come from the palette.
//

import SwiftUI

/// How strong one curtain is in a look, relative to `AuroraCurtain`.
struct AuroraCurtainTuning: Sendable {
    /// Scales the curtain's light above the hem.
    var body: Double = 1
    /// Extra light on the hem, relative to the veil.
    var hem: Double
    /// How much quieter the middle (behind the label) is, at rest and at
    /// full hold.
    var middleCalm: Double = 0.5
    var middleCalmHeld: Double = 0
    /// Half-width of that calm middle, as a fraction of the width.
    var middleWidth: Double = 0.2
    /// Half-width of a fully calm plateau in the middle, before the calm
    /// fades over `middleWidth`; for wide labels. Zero: no plateau.
    var middlePlateau: Double = 0
    /// Whether the curtain's light gathers in the middle while held. When
    /// false it calms and keeps to the ends.
    var gathers = true
    /// When it gathers: how much light stays at the ends at full hold, and
    /// the half-width of the middle it gathers into, as a fraction of the
    /// width. Less and narrower bundle the light more tightly.
    var gatherFloor: Double = 0.25
    var gatherWidth: Double = 0.26
    /// The weakest point of the colour zones along the curtain, and how deep
    /// the rays cut into its light. A higher floor and shallower rays make a
    /// fuller curtain (light mode).
    var zoneFloor: Double = 0.2
    var rayDepth: Double = 0.75
}

/// The strengths of the aurora in one appearance, with the colours already
/// picked from the palette. Held, the curtains barely grow (in dark mode
/// they dim), because the gathered light and glow already change the
/// middle; the hold reads from gathering, rim, halo and saturation.
struct AuroraLook: Sendable {
    /// The three curtain colours, in the order of `AuroraCurtain.all`
    /// (upper, lower, glow).
    var curtainColors: [Color]
    /// The colour of the gathered glow in the middle.
    var glowColor: Color
    /// The halo outside the shape while held.
    var haloColor: Color
    /// The rim gradient, leading to trailing.
    var rimColors: [Color]

    /// The ground under everything, at rest and the extra at full hold.
    var baseColor: Color
    var base: CGFloat
    var baseHeld: CGFloat
    /// Veil opacity at rest and the extra at full hold (negative: the
    /// veil dims while held).
    var veil: CGFloat
    var veilHeld: CGFloat
    /// Per curtain, in the order of `curtainColors`.
    var curtains: [AuroraCurtainTuning]
    /// The gathered glow in the middle at full hold, and how far it grows
    /// with the hold: its radius across (a fraction of the width, on top
    /// of 0.1) and its radius upwards (a fraction of the height, on top
    /// of 0.45).
    var glow: CGFloat
    var glowSpreadX: CGFloat = 0.32
    var glowSpreadY: CGFloat = 0.45
    /// Whether there is glass over the aurora, and its tint.
    var hasGlass: Bool
    var glassTint: Color?
    /// Rim opacity at rest and the extra at full hold.
    var rim: CGFloat
    var rimHeld: CGFloat
    /// Saturation of the aurora at rest (full at the end of a hold).
    var saturation: Double = 0.85
    /// Light-mode extras that make the shape read as a glass object on a
    /// light screen; zero (not drawn) in dark mode and the opaque variant.
    /// `lightEdge`: a white inner edge along the top. `shadeEdge`: a faint
    /// inner edge in the ink colour along the bottom. `lift`: a soft shadow
    /// under the shape (outside only).
    var lightEdge: CGFloat = 0
    var shadeEdge: CGFloat = 0
    var lift: CGFloat = 0
    /// The colour of the shade edge and the lift.
    var shadeColor: Color
    /// Draws the aurora on the glass instead of behind it (light mode):
    /// light-mode glass lightens whatever lies behind it.
    var auroraOverGlass = false
    /// The label's ink, and the fine shadow that keeps it sharp.
    var ink: Color
    var inkShadow: Color

    /// - Parameters:
    ///   - labelSpan: share of the width the label covers; widens the calm
    ///     middle (the dark curtains in light mode, all curtains in dark
    ///     mode).
    ///   - intensity: 0 … 2, scales the curtains and the glow. Each look
    ///     has its own strengths, so 1 reads equally lively in light and
    ///     dark mode; in dark mode the light rises more gently above 1.
    ///   - darkLook: which calibration dark mode uses; no effect in light
    ///     mode or the opaque variant.
    static func resolve(
        palette: AuroraPalette,
        colorScheme: ColorScheme,
        isOpaque: Bool,
        labelSpan: Double,
        intensity: Double,
        darkLook: AuroraDarkLook = .gathered
    ) -> AuroraLook {
        let curtainColors = [palette.upper, palette.lower, palette.glow]
        let rimColors = [palette.lower, palette.glow, palette.upper]
        let strength = CGFloat(intensity)

        if isOpaque {
            // Reduce Transparency / Increase Contrast: the dark ground,
            // solid, in both appearances, with the aurora at 60 % of its
            // usual strength on it and a clear rim. Light ink.
            return AuroraLook(
                curtainColors: curtainColors,
                glowColor: palette.glow,
                haloColor: palette.lower,
                rimColors: rimColors,
                baseColor: palette.dark.ground,
                base: 1, baseHeld: 0,
                veil: 0.28 * 0.6 * strength, veilHeld: 0.04 * 0.6 * strength,
                curtains: .uniform(hem: 0.7),
                glow: 0.12 * 0.6 * strength,
                hasGlass: false,
                rim: 0.6, rimHeld: 0.3,
                shadeColor: palette.dark.ground,
                ink: palette.dark.ink,
                inkShadow: palette.dark.ground.opacity(0.35)
            )
        }
        if colorScheme == .dark && darkLook == .classic {
            // The classic dark look: clear glass over a quieter aurora on
            // the deep ground. All three curtains share one plain tuning
            // (no plateau, `labelSpan` has no effect), the veil grows a
            // little while held instead of dimming, the ground deepens, and
            // the gathered glow is only a faint, wide light. Intensity
            // scales veil and glow linearly, so 1 is exactly this look.
            return AuroraLook(
                curtainColors: curtainColors,
                glowColor: palette.glow,
                haloColor: palette.lower,
                rimColors: rimColors,
                baseColor: palette.dark.ground,
                base: 0.05, baseHeld: 0.70,
                veil: 0.32 * strength, veilHeld: 0.04 * strength,
                curtains: .uniform(hem: 0.6),
                glow: 0.06 * strength,
                hasGlass: true,
                rim: 0.22, rimHeld: 0.33,
                saturation: 0.85,
                shadeColor: palette.dark.ground,
                ink: palette.dark.ink,
                inkShadow: palette.dark.ground.opacity(0.35)
            )
        }
        if colorScheme == .dark {
            // Clear glass over the aurora on the deep ground, as lively at
            // intensity 1 as light mode: on a dark screen the curtains need
            // more light of their own, so they are fuller (zone floor,
            // shallower rays) and their hems brighter, but much calmer
            // behind the label (out to `labelSpan / 2 - 0.18` fully calm,
            // as in light mode). Body is set so the curtains just stay
            // below the canvas caps at intensity 1: they still breathe and
            // 2 still adds light. Held, the light bundles in the middle
            // into one clear spot: the curtains gather tightly (narrow,
            // little left at the ends) but keep some calm behind the label,
            // and the gathered glow is a strong, narrow, round light.
            // Meanwhile the ends fade, the ground deepens and the veil
            // dims by 60 %, so light ink stays readable right to the end.
            // Above intensity 1 the curtains rise at less than a third of
            // the rate and the glow not at all, so 2 is stronger without
            // washing out the middle.
            let rising = min(strength, 1)
            let beyond = max(strength - 1, 0)
            let veil = 0.44 * rising + 0.12 * beyond
            let plateau = max(labelSpan / 2 - 0.18, 0)
            return AuroraLook(
                curtainColors: curtainColors,
                glowColor: palette.glow,
                haloColor: palette.lower,
                rimColors: rimColors,
                baseColor: palette.dark.ground,
                base: 0.05, baseHeld: 0.70,
                veil: veil, veilHeld: -0.6 * veil,
                curtains: [
                    // Upper
                    AuroraCurtainTuning(body: 1.1, hem: 0.85, middleCalm: 0.85, middleCalmHeld: 0.6, middleWidth: 0.26, middlePlateau: plateau, gatherFloor: 0.1, gatherWidth: 0.2, zoneFloor: 0.5, rayDepth: 0.4),
                    // Lower: the strongest curtain, so a little less body
                    AuroraCurtainTuning(body: 0.9, hem: 0.85, middleCalm: 0.85, middleCalmHeld: 0.6, middleWidth: 0.26, middlePlateau: plateau, gatherFloor: 0.1, gatherWidth: 0.2, zoneFloor: 0.5, rayDepth: 0.4),
                    // Glow: the faintest curtain, so more body, a brighter
                    // hem, and while held it keeps less calm behind the
                    // label than the other two, so it fills the spot.
                    AuroraCurtainTuning(body: 1.3, hem: 1.0, middleCalm: 0.8, middleCalmHeld: 0.45, middleWidth: 0.26, middlePlateau: plateau, gatherFloor: 0.1, gatherWidth: 0.2, zoneFloor: 0.5, rayDepth: 0.4),
                ],
                // A strong, narrow, round spot; it does not grow above
                // intensity 1, so 2 only adds the curtains' light.
                glow: 0.4 * rising,
                glowSpreadX: 0.08, glowSpreadY: 0.15,
                hasGlass: true,
                rim: 0.3, rimHeld: 0.3,
                saturation: 0.9,
                shadeColor: palette.dark.ground,
                ink: palette.dark.ink,
                inkShadow: palette.dark.ground.opacity(0.35)
            )
        }
        // Light mode: light glass tinted with the ground over a faint wash
        // of it. The upper and lower curtains carry the colour at the ends
        // and keep the middle free (also while held) for the dark ink; the
        // glow curtain is the bright hem and the light that gathers. A
        // white inner edge, a faint shade and a soft shadow make the glass
        // an object on the light screen. A wide label gets a fully calm
        // plateau out to `labelSpan / 2 - 0.18` from the middle, where the
        // usual calm fall-off starts.
        let plateau = max(labelSpan / 2 - 0.18, 0)
        return AuroraLook(
            curtainColors: curtainColors,
            glowColor: palette.glow,
            haloColor: palette.lower,
            rimColors: rimColors,
            baseColor: palette.light.ground,
            base: 0.14, baseHeld: 0.1,
            veil: 0.42 * strength, veilHeld: 0.04 * strength,
            curtains: [
                // Upper
                AuroraCurtainTuning(body: 2.0, hem: 0.5, middleCalm: 0.97, middleCalmHeld: 0.97, middleWidth: 0.36, middlePlateau: plateau, gathers: false, zoneFloor: 0.5, rayDepth: 0.45),
                // Lower
                AuroraCurtainTuning(body: 2.0, hem: 0.6, middleCalm: 0.97, middleCalmHeld: 0.97, middleWidth: 0.36, middlePlateau: plateau, gathers: false, zoneFloor: 0.5, rayDepth: 0.45),
                // Glow: mostly hem
                AuroraCurtainTuning(body: 0.6, hem: 1.6, middleCalm: 0.2, middleCalmHeld: 0),
            ],
            glow: 0.55 * strength,
            hasGlass: true,
            glassTint: palette.light.ground.opacity(0.12),
            rim: 0.5, rimHeld: 0.35,
            saturation: 1,
            lightEdge: 0.9, shadeEdge: 0.16, lift: 0.16,
            shadeColor: palette.light.ink,
            auroraOverGlass: true,
            ink: palette.light.ink,
            inkShadow: Color.white.opacity(0.5)
        )
    }
}

private extension Array where Element == AuroraCurtainTuning {
    /// The same tuning for all three curtains (opaque variant, classic
    /// dark look).
    static func uniform(hem: Double) -> [AuroraCurtainTuning] {
        Array(repeating: AuroraCurtainTuning(hem: hem), count: 3)
    }
}
