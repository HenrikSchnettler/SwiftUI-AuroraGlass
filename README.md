# AuroraGlass

Northern lights in Liquid Glass, for SwiftUI.

AuroraGlass puts a living aurora inside a Liquid Glass shape: three curtains of light whose hems wave, whose light breathes and whose fine rays drift, on a seamless loop. Press a button and the light gathers in the middle; hold it and it builds up to a confirmation; let go early and it springs back. It never just "fills".

It comes as two ready-made buttons and one modifier:

- **`AuroraButton`** – a tap button with press feedback; the aurora gathers while pressed.
- **`AuroraHoldButton`** – press and hold to confirm, with rising haptics, cancel on release and direct VoiceOver activation.
- **`.auroraGlass(...)`** – the effect on any view of yours, driven by a hold or by your own `progress`.

<p align="center">
  <img src="docs/media/demo.gif" width="600" alt="The demo app in light mode (a tap, a hold to confirmation, a hold let go early) and in dark mode (a hold whose light bundles in the middle)">
</p>

| Light | Dark |
| --- | --- |
| <img src="docs/media/light.png" width="400" alt="Tap and hold buttons with the default aurora palette in light mode"> | <img src="docs/media/dark.png" width="400" alt="Tap and hold buttons with the default aurora palette in dark mode"> |
| **`.solar`, light** | **`.glacier`, dark (`intensity: 2`)** |
| <img src="docs/media/palette-solar-light.png" width="400" alt="Tap and hold buttons with the solar palette in light mode"> | <img src="docs/media/palette-glacier-dark.png" width="400" alt="Tap and hold buttons with the glacier palette in dark mode at intensity 2"> |

Recorded on an iPhone with the demo app in `Examples/AuroraGlassDemo`.

## Requirements

- iOS 26 or later (Liquid Glass is the core of the effect; there is no fallback for older systems)
- Swift 6 / Xcode 26

## Installation

### Swift Package Manager

In Xcode: **File › Add Package Dependencies…** and enter the repository URL:

```
https://github.com/HenrikSchnettler/SwiftUI-AuroraGlass
```

There is no tagged release yet, so choose the `main` branch as the dependency rule.

Or in `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/HenrikSchnettler/SwiftUI-AuroraGlass.git", branch: "main"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "AuroraGlass", package: "SwiftUI-AuroraGlass"),
    ]),
]
```

Then `import AuroraGlass`.

## Quick start

### Tap button

```swift
AuroraButton("Continue", systemImage: "arrow.right") {
    next()
}
```

It is a real `Button`, so `.disabled(_:)`, keyboard, pointer and VoiceOver work as usual. Any `Button` can use the same look:

```swift
Button("Continue", action: next)
    .buttonStyle(.aurora)
```

### Hold button

```swift
AuroraHoldButton("Hold to confirm", systemImage: "checkmark", duration: 2) {
    placeOrder()
} onCancel: {
    hint = "Keep holding to confirm"
}
```

By default the button returns to rest about a second after it completed. Pass `resetsAfterCompletion: false` for a one-time confirmation that stays complete.

### Your own label

Both buttons take a label builder; it gets the style's padding and height, and the aurora sets its ink colour.

```swift
AuroraButton(action: upgrade) {
    Label("Go Pro", systemImage: "sparkles")
        .font(.title3.bold())
}

AuroraHoldButton(duration: 1.5, action: unlock) {
    Label("Hold to unlock", systemImage: "lock.open")
}
```

### The modifier

Give your view its final size, then apply the effect. Drive it with `progress` (0…1), or with `isHolding` from your own gesture.

```swift
HStack {
    Image(systemName: "icloud.and.arrow.up")
    Text("Uploading library")
}
.padding()
.frame(maxWidth: .infinity, minHeight: 88)
.auroraGlass(
    progress: upload.fractionCompleted,
    isComplete: upload.isFinished,
    shape: .roundedRectangle(cornerRadius: 24)
)
```

The modifier is purely decorative: it adds no gesture, no press effect and is hidden from VoiceOver. Your view owns its gesture, label and accessibility.

## Configuration

Everything is configured through one value, `AuroraGlassStyle`, passed down the view tree:

```swift
ContentView()
    .auroraGlassStyle(AuroraGlassStyle(
        palette: .glacier,
        shape: .roundedRectangle(cornerRadius: 18),
        holdDuration: 2.4,
        hapticsEnabled: false
    ))

// Or change only the colours:
AuroraButton("Continue") { }
    .auroraGlassPalette(.solar)
```

