//
//  AuroraCanvas.swift
//  AuroraGlass
//
//  The painter: one frame of the aurora in one `Canvas`. Paths, gradients
//  and a single blur; no Metal view, no per-frame allocation of views.
//

import SwiftUI

/// One frame of the aurora: the ground, three curtains of light and the
/// gathered glow.
///
/// A curtain is what real auroras look like up close: a bright lower hem
/// that waves, light rising from it and fading upwards, and fine vertical
/// rays in that light. Its hem is a sum of standing waves, so the curtain
/// ripples and changes shape in place instead of sliding sideways; its
/// height and brightness breathe; its rays and one small travelling wave
/// drift slowly. The lower curtain hangs deepest, the glow curtain above
/// it, the upper one highest, and each curtain's strength rises and falls
/// along its length, so the colour zones flow into one another. One soft
/// blur over all three keeps every edge soft.
struct AuroraCanvas: View {
    let shape: AuroraShape
    let look: AuroraLook
    let time: Double
    /// Seconds of one seamless loop.
    let period: Double
    let progress: Double
    let isStill: Bool

    /// The moment shown with Reduce Motion: all three hems apart and inside.
    private static let stillPhase: Double = 2 * .pi * 0.15

    var body: some View {
        Canvas { context, size in
            draw(in: &context, size: size)
        }
        // The pastel at rest comes from the low veil opacity; a touch less
        // saturation at rest, full at the end of a hold.
        .saturation(look.saturation + (1 - look.saturation) * progress)
        .clipShape(shape)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func draw(in context: inout GraphicsContext, size: CGSize) {
        let rect = CGRect(origin: .zero, size: size)
        context.fill(Path(rect), with: .color(look.baseColor.opacity(look.base + look.baseHeld * progress)))

        // The loop phase, taken on the raw time before anything is
        // multiplied, so nothing scales the huge absolute time. Every motion
        // runs a whole number of times per period (the phase only enters as
        // `n * phase` with whole `n`), so the loop closes exactly. Progress
        // never touches it, so pressing or springing back cannot make the
        // curtains jump.
        let phase = isStill
            ? Self.stillPhase
            : 2 * .pi * time.truncatingRemainder(dividingBy: period) / period
        // Held, the curtains calm, their hems meet in the middle and their
        // light gathers there. Not with Reduce Motion: there a hold reads
        // from strength (in dark mode: dimming), ground and glow alone.
        let gather = isStill ? 0 : progress
        let strength = Double(look.veil + look.veilHeld * progress)

        var aurora = context
        aurora.addFilter(.blur(radius: size.height * 0.04))
        aurora.drawLayer { layer in
            for index in AuroraCurtain.all.indices where index < look.curtains.count && index < look.curtainColors.count {
                AuroraCurtain.all[index].draw(
                    in: &layer,
                    size: size,
                    color: look.curtainColors[index],
                    phase: phase,
                    gather: gather,
                    strength: strength,
                    tuning: look.curtains[index]
                )
            }
        }

        // The gathered light: a glow in the middle that grows with the hold,
        // so progress reads without a fill; soft and wide in light mode, a
        // strong, narrow spot in dark mode (`glow`, `glowSpreadX/Y`).
        // Normal blending, so it never brightens the label's ground
        // towards white.
        Self.blob(
            in: &context,
            center: CGPoint(x: size.width / 2, y: size.height / 2),
            radiusX: size.width * (0.1 + look.glowSpreadX * progress),
            radiusY: size.height * (0.45 + look.glowSpreadY * progress),
            color: look.glowColor,
            opacity: look.glow * progress
        )
    }

    /// A soft elliptical light: `color` at `opacity` in the middle, nothing
    /// at its edge. Stretched horizontally, because the shape is wide.
    private static func blob(
        in context: inout GraphicsContext,
        center: CGPoint,
        radiusX: CGFloat,
        radiusY: CGFloat,
        color: Color,
        opacity: CGFloat
    ) {
        guard opacity > 0.005, radiusX > 0.5, radiusY > 0.5 else { return }
        var layer = context
        layer.translateBy(x: center.x, y: center.y)
        layer.scaleBy(x: radiusX / radiusY, y: 1)
        let circle = Path(ellipseIn: CGRect(x: -radiusY, y: -radiusY, width: radiusY * 2, height: radiusY * 2))
        layer.fill(
            circle,
            with: .radialGradient(
                Gradient(stops: [
                    .init(color: color.opacity(opacity), location: 0),
                    .init(color: color.opacity(opacity * 0.55), location: 0.45),
                    .init(color: color.opacity(0), location: 1),
                ]),
                center: .zero,
                startRadius: 0,
                endRadius: radiusY
            )
        )
    }
}

/// The motion of one aurora curtain; its colour comes from the palette.
/// Lengths are fractions of the canvas (`u` along the width, 0 at the
/// left; heights from the top), angles in radians.
struct AuroraCurtain: Sendable {
    /// Where the bright hem hangs at rest and how far it ripples.
    let hem: Double
    let amplitude: Double
    /// How far the light rises above the hem.
    let rise: Double
    /// Relative strength; the look's veil opacity scales all three.
    let strength: Double
    /// Two standing waves (`waves` per width, `beats` per loop) and one slow
    /// travelling wave make the hem.
    let waves: (Double, Double, Double)
    let beats: (Double, Double)
    let shifts: (Double, Double, Double)
    let swings: (Double, Double)
    /// Offset of the breathing and of the rays against the other curtains.
    let breath: Double
    let rays: (Double, Double)

