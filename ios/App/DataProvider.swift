import PSNProfileKit

/// The one place to plug in a data source: return your `ProfileDataProvider` here.
///
/// Called once, when the app starts. While this returns nil, the app opens but only says that no
/// data provider is set up.
func makeDataProvider() -> (any ProfileDataProvider)? {
    nil
}
