# LahLah Quarks (iOS and iPadOS)

The 17 fundamental particles, interactive, in SwiftUI. Pair of `../../Android/lahlahquarksapp`. Offline, no backend.

## Identity (never change)
- Bundle id `com.tertiaryinfotech.lahlahquarks`. Android: `sg.com.tertiarycourses.lahlahquarks`. App Store id 6852945784.
- Always write "LahLah Quarks" (two capital Ls).

## Rules
- `LahLahQuarks.xcodeproj` is generated: edit `project.yml`, then `xcodegen generate`.
- `Resources/quarks.json` is generated: edit `scripts/build_data.py` and run it. It also writes the Android copy.
- `scripts/icon/make_icon.swift` writes the icons for both apps and the Play graphics.
- Change both apps together: models, quiz and tests are ports of each other.
- Colours only through `App/Theme.swift`. Text on ember is dark, never white. Default appearance is Light.
- A Nobel Prize is "for this discovery" only when the citation says so; otherwise it is "related work". Keep that distinction in the data.

## Test and release
- Simulators: "LahLah Quarks iPhone" and "LahLah Quarks iPad", passed to xcodebuild as `id=<UUID>`.
- Debug launch hooks: `SIMCTL_CHILD_LLQ_SCREEN=particle:t|build:uud|timeline|timeline:nobel|quiz|more`, `SIMCTL_CHILD_LLQ_MODE=charge|mass|forces|antimatter`.
  Particle ids: u d c s t b e mu tau nue numu nutau g gamma z w h. Dark mode: launch with `-appearance dark`.
- Release through the `asc-api-submit` skill. ASC values are in the gitignored `.env`; `ExportOptions.plist` signs by certificate SHA-1.
- Store screenshots go in the gitignored `screenshots/`; README images in `docs/`.
