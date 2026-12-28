# PSN Profile Viewer for iOS

An iOS version of the Android app in this repository, with the same screens: games, trophies,
profile stats and switching PSN ID. Data is scraped from [PSNProfiles](https://psnprofiles.com)
and saved on the device for offline use.

Requires Xcode 16 or later. Runs on iOS 17 or later.

## Run

Open `PSNProfileViewer.xcodeproj`, pick a simulator and press Run. To run on a real device,
select your team under the target's Signing & Capabilities tab.

## Layout

- `App/`: SwiftUI screens.
- `PSNProfileKit/`: scraping, storage and screen state, with tests. Run them with
  `swift test --package-path PSNProfileKit`.

## Demo mode

Debug builds can run on saved pages instead of the live site, using these launch arguments:

    -demoFixtures <path to PSNProfileKit/Tests/PSNProfileKitTests/Fixtures> -demoScreen games

`-demoScreen` is `games`, `trophies`, `profile` or `account`.