    /// The hems meet here while held, a little under the middle, so the
    /// light rising from them gathers behind the label.
    private static let gatheredHem = 0.62
    /// Stacked bands that build the light fading up from the hem.
    private static let layers = 6
    private static let samples = 48
    private static let maskStops = 64

    /// Upper, lower and glow, the order of `AuroraLook.curtainColors`.
    static let all: [AuroraCurtain] = [
        // Upper: highest and broadest.
        AuroraCurtain(
            hem: 0.50, amplitude: 0.16, rise: 0.62, strength: 2.4,
            waves: (0.9, 1.7, 1.2), beats: (1, 2), shifts: (0.3, 1.9, 0.5), swings: (0.0, 0.8),
            breath: 0.0, rays: (0.2, 1.1)
        ),
        // Lower: deepest.
        AuroraCurtain(
            hem: 0.86, amplitude: 0.14, rise: 0.75, strength: 2.9,
            waves: (1.1, 2.2, 0.8), beats: (1, 2), shifts: (2.1, 0.4, 3.3), swings: (2.0, 2.9),
            breath: 2.1, rays: (1.7, 0.4)
        ),
        // Glow: lighter, between the two.
        AuroraCurtain(
            hem: 0.76, amplitude: 0.18, rise: 0.6, strength: 1.4,
            waves: (1.3, 2.6, 1.5), beats: (1, 3), shifts: (4.0, 2.7, 5.1), swings: (4.1, 1.3),
            breath: 4.2, rays: (3.0, 2.2)
        ),
    ]

