# PSN Profile Viewer for iOS

An iOS version of the Android app in this repository, with the same screens: games, trophies,
profile stats and switching PSN ID. Data is saved on the device for offline use.

**The app needs a data provider, which is not included.** Return yours from `makeDataProvider()` in
`App/DataProvider.swift`. See [Adding a data provider](../README.md#adding-a-data-provider).

Requires Xcode 16 or later. Runs on iOS 17 or later.

## Run

Open `PSNProfileViewer.xcodeproj`, pick a simulator and press Run. To run on a real device,
select your team under the target's Signing & Capabilities tab.

## Layout

- `App/`: SwiftUI screens.
- `PSNProfileKit/`: the data provider protocol, storage and screen state, with tests. Run them with
  `swift test --package-path PSNProfileKit`.

## Demo mode

Debug builds can open a given screen on a copy of saved data, without a provider, using these
launch arguments:

    -demoScreen games -demoStore <path to PSNProfileKit/Tests/PSNProfileKitTests/Fixtures/saved-profile.json>

`-demoScreen` is `games`, `trophies`, `profile` or `account`. Leave out `-demoStore` to see the screen
with nothing saved.
