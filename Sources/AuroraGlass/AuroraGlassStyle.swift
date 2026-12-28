//
//  AuroraGlassStyle.swift
//  AuroraGlass
//

import SwiftUI

/// Everything about how an aurora looks and behaves, in one value.
///
/// Every property has a default, so change only what you need and pass the
/// style down the view tree with ``SwiftUICore/View/auroraGlassStyle(_:)``.
/// ``AuroraButton``, ``AuroraHoldButton`` and
/// ``SwiftUICore/View/auroraGlass(isHolding:progress:isComplete:holdDuration:shape:)``
/// read it from the environment.
///
///     ContentView()
///         .auroraGlassStyle(AuroraGlassStyle(
///             palette: .glacier,
///             shape: .roundedRectangle(cornerRadius: 18),
///             holdDuration: 2.4
///         ))
public struct AuroraGlassStyle: Sendable, Hashable {
    /// The colours. Default: ``AuroraPalette/aurora``.
    public var palette: AuroraPalette
    /// The outline of the glass. Default: ``AuroraShape/capsule``.
    public var shape: AuroraShape
    /// Seconds a ``AuroraHoldButton`` must be held before it acts.
    /// Default: 1.8.
    public var holdDuration: Double
    /// Seconds a press of ``AuroraButton`` would take to gather the light
    /// fully; a quick tap shows a fraction of it. Default: 0.5.
    public var pressGatherDuration: Double
    /// How strong the aurora is, from 0 (only glass) to 2. Default: 1.
    /// Light and dark mode have their own strengths, so 1 looks equally
    /// lively in both; above 1, dark mode rises more gently, so the
    /// middle behind light ink stays readable.
    public var intensity: Double
    /// Seconds of one seamless loop of the curtains' motion; smaller is
    /// faster. Default: 14.
    public var loopDuration: Double
    /// The label's layout and fonts for the buttons' title-and-symbol
    /// initialisers. Default: ``AuroraLabelStyle/standard``.
    public var label: AuroraLabelStyle
    /// Share of the shape's width the label covers, centred (0 to 1). In
    /// light mode the dark ``AuroraPalette/upper`` and
    /// ``AuroraPalette/lower`` curtains keep clear of this span; in dark
    /// mode all curtains stay calm across it. So a long label stays
    /// readable to its first and last letter. Default: 0.5.
    public var labelSpan: Double
    /// How far a button gives way while pressed or held (0.5 … 1.1).
    /// Default: 0.97.
    public var pressedScale: CGFloat
    /// Whether ``AuroraHoldButton`` plays its rising haptics and the
    /// success tap. Default: `true`.
    public var hapticsEnabled: Bool
    /// How dark mode calibrates the aurora. Light mode and the opaque
    /// variant are not affected. Default: ``AuroraDarkLook/gathered``.
    public var darkLook: AuroraDarkLook
    /// Shows the still picture of Reduce Motion even when the system setting
    /// is off, for example to preview it. Default: `false`.
    public var forcesReducedMotion: Bool
    /// Shows the opaque variant of Reduce Transparency and Increase Contrast
    /// even when those settings are off. Default: `false`.
    public var forcesOpaque: Bool

    /// Creates a style. Every parameter is optional.
    public init(
        palette: AuroraPalette = .aurora,
        shape: AuroraShape = .capsule,
        holdDuration: Double = 1.8,
        pressGatherDuration: Double = 0.5,
        intensity: Double = 1,
        loopDuration: Double = 14,
        label: AuroraLabelStyle = .standard,
        labelSpan: Double = 0.5,
        pressedScale: CGFloat = 0.97,
        hapticsEnabled: Bool = true,
        darkLook: AuroraDarkLook = .gathered,
        forcesReducedMotion: Bool = false,
        forcesOpaque: Bool = false
    ) {
        self.palette = palette
        self.shape = shape
        self.holdDuration = holdDuration
        self.pressGatherDuration = pressGatherDuration
        self.intensity = intensity
        self.loopDuration = loopDuration
        self.label = label
        self.labelSpan = labelSpan
        self.pressedScale = pressedScale
        self.hapticsEnabled = hapticsEnabled
        self.darkLook = darkLook
        self.forcesReducedMotion = forcesReducedMotion
        self.forcesOpaque = forcesOpaque
    }

    /// The default style.
    public static let `default` = AuroraGlassStyle()

