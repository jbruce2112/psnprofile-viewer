# PSN Profile Viewer

PSN Profile Viewer is an Android and iOS app for viewing PlayStation trophy progress: a player's games, the trophies in each game, and overall stats. Data is saved on the device for offline use.

> [!IMPORTANT]
> **The apps don't include a data source.** To use them, you need to write a data provider and build the apps yourself. Without one they open, but only say that no data provider is set up.

<table border="0">
  <tr>
    <td><img src="docs/screenshots/game-list.png" /></td>
    <td><img src="docs/screenshots/trophy-list.png" /></td>
    <td><img src="docs/screenshots/account.png" /></td>
  </tr>
</table>

_The Android app with a data provider connected._

## Adding a data provider

A provider loads two things for a PSN ID: the profile with its list of games, and the trophies in one game. The apps handle storage, offline use and the screens, so nothing else needs to change.

| | Android | iOS |
| --- | --- | --- |
| Implement | [`ProfileDataProvider`](app/src/main/java/com/bruce32/psnprofileviewer/provider/ProfileDataProvider.kt) | [`ProfileDataProvider`](ios/PSNProfileKit/Sources/PSNProfileKit/ProfileDataProvider.swift) |
| Return it from | [`createDataProvider()`](app/src/main/java/com/bruce32/psnprofileviewer/provider/CreateDataProvider.kt) | [`makeDataProvider()`](ios/App/DataProvider.swift) |
| Data types | [`model/`](app/src/main/java/com/bruce32/psnprofileviewer/model) | [`Models.swift`](ios/PSNProfileKit/Sources/PSNProfileKit/Models.swift) |

On Android:

```kotlin
class MyDataProvider : ProfileDataProvider {
    override suspend fun profileAndGames(psnId: String): ProfileAndGames = TODO()
    override suspend fun trophies(gameId: String, psnId: String): List<Trophy> = TODO()
}

fun createDataProvider(context: Context): ProfileDataProvider? = MyDataProvider()
```

On iOS:

```swift
struct MyDataProvider: ProfileDataProvider {
    func profileAndGames(psnId: String) async throws -> ProfileAndGames { fatalError("TODO") }
    func trophies(gameId: String, psnId: String) async throws -> [Trophy] { fatalError("TODO") }
}

func makeDataProvider() -> (any ProfileDataProvider)? { MyDataProvider() }
```

Things to know:

- Throw an error when data can't be loaded. The apps keep showing what they have already saved.
- `Game.id` can be any stable ID. The apps pass it back to `trophies` to load that game.
- On Android, `Profile.psnId` and every `playerPsnId` must match the requested PSN ID, ignoring case.
- World rank and country rank are optional, and are hidden when missing.
- If you switch providers, clear the app's data first, because games saved under the old IDs stay in the list.

## Building

- **Android:** open the repository in Android Studio, or run `./gradlew assembleDebug`. Runs on Android 13 or later.
- **iOS:** see [ios/README.md](ios/README.md).

## License
The code is licensed under the MIT license.