    func draw(
        in context: inout GraphicsContext,
        size: CGSize,
        color: Color,
        phase: Double,
        gather: Double,
        strength: Double,
        tuning: AuroraCurtainTuning
    ) {
        let hemLight = tuning.hem
        let opacity = strength * self.strength * tuning.body * (0.75 + 0.25 * sin(phase + breath))
        guard opacity > 0.003, size.width > 1, size.height > 1 else { return }
        let width = Double(size.width)
        let height = Double(size.height)

        // The hem: two standing waves (ripple in place, change shape) and a
        // small, slow travelling one. Held, it calms and moves to the middle.
        let amplitude = self.amplitude * (1 - 0.55 * gather)
        let hemLine: [CGPoint] = (0...Self.samples).map { index in
            let u = Double(index) / Double(Self.samples)
            var y = self.hem + amplitude * (
                0.55 * sin(2 * .pi * waves.0 * u + shifts.0) * cos(beats.0 * phase + swings.0)
                    + 0.30 * sin(2 * .pi * waves.1 * u + shifts.1) * cos(beats.1 * phase + swings.1)
                    + 0.15 * sin(2 * .pi * waves.2 * u + phase + shifts.2)
            )
            y += (Self.gatheredHem - y) * 0.6 * gather
            return CGPoint(x: u * width, y: y * height)
        }
        // The curtain breathes: its light reaches higher and lower.
        let rise = self.rise * (1 + 0.35 * sin(2 * phase + breath)) * height
        let below = 0.025 * height
        let fullWidth = CGPoint(x: width, y: 0)

        // The light above the hem, strongest at the hem and fading upwards,
        // built from bands that all end at the hem; the rays shape it.
        context.drawLayer { body in
            let each = 1 - pow(1 - min(0.8 * opacity, 0.95), 1 / Double(Self.layers))
            for index in 1...Self.layers {
                let reach = rise * Double(index) / Double(Self.layers)
                body.fill(Self.band(hemLine, from: reach, to: below), with: .color(color.opacity(each)))
            }
            body.blendMode = .destinationIn
            body.fill(
                Path(CGRect(origin: .zero, size: size)),
                with: .linearGradient(mask(phase: phase, gather: gather, tuning: tuning, rays: true), startPoint: .zero, endPoint: fullWidth)
            )
        }
        // The bright hem itself, continuous, without rays.
        context.drawLayer { edge in
            edge.fill(Self.band(hemLine, from: 0.07 * height, to: below), with: .color(color.opacity(min(hemLight * opacity, 1))))
            edge.blendMode = .destinationIn
            edge.fill(
                Path(CGRect(origin: .zero, size: size)),
                with: .linearGradient(mask(phase: phase, gather: gather, tuning: tuning, rays: false), startPoint: .zero, endPoint: fullWidth)
            )
        }
    }

    /// The strip from `above` over the hem down to `below` under it.
    private static func band(_ hem: [CGPoint], from above: Double, to below: Double) -> Path {
        Path { path in
            path.addLines(hem.map { CGPoint(x: $0.x, y: $0.y - above) })
            path.addLines(hem.reversed().map { CGPoint(x: $0.x, y: $0.y + below) })
            path.closeSubpath()
        }
    }

    /// How strong the curtain is along its length: colour zones that swell
    /// and fade in place, the gathering towards the middle while held and,
    /// for the light above the hem, the rays.
    private func mask(phase: Double, gather: Double, tuning: AuroraCurtainTuning, rays: Bool) -> Gradient {
        Gradient(stops: (0...Self.maskStops).map { index in
            let u = Double(index) / Double(Self.maskStops)
            let zone = tuning.zoneFloor + (1 - tuning.zoneFloor) * (0.5 + 0.5 * sin(2 * .pi * 0.6 * u + shifts.2) * cos(phase + swings.0))
            let centre = exp(-pow((u - 0.5) / tuning.gatherWidth, 2))
            // At rest the light is calmer behind the label (the middle) and
            // fuller towards the ends, so the label stays readable while the
            // aurora shows around it. Held, that gives way to the gathering,
            // fully or in part (dark mode keeps some calm under the light
            // ink), unless the look keeps the middle calm (the dark curtains
            // under the dark ink of light mode); those calm a little and
            // keep to the ends.
            let middleCalm = tuning.middleCalm + (tuning.middleCalmHeld - tuning.middleCalm) * gather
            let offCentre = max(abs(u - 0.5) - tuning.middlePlateau, 0)
            let calm = 1 - middleCalm * exp(-pow(offCentre / tuning.middleWidth, 2))
            let gathering = tuning.gathers
                ? 1 - (1 - tuning.gatherFloor) * gather * (1 - centre)
                : 1 - 0.3 * gather
            var amount = zone * calm * gathering
            if rays {
                // Fine rays drifting slowly in opposite directions, so they
                // shimmer rather than slide.
                let ray = 0.5 + 0.5 * (
                    0.65 * sin(2 * .pi * 7 * u + phase + self.rays.0)
                        + 0.35 * sin(2 * .pi * 12 * u - 2 * phase + self.rays.1)
                )
                amount *= 1 - tuning.rayDepth + tuning.rayDepth * pow(ray, 1.6)
            }
            return Gradient.Stop(color: .white.opacity(amount), location: u)
        })
    }
}