| Property | Type | Default | What it does |
| --- | --- | --- | --- |
| `palette` | `AuroraPalette` | `.aurora` | The three curtain colours plus ground and ink for light and dark. Presets: `.aurora`, `.glacier`, `.solar`. |
| `shape` | `AuroraShape` | `.capsule` | Glass outline, clip and hit area: `.capsule`, `.circle`, `.roundedRectangle(cornerRadius:)`. |
| `holdDuration` | `Double` | `1.8` | Seconds an `AuroraHoldButton` must be held. Can be overridden per button (`duration:`). |
| `pressGatherDuration` | `Double` | `0.5` | Seconds a press on `AuroraButton` would take to gather the light fully. |
| `intensity` | `Double` | `1` | Strength of the aurora, `0` (only glass) to `2`. Calibrated per appearance, so `1` looks equally lively in light and dark mode; above `1`, dark mode rises more gently to keep the label readable. |
| `loopDuration` | `Double` | `14` | Seconds of one seamless loop of the motion; smaller is faster. |
| `label` | `AuroraLabelStyle` | `.standard` | Title font (`.headline`), symbol font, symbol placement (trailing), spacing (10), padding (22), min height (56), full width. |
| `labelSpan` | `Double` | `0.5` | Share of the width the label covers; in light mode the dark curtains keep clear of it, in dark mode all curtains stay calm across it. |
| `pressedScale` | `CGFloat` | `0.97` | How far a button gives way while pressed or held. |
| `hapticsEnabled` | `Bool` | `true` | Rising haptics while holding and a success tap on completion. |
| `darkLook` | `AuroraDarkLook` | `.gathered` | Dark-mode calibration: `.gathered` (below) or `.classic`, an earlier, more restrained look. |
| `forcesReducedMotion` | `Bool` | `false` | Always show the Reduce Motion still picture (e.g. for previews). |
| `forcesOpaque` | `Bool` | `false` | Always show the opaque Reduce Transparency variant. |

### Palettes

A palette has three curtains with fixed roles, so any colours read well in both appearances:

| Role | Used for |
| --- | --- |
| `upper` | The highest, broadest curtain. In light mode it stays at the ends. |
| `lower` | The deepest curtain and the halo while held. In light mode it stays at the ends. |
| `glow` | The bright curtain whose light gathers while held, the glow in the middle and the light-mode glass tint. |
| `light` | Ground and ink in light mode (default: a wash of `glow`, near-black ink). |
| `dark` | Ground and ink in dark mode and the opaque variant (default: a night sky, white ink). |

```swift
let brand = AuroraPalette(upper: .indigo, lower: .teal, glow: .mint)
```

For light mode, `upper` and `lower` work best as deep, saturated colours and `glow` as the brightest of the three.

## Light and dark

- **Light mode:** the aurora lies on a pane of light glass tinted with the ground colour. The dark curtains carry colour at the ends and keep the middle free for dark ink; a white top edge, a faint bottom shade and a soft shadow make the glass an object on a light screen.
- **Dark mode:** the aurora glows behind clear glass on a deep ground with light ink, with its own, stronger curtains so it looks as lively as light mode at the same `intensity`. The light stays calm in the middle behind the label (across `labelSpan`). While held it bundles into one clear spot of light in the middle as the ends fade, and the ground darkens and the curtains dim, so the label keeps its contrast right up to the end.

### Classic dark look

`darkLook: .classic` keeps dark mode closer to the glass: quieter curtains with the same calm middle for every label (`labelSpan` has no effect), a veil that grows slightly while held, a deepening ground, a faint, wide glow and a subtler rim. `intensity` scales veil and glow linearly. Light mode and the opaque variant are the same in both looks.

```swift
.auroraGlassStyle(AuroraGlassStyle(darkLook: .classic))
```

## Accessibility

Accessibility is built in, not bolted on:

- **VoiceOver:** each button is one element with the button trait and its title as label. `AuroraHoldButton`'s default action (double-tap) runs the action directly – no hold needed. All decoration is hidden from VoiceOver.
- **Reduce Motion:** the curtains stand still in a balanced picture. A hold still reads clearly through strength (in dark mode the deepening ground and dimming curtains), glow, rim and halo, and the animation clock rests completely.
- **Reduce Transparency / Increase Contrast:** an opaque variant – no glass, a solid dark ground, a quieter aurora and a clearer rim – with high-contrast light ink.
- **Dynamic Type:** labels use text styles and grow with the user's setting (single line with slight scaling for long titles; the button grows in height).
- **Haptics** can be turned off with `hapticsEnabled: false`.

## Performance

- One `Canvas` in one `TimelineView`, capped at 30 fps – no Metal view per button.
- The hold progress is computed from the same clock instead of being animated by SwiftUI, so the cap holds while it changes.
- The clock pauses off screen, while the app is inactive, at rest with Reduce Motion and once a hold completed.
- The halo blur only exists while there is progress.

## Demo app

`Examples/AuroraGlassDemo/AuroraGlassDemo.xcodeproj` references the package by path. It shows the tap button, the hold button (with confirm and cancel counters), the modifier on a custom view with a progress slider, a palette picker, an intensity switch (1 or 2), a light/dark switch and simulated accessibility settings.

## License

AuroraGlass is available under the MIT license. See [LICENSE](LICENSE).

Copyright (c) 2026 Henrik Schnettler
