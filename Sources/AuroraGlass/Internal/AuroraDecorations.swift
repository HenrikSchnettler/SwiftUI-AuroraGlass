//
//  AuroraDecorations.swift
//  AuroraGlass
//
//  The glass and the light-mode details around the aurora: edges and lift.
//

import SwiftUI

/// Clear Liquid Glass in `shape`, or nothing when `hasGlass` is false.
/// `.clear` because the glass sits on its own artwork (the aurora). Not
/// `.interactive()`: the buttons give their own press feedback, and the
/// glass's press highlight would brighten the shape under the label.
struct AuroraGlassLayer: ViewModifier {
    let shape: AuroraShape
    let hasGlass: Bool
    let tint: Color?

    func body(content: Content) -> some View {
        if !hasGlass {
            content
        } else if let tint {
            content.glassEffect(.clear.tint(tint), in: shape)
        } else {
            content.glassEffect(.clear, in: shape)
        }
    }
}

/// The inner edges of a glass object in light mode: white light caught
/// along the top that fades before the middle, and a faint shade along the
/// bottom.
struct AuroraGlassEdges: View {
    let shape: AuroraShape
    let light: CGFloat
    let shade: CGFloat
    let shadeColor: Color

    var body: some View {
        ZStack {
            if light > 0 {
                shape
                    .inset(by: 0.75)
                    .stroke(
                        LinearGradient(
                            stops: [
                                .init(color: .white.opacity(light), location: 0),
                                .init(color: .white.opacity(light * 0.25), location: 0.35),
                                .init(color: .white.opacity(0), location: 0.55),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1.5
                    )
            }
            if shade > 0 {
                shape
                    .inset(by: 0.75)
                    .stroke(
                        LinearGradient(
                            stops: [
                                .init(color: shadeColor.opacity(0), location: 0.5),
                                .init(color: shadeColor.opacity(shade), location: 1),
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        ),
                        lineWidth: 1.5
                    )
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// A soft shadow under the shape, cut out inside the shape so it never
/// darkens the glass itself.
struct AuroraLift: View {
    let shape: AuroraShape
    let color: Color
    let opacity: CGFloat

    var body: some View {
        shape
            .fill(color.opacity(opacity))
            .blur(radius: 9)
            .offset(y: 5)
            .mask {
                ZStack {
                    Rectangle().padding(-40)
                    shape.blendMode(.destinationOut)
                }
                .compositingGroup()
            }
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}
