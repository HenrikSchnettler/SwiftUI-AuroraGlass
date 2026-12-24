//
//  AuroraPalette.swift
//  AuroraGlass
//

import SwiftUI

/// The colours of an aurora: three curtains of light, plus a ground and an
/// ink colour for each appearance.
///
/// Every curtain has a role, so a palette reads the same way in light and
/// dark mode whatever its colours are:
///
/// - ``upper``: the highest, broadest curtain.
/// - ``lower``: the deepest curtain, hanging low in the shape.
/// - ``glow``: the bright curtain between the two. Its light gathers in the
///   middle while the button is held.
///
/// In light mode the aurora lies on a pane of light glass with dark ink.
/// ``upper`` and ``lower`` then carry the colour at the ends of the shape and
/// keep the middle free for the label, so they read best as deep, saturated
/// colours; ``glow`` should be the brightest of the three. In dark mode the
/// aurora glows behind clear glass on ``dark``'s ground with light ink.
///
///     let palette = AuroraPalette(
///         upper: .indigo,
///         lower: .blue,
///         glow: .cyan,
///         light: .init(ground: .cyan, ink: .black),
///         dark: .init(ground: .black, ink: .white)
///     )
public struct AuroraPalette: Sendable, Hashable {
    /// The highest, broadest curtain.
    public var upper: Color
    /// The deepest curtain. It also colours the halo while held.
    public var lower: Color
    /// The bright curtain whose light gathers while held; also the glow in
    /// the middle. (The light-mode glass is tinted with ``light``'s ground,
    /// which defaults to this colour.)
    public var glow: Color
    /// Ground and ink in light mode.
    public var light: AuroraAppearanceColors
    /// Ground and ink in dark mode, and in the opaque variant used with
    /// Reduce Transparency or Increase Contrast (in both appearances).
    public var dark: AuroraAppearanceColors

    /// Creates a palette.
    ///
    /// - Parameters:
    ///   - upper: the highest, broadest curtain.
    ///   - lower: the deepest curtain; also the halo while held.
    ///   - glow: the bright curtain that gathers while held.
    ///   - light: ground and ink in light mode. Defaults to a faint wash of
    ///     `glow` with near-black ink.
    ///   - dark: ground and ink in dark mode and the opaque variant.
    ///     Defaults to a near-black night sky with white ink.
    public init(
        upper: Color,
        lower: Color,
        glow: Color,
        light: AuroraAppearanceColors? = nil,
        dark: AuroraAppearanceColors? = nil
    ) {
        self.upper = upper
        self.lower = lower
        self.glow = glow
        self.light = light ?? AuroraAppearanceColors(
            ground: glow,
            ink: Color(red: 0.06, green: 0.07, blue: 0.12)
        )
        self.dark = dark ?? AuroraAppearanceColors(
            ground: Color(red: 0.04, green: 0.05, blue: 0.10),
            ink: .white
        )
    }
}

/// The ground under the aurora and the ink of the label, for one appearance.
public struct AuroraAppearanceColors: Sendable, Hashable {
    /// The colour under the curtains. Light mode uses it as a faint wash
    /// and as the tint of the glass; dark mode as a deep ground that darkens
    /// further while held, so light ink keeps its contrast.
    public var ground: Color
    /// The label's colour (text and symbols).
    public var ink: Color

    /// Creates the colours of one appearance.
    public init(ground: Color, ink: Color) {
        self.ground = ground
        self.ink = ink
    }
}

// MARK: - Presets

extension AuroraPalette {
    /// Classic northern lights: violet, teal and green over a night sky.
    /// The default.
    public static let aurora = AuroraPalette(
        upper: Color(red: 0.48, green: 0.36, blue: 1.00),
        lower: Color(red: 0.04, green: 0.56, blue: 0.52),
        glow: Color(red: 0.30, green: 0.89, blue: 0.62),
        light: AuroraAppearanceColors(
            ground: Color(red: 0.30, green: 0.89, blue: 0.62),
            ink: Color(red: 0.05, green: 0.09, blue: 0.18)
        ),
        dark: AuroraAppearanceColors(
            ground: Color(red: 0.03, green: 0.06, blue: 0.13),
            ink: .white
        )
    )

    /// Cold polar light: indigo, ocean blue and ice cyan.
    public static let glacier = AuroraPalette(
        upper: Color(red: 0.30, green: 0.34, blue: 0.86),
        lower: Color(red: 0.07, green: 0.45, blue: 0.82),
        glow: Color(red: 0.40, green: 0.88, blue: 0.96),
        light: AuroraAppearanceColors(
            ground: Color(red: 0.40, green: 0.88, blue: 0.96),
            ink: Color(red: 0.04, green: 0.09, blue: 0.20)
        ),
        dark: AuroraAppearanceColors(
            ground: Color(red: 0.02, green: 0.07, blue: 0.16),
            ink: .white
        )
    )

    /// A warm solar glow: deep orange, amber and gold.
    public static let solar = AuroraPalette(
        upper: Color(red: 0.86, green: 0.36, blue: 0.10),
        lower: Color(red: 0.80, green: 0.52, blue: 0.00),
        glow: Color(red: 1.00, green: 0.83, blue: 0.36),
        light: AuroraAppearanceColors(
            ground: Color(red: 1.00, green: 0.83, blue: 0.36),
            ink: Color(red: 0.16, green: 0.08, blue: 0.02)
        ),
        dark: AuroraAppearanceColors(
            ground: Color(red: 0.11, green: 0.05, blue: 0.02),
            ink: .white
        )
    )
}
