<img src="docs/icon.png" width="96" alt="LahLah Quarks icon">

# LahLah Quarks

![Platform](https://img.shields.io/badge/platform-iOS%20%7C%20iPadOS%2018%2B-lightgrey)
![Swift](https://img.shields.io/badge/Swift-6-orange?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/UI-SwiftUI-3776AB)

The smallest things there are, and you can play with them. Meet the 17 fundamental particles of the Standard Model,
pull a gluon until it snaps, build a proton, and see who found each particle and which Nobel Prizes followed.
It works offline and has no account, ads or trackers.

There is also an [Android version](https://github.com/alfredang/lahlahquarksapp_android).

**App Store:** version 1.0 is in review. Once approved it will be at [apps.apple.com/app/id6852945784](https://apps.apple.com/app/id6852945784).

![iPhone screens: the chart, top quark, a proton, the timeline and the photon](docs/screenshots.png)

![iPad screens: the chart and the top quark](docs/ipad.png)

## Features

- **Particles**: three generations of quarks and leptons, the gauge bosons and the Higgs boson, coloured by family, charge, mass or force, with an antimatter switch
- **Particle**: a moving picture that reacts to touch, mass, charge, spin, colour charge, lifetime, forces, discovery and Nobel Prizes
- **Build**: put quarks together to make protons, neutrons, pions and more
- **Timeline**: discoveries from the electron (1897) to the Higgs boson (2012), and the Nobel Prizes in Physics behind them
- **Quiz**: ten questions a round, with a fact after each answer
- iPhone and iPad layouts, light and dark

## Project layout

| Part | Where |
|---|---|
| Particle data, building rules and quiz | `LahLahQuarks/Models/`, `Resources/quarks.json` |
| Screens and animated pictures | `LahLahQuarks/Views/` |
| Colours and appearance | `LahLahQuarks/App/Theme.swift` |
| Dataset builder, for both apps | `scripts/build_data.py` |
| Icon and Play graphics | `scripts/icon/make_icon.swift` |

## Build and test

Needs Xcode 26 or later and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```bash
xcodegen generate
open LahLahQuarks.xcodeproj
xcodebuild -project LahLahQuarks.xcodeproj -scheme LahLahQuarks -destination 'id=<simulator UUID>' test
```

## Data

Masses, lifetimes and limits come from the [Particle Data Group](https://pdg.lbl.gov/), 2026 edition. Prize details come
from [nobelprize.org](https://www.nobelprize.org/). The descriptions and facts were written for this app.
The app is not affiliated with either organisation.

Developed by [Tertiary Infotech Academy Pte Ltd](https://www.tertiaryinfotech.com).
[Privacy](https://www.tertiaryinfotech.com/privacy) · [Terms](https://www.tertiaryinfotech.com/terms)
