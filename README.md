# Arrow Match

A tile-matching puzzle game for iOS, designed, built and published solo.

[![Download on the App Store](https://img.shields.io/badge/App_Store-Download-0D96F6?logo=apple&logoColor=white)](https://apps.apple.com/tr/app/arrow-match/id6786664989)

## Features

- 500+ handcrafted levels with themed level groups and animated transitions
- Power-ups and an in-game gold economy
- Undo and board shuffle mechanics
- First-run onboarding tutorial
- Rewarded and banner ads via Google Mobile Ads
- Localized UI

## Tech Stack

- **Swift & SwiftUI**, iOS 16+
- **XcodeGen** for project generation (`project.yml`)
- **Google Mobile Ads SDK** via Swift Package Manager
- Build settings–driven versioning, TestFlight and App Store Connect release flow

## Getting Started

```bash
brew install xcodegen
cp Config/Secrets.example.xcconfig Config/Secrets.xcconfig
xcodegen generate
open BusJam.xcodeproj
```

`Secrets.example.xcconfig` contains Google's official AdMob test IDs, so the project builds and shows test ads out of the box. `Config/Secrets.xcconfig` is git-ignored; put your own AdMob IDs there.

> The internal project and target name is `BusJam`, the game's working title during development.

## Author

Neslihan Baysal · [LinkedIn](https://www.linkedin.com/in/neslihan-baysal)
