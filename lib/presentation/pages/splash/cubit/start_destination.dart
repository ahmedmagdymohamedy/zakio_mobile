/// Where the app opens after the splash (1_introduction, US-01).
enum StartDestination {
  /// First launch on this phone: the introduction.
  introduction,

  /// The introduction was seen but nobody is signed in: sign-in.
  authentication,

  /// A parent is signed in: their home (the children list).
  home;

  /// A signed-in parent always goes home — even if this phone never showed
  /// the introduction (a session restored after a reinstall).
  static StartDestination resolve({required bool hasSeenIntro, required bool isSignedIn}) {
    if (isSignedIn) return home;
    return hasSeenIntro ? authentication : introduction;
  }
}
