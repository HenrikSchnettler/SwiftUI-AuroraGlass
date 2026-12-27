//
//  ContentView.swift
//  AuroraGlassDemo
//
//  One screen that shows every part of AuroraGlass: the tap button, the
//  hold button (completion and cancel), the modifier on a custom view with
//  a progress slider, palettes, intensity 1 and 2, light and dark, and the
//  accessibility variants.
//

import AuroraGlass
import SwiftUI

struct ContentView: View {
    @State private var appearance: AppearanceChoice = .system
    @State private var palette: PaletteChoice = .aurora
    @State private var intensity: IntensityChoice = .standard
    @State private var hapticsEnabled = true
    @State private var simulatesReduceMotion = false
    @State private var simulatesOpaque = false

    @State private var taps = 0
    @State private var confirms = 0
    @State private var cancels = 0
    @State private var lastHoldEvent = "none"

    @State private var cardProgress = 0.0
    @State private var cardComplete = false

    private var style: AuroraGlassStyle {
        AuroraGlassStyle(
            palette: palette.palette,
            intensity: intensity.value,
            hapticsEnabled: hapticsEnabled,
            forcesReducedMotion: simulatesReduceMotion,
            forcesOpaque: simulatesOpaque
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                Text("AuroraGlass")
                    .font(.largeTitle.bold())
                    .accessibilityAddTraits(.isHeader)

                pickers
                tapSection
                holdSection
                modifierSection
                accessibilitySection
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 12)
        }
        .background(Color(.systemGroupedBackground))
        .auroraGlassStyle(style)
        .preferredColorScheme(appearance.colorScheme)
    }

    // MARK: - Sections

    private var pickers: some View {
        VStack(spacing: 10) {
            Picker("Appearance", selection: $appearance) {
                ForEach(AppearanceChoice.allCases) { choice in
                    Text(choice.rawValue).tag(choice)
                }
            }
            .pickerStyle(.segmented)

            Picker("Palette", selection: $palette) {
                ForEach(PaletteChoice.allCases) { choice in
                    Text(choice.rawValue).tag(choice)
                }
            }
            .pickerStyle(.segmented)

            Picker("Intensity", selection: $intensity) {
                ForEach(IntensityChoice.allCases) { choice in
                    Text(choice.rawValue).tag(choice)
                }
            }
            .pickerStyle(.segmented)
        }
    }

    private var tapSection: some View {
        DemoSection(title: "Tap", detail: "Tapped \(taps) \(taps == 1 ? "time" : "times")") {
            AuroraButton("Continue", systemImage: "arrow.right") {
                taps += 1
            }
        }
    }

    private var holdSection: some View {
        DemoSection(
            title: "Hold",
            detail: "Last: \(lastHoldEvent) · Confirmed \(confirms) · Cancelled \(cancels)"
        ) {
            AuroraHoldButton("Hold to confirm", systemImage: "checkmark") {
                confirms += 1
                lastHoldEvent = "Confirmed"
            } onCancel: {
                cancels += 1
                lastHoldEvent = "Cancelled"
            }
        }
    }

    private var modifierSection: some View {
        DemoSection(title: "Modifier on a custom view", detail: nil) {
            VStack(spacing: 10) {
                HStack(spacing: 14) {
                    Image(systemName: "icloud.and.arrow.up")
                        .font(.title2.weight(.semibold))
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Uploading library")
                            .font(.headline)
                        Text(cardComplete ? "Complete" : "\(Int((cardProgress * 100).rounded())) %")
                            .font(.subheadline.monospacedDigit())
                            .opacity(0.85)
                    }
                    Spacer(minLength: 0)
                }
                .padding(.horizontal, 20)
                .frame(maxWidth: .infinity, minHeight: 88)
                .auroraGlass(
                    progress: cardProgress,
                    isComplete: cardComplete,
                    shape: .roundedRectangle(cornerRadius: 24)
                )
                .accessibilityElement(children: .combine)

                HStack(spacing: 12) {
                    Slider(value: $cardProgress, in: 0...1)
                        .accessibilityLabel("Progress")
                    Toggle("Done", isOn: $cardComplete)
                        .fixedSize()
                }
            }
        }
    }

    private var accessibilitySection: some View {
        DemoSection(title: "Settings", detail: nil) {
            VStack(spacing: 4) {
                Toggle("Haptics", isOn: $hapticsEnabled)
                Toggle("Simulate Reduce Motion", isOn: $simulatesReduceMotion)
                Toggle("Simulate Reduce Transparency", isOn: $simulatesOpaque)
            }
            .font(.subheadline)
        }
    }
}

// MARK: - Building blocks

private struct DemoSection<Content: View>: View {
    let title: String
    let detail: String?
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.secondary)
                .textCase(.uppercase)
                .accessibilityAddTraits(.isHeader)

            content

            if let detail {
                Text(detail)
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .contentTransition(.numericText())
            }
        }
    }
}

private enum AppearanceChoice: String, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"

    var id: Self { self }

    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

private enum PaletteChoice: String, CaseIterable, Identifiable {
    case aurora = "Aurora"
    case glacier = "Glacier"
    case solar = "Solar"
    case custom = "Custom"

    var id: Self { self }

    var palette: AuroraPalette {
        switch self {
        case .aurora: .aurora
        case .glacier: .glacier
        case .solar: .solar
        // Any three colours make a palette; ground and ink get defaults.
        case .custom: AuroraPalette(upper: .indigo, lower: .orange, glow: .yellow)
        }
    }
}

private enum IntensityChoice: String, CaseIterable, Identifiable {
    case standard = "Intensity 1"
    case strong = "Intensity 2"

    var id: Self { self }

    var value: Double {
        switch self {
        case .standard: 1
        case .strong: 2
        }
    }
}

#Preview {
    ContentView()
}
