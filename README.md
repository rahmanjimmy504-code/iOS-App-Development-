# Convertly — Unit Converter for iOS

A clean, fast, **100% offline** unit converter built with SwiftUI. No third-party
dependencies, no ads, no tracking, no data collection.

**Free and open source** under the [MIT License](LICENSE) — clone it and build it
yourself, no account or fee required.

## Features
- 8 categories: Length, Mass, Temperature, Speed, Volume, Area, Time, Digital
- Real-time conversion as you type
- One-tap swap between units
- Copy results to clipboard
- Remembers your last category and units (`@AppStorage`)
- Works fully on-device — no network needed

## Requirements
- iOS 17.0 or later
- Xcode 15+ (for building)
- Swift 5.9+

## Build & Run
```bash
git clone https://github.com/rahmanjimmy504-code/iOS-App-Development-.git
cd iOS-App-Development-
open iOSAppDev.xcodeproj
```
Select a simulator (or a connected device) and press **Run**.

## Project Layout
| File | Purpose |
|---|---|
| `iOSAppDev/ConvertlyApp.swift` | App entry point |
| `iOSAppDev/Converter.swift`   | Unit data + conversion logic |
| `iOSAppDev/ContentView.swift` | SwiftUI UI |

## App Store readiness
- Full app-icon set in `Assets.xcassets/AppIcon.appiconset`
- Auto-generated launch screen (no missing-launch-screen rejection)
- Privacy policy in `PrivacyPolicy.md`
- Listing metadata in `AppStore/metadata.md`
- Bundle ID `com.rahmanjimmy504.convertly`, version `1.0`

## License
MIT
