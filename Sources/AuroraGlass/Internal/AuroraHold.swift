//
//  AuroraHold.swift
//  AuroraGlass
//

import Foundation

/// The hold progress as a function of time, so it is drawn by the same
/// clock as the curtains (at most 30 fps) instead of by a SwiftUI animation
/// at the full display rate. Pressing rises linearly to 1 over the hold
/// duration from wherever the light is; releasing springs back to 0 with a
/// damped spring (response 0.45 s, damping 0.85).
struct AuroraHold: Equatable, Sendable {
    /// Seconds after which the spring back counts as settled.
    static let settleTime: TimeInterval = 0.9

    private(set) var pressStart: Date?
    private(set) var releaseStart: Date?
    private var from: Double = 0

    /// Whether the progress changes over time right now.
    var isMoving: Bool {
        pressStart != nil || releaseStart != nil
    }

    func progress(at date: Date, duration: Double) -> Double {
        if let pressStart {
            let elapsed = max(date.timeIntervalSince(pressStart), 0)
            return min(from + (1 - from) * elapsed / max(duration, 0.01), 1)
        }
        if let releaseStart {
            let elapsed = max(date.timeIntervalSince(releaseStart), 0)
            guard elapsed < Self.settleTime else { return 0 }
            let omega = 2 * Double.pi / 0.45
            let damping = 0.85
            let damped = omega * (1 - damping * damping).squareRoot()
            let envelope = exp(-damping * omega * elapsed)
            let value = envelope * (cos(damped * elapsed) + damping * omega / damped * sin(damped * elapsed))
            return min(max(from * value, 0), 1)
        }
        return 0
    }

    mutating func press(at date: Date, duration: Double) {
        from = progress(at: date, duration: duration)
        pressStart = date
        releaseStart = nil
    }

    mutating func release(at date: Date, duration: Double) {
        from = progress(at: date, duration: duration)
        pressStart = nil
        releaseStart = from > 0.001 ? date : nil
    }

    /// Springs back from the full, completed state (after a completion is
    /// reset), wherever the hold itself stood.
    mutating func springBackFromComplete(at date: Date) {
        from = 1
        pressStart = nil
        releaseStart = date
    }

    /// Ends a spring back that has run its course, so the clock can rest.
    mutating func settle() {
        guard pressStart == nil else { return }
        releaseStart = nil
        from = 0
    }
}
