//
//  AuroraShape.swift
//  AuroraGlass
//

import SwiftUI

/// The outline of an aurora: the glass, the clip of the curtains and the
/// hit area of the buttons.
///
/// A concrete shape type, so it can live in ``AuroraGlassStyle`` and in the
/// environment. Use ``capsule`` (the default) for buttons, or
/// ``roundedRectangle(cornerRadius:)`` for cards and tiles.
nonisolated public struct AuroraShape: InsettableShape, Sendable, Hashable {
    private enum Kind: Sendable, Hashable {
        case capsule
        case roundedRectangle(cornerRadius: CGFloat)
        case circle
    }

    private let kind: Kind
    private var insetAmount: CGFloat = 0

    private init(kind: Kind) {
        self.kind = kind
    }

    /// A capsule: fully rounded ends. The default.
    public static let capsule = AuroraShape(kind: .capsule)

    /// A circle, for round icon buttons. Pair it with a label style that
    /// does not fill the width (`AuroraLabelStyle(horizontalPadding: 0,
    /// fillsWidth: false)`) and a square frame, so the circle fits the label.
    public static let circle = AuroraShape(kind: .circle)

    /// A rectangle with continuous rounded corners.
    ///
    /// - Parameter cornerRadius: the corner radius in points (at least 0).
    public static func roundedRectangle(cornerRadius: CGFloat) -> AuroraShape {
        AuroraShape(kind: .roundedRectangle(cornerRadius: max(cornerRadius, 0)))
    }

    public func path(in rect: CGRect) -> Path {
        let rect = rect.insetBy(dx: insetAmount, dy: insetAmount)
        guard rect.width > 0, rect.height > 0 else { return Path() }
        switch kind {
        case .capsule:
            return Capsule(style: .continuous).path(in: rect)
        case .circle:
            return Circle().path(in: rect)
        case .roundedRectangle(let cornerRadius):
            return RoundedRectangle(cornerRadius: max(cornerRadius - insetAmount, 0), style: .continuous)
                .path(in: rect)
        }
    }

    public func inset(by amount: CGFloat) -> AuroraShape {
        var shape = self
        shape.insetAmount += amount
        return shape
    }
}
