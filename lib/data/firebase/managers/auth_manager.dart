/// Who is signed in — the one place the app asks.
///
/// Authentication (`user_stories/2_authentication`) is not built yet, so
/// nobody is ever signed in and the splash always sends a returning parent
/// to the sign-in hand-off. When it is built, this reads the auth SDK's
/// session from the phone (no network call), so the splash stays instant.
abstract final class AuthManager {
  static bool get isSignedIn => false;
}
