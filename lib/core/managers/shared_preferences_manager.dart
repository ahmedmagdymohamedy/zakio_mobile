import 'package:shared_preferences/shared_preferences.dart';
import 'package:zakio/core/managers/logger_manager.dart';

const String _tokenKey = "token";

/// Device-scoped: the parent turned background music off.
const String _musicMutedKey = "music_muted";

/// Device-scoped: once the introduction is finished on this phone it is
/// never shown again, whoever signs in (1_introduction). Not cleared on
/// sign-out.
const String _introSeenKey = "intro_seen";

class SharedPreferencesManager {
  static late SharedPreferences _prefs;

  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // token
  static Future<void> setToken(String val) async {
    await _prefs.setString(_tokenKey, val);
  }

  static String? getToken() {
    return _prefs.getString(_tokenKey);
  }

  static Future<bool> removeToken() async {
    return await _prefs.remove(_tokenKey);
  }

  // introduction
  /// True once the parent skipped or finished the introduction on this phone.
  static bool hasSeenIntro() => _prefs.getBool(_introSeenKey) ?? false;

  // music
  static bool isMusicMuted() => _prefs.getBool(_musicMutedKey) ?? false;

  /// A failed save is logged; the choice still holds for this session.
  static Future<void> setMusicMuted(bool isMuted) async {
    try {
      await _prefs.setBool(_musicMutedKey, isMuted);
    } catch (error, stackTrace) {
      LoggerManager.error("Could not save the music setting", error, stackTrace);
    }
  }

  /// Remembers the introduction is done. A failed save is logged and
  /// reported as false — the worst case is the introduction showing again.
  static Future<bool> setIntroSeen() async {
    try {
      return await _prefs.setBool(_introSeenKey, true);
    } catch (error, stackTrace) {
      LoggerManager.error("Could not save that the introduction was seen", error, stackTrace);
      return false;
    }
  }
}