    // Sanitised values, so a careless style can never divide by zero or
    // run the clock backwards.
    var resolvedHoldDuration: Double { Self.positive(holdDuration, fallback: 1.8) }
    var resolvedPressGatherDuration: Double { Self.positive(pressGatherDuration, fallback: 0.5) }
    var resolvedLoopDuration: Double { Self.positive(loopDuration, fallback: 14, minimum: 1) }
    var resolvedIntensity: Double { intensity.isFinite ? min(max(intensity, 0), 2) : 1 }
    var resolvedPressedScale: CGFloat { pressedScale.isFinite ? min(max(pressedScale, 0.5), 1.1) : 0.97 }
    var resolvedLabelSpan: Double { labelSpan.isFinite ? min(max(labelSpan, 0), 1) : 0.5 }

    static func positive(_ value: Double, fallback: Double, minimum: Double = 0.05) -> Double {
        value.isFinite && value > 0 ? max(value, minimum) : fallback
    }
}

/// How the aurora looks in dark mode.
public enum AuroraDarkLook: Sendable, Hashable {
    /// Full curtains that stay calm behind the label (``AuroraGlassStyle/labelSpan``)
    /// and, while held, dim around one clear, strong spot of light in the
    /// middle. As lively as light mode at intensity 1. The default.
    case gathered
    /// The earlier, more restrained calibration: quieter curtains with the
    /// same calm middle for every label, slightly stronger while held,
    /// a faint wide glow and a subtler rim. ``AuroraGlassStyle/labelSpan``
    /// has no effect in this look.
    case classic
}

/// Where the symbol sits next to the title.
public enum AuroraSymbolPlacement: Sendable, Hashable {
    /// Before the title.
    case leading
    /// After the title (the default, like an arrow pointing on).
    case trailing
}

/// Layout and fonts of the label that ``AuroraButton`` and
/// ``AuroraHoldButton`` build from a title and a system image. Labels you
/// build yourself with the `label:` initialisers keep their own fonts but
/// get the same padding and height.
public struct AuroraLabelStyle: Sendable, Hashable {
    /// The title's font. Default: `.headline`.
    public var font: Font
    /// The symbol's font. Default: `.subheadline.weight(.bold)`.
    public var symbolFont: Font
    /// Where the symbol sits. Default: ``AuroraSymbolPlacement/trailing``.
    public var symbolPlacement: AuroraSymbolPlacement
    /// Space between title and symbol. Default: 10.
    public var spacing: CGFloat
    /// Inner padding at the leading and trailing edge. Default: 22.
    public var horizontalPadding: CGFloat
    /// The minimum height of the button. Default: 56.
    public var minHeight: CGFloat
    /// Whether the button takes the full available width. Default: `true`.
    public var fillsWidth: Bool

    /// Creates a label style. Every parameter is optional.
    public init(
        font: Font = .headline,
        symbolFont: Font = .subheadline.weight(.bold),
        symbolPlacement: AuroraSymbolPlacement = .trailing,
        spacing: CGFloat = 10,
        horizontalPadding: CGFloat = 22,
        minHeight: CGFloat = 56,
        fillsWidth: Bool = true
    ) {
        self.font = font
        self.symbolFont = symbolFont
        self.symbolPlacement = symbolPlacement
        self.spacing = spacing
        self.horizontalPadding = horizontalPadding
        self.minHeight = minHeight
        self.fillsWidth = fillsWidth
    }

    /// Headline title, bold symbol after it, full width, 56 pt high.
    public static let standard = AuroraLabelStyle()
}

// MARK: - Environment

extension EnvironmentValues {
    /// The style that aurora views in this part of the hierarchy use.
    /// Set it with ``SwiftUICore/View/auroraGlassStyle(_:)``.
    @Entry public var auroraGlassStyle: AuroraGlassStyle = .default
}

extension View {
    /// Sets the style of every ``AuroraButton``, ``AuroraHoldButton`` and
    /// `auroraGlass` view inside this view.
    ///
    ///     Form { … }
    ///         .auroraGlassStyle(AuroraGlassStyle(palette: .solar, hapticsEnabled: false))
    public func auroraGlassStyle(_ style: AuroraGlassStyle) -> some View {
        environment(\.auroraGlassStyle, style)
    }

    /// Changes only the palette of the current aurora style.
    ///
    ///     AuroraButton("Continue") { … }
    ///         .auroraGlassPalette(.glacier)
    public func auroraGlassPalette(_ palette: AuroraPalette) -> some View {
        modifier(AuroraPaletteModifier(palette: palette))
    }
}

private struct AuroraPaletteModifier: ViewModifier {
    let palette: AuroraPalette
    @Environment(\.auroraGlassStyle) private var style

    func body(content: Content) -> some View {
        var style = style
        style.palette = palette
        return content.environment(\.auroraGlassStyle, style)
    }
}
