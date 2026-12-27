# Changelog

## Unreleased

- Dark mode: the aurora is calibrated separately and now looks as lively at the default `intensity: 1` as light mode (fuller curtains and brighter hems at the ends, a calmer middle behind the label that now also follows `labelSpan`, slightly stronger rim, more saturation at rest). While held, the light bundles into one clear spot in the middle (a tighter gathering and a stronger, narrower glow) as the ends fade; the ground deepens and the curtains dim, so light ink stays readable right before the end. The curtains stay below the canvas caps at `1`, so they keep breathing; above `1` the light rises more gently in dark mode, so `intensity: 2` stays readable with every preset palette. Light mode, the opaque variant and the public API are unchanged.
- Initial version: `AuroraButton`, `AuroraHoldButton`, `AuroraButtonStyle` (`.buttonStyle(.aurora)`), the `.auroraGlass(...)` modifier, `AuroraGlassStyle` with `AuroraPalette` (`.aurora`, `.glacier`, `.solar`), `AuroraShape` and `AuroraLabelStyle`, and a demo app.
