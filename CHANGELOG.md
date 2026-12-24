# Changelog

## Unreleased

- Dark mode: the aurora is calibrated separately and now looks as lively at the default `intensity: 1` as light mode (fuller curtains and brighter hems at the ends, a calmer middle behind the label, slightly stronger rim, more saturation at rest). Above `1` it rises more gently in dark mode, so `intensity: 2` stays readable. Light mode, the opaque variant and the public API are unchanged.
- Initial version: `AuroraButton`, `AuroraHoldButton`, `AuroraButtonStyle` (`.buttonStyle(.aurora)`), the `.auroraGlass(...)` modifier, `AuroraGlassStyle` with `AuroraPalette` (`.aurora`, `.glacier`, `.solar`), `AuroraShape` and `AuroraLabelStyle`, and a demo app.
