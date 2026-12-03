import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:zakio/core/managers/logger_manager.dart';
import 'package:zakio/core/managers/shared_preferences_manager.dart';
import 'package:zakio/core/resources/app_assets.dart';
import 'package:zakio/core/resources/app_constants.dart';
import 'package:zakio/core/utils/utils.dart';

/// A calm background track and its file (sources and licences:
/// `assets/audio/SOURCES.md`).
enum AppMusic {
  /// The first-time introduction: a light, cheerful tune ("Happy Vibes", CC0).
  introduction(AppAssets.introMusic);

  const AppMusic(this.asset);

  final String asset;
}

/// What [AudioManager] needs from a player: one looping track at a time.
/// The app's is [_AudioplayersMusicPlayer]; tests give a stand-in.
abstract interface class MusicPlayer {
  /// Loads [asset] (a full asset path) to loop.
  Future<void> load(String asset);
  Future<void> setVolume(double volume);
  Future<void> resume();
  Future<void> pause();

  /// Stops and rewinds to the start.
  Future<void> stop();
}

/// The app's one place for sound (`.ai/rules/design_guidelines.md`, "Sound").
/// Today: one calm background track at a time.
///
/// - It **fades in** when a flow starts it and **fades out** when the flow
///   stops it — never a sudden start or cut.
/// - It **pauses at once when the app leaves the screen** (home button,
///   another app) and fades back in when the app returns.
/// - It plays **quietly** ([AppConstants.musicVolume]), **alongside** the
///   phone's other audio (it never stops the parent's podcast), and on iPhone
///   it **follows the silent switch**.
/// - The parent can mute it; that choice is remembered on the phone.
///
/// Phones only (no music on the web page). Until [init] has run — in tests —
/// every call does nothing.
abstract final class AudioManager {
  static MusicPlayer? _player;
  static AppLifecycleListener? _lifecycle;

  /// The track a screen wants now (null: silence) and the one the player holds.
  static AppMusic? _wanted;
  static AppMusic? _loaded;

  /// Loading a track into the player (shared by concurrent starts).
  static Future<void>? _loading;

  static bool _isHidden = false;
  static bool _isPlaying = false;
  static double _volume = 0;

  /// The fade running now, and its end.
  static Timer? _fade;
  static Completer<void>? _fadeDone;

  /// Bumped by every change: older, slower work sees it and gives way.
  static int _generation = 0;

  static const Duration _fadeStep = Duration(milliseconds: 40);

  static Future<void> init() async {
    if (!Utils.isMobileApp) return;
    try {
      await AudioPlayer.global.setAudioContext(_context);
      _use(_AudioplayersMusicPlayer());
    } catch (error, stackTrace) {
      LoggerManager.error("Sound is off: the audio session could not be set up", error, stackTrace);
    }
  }

  /// Runs the manager on [player] from a clean slate — for tests.
  @visibleForTesting
  static void debugUse(MusicPlayer player) {
    _endFade();
    _wanted = null;
    _loaded = null;
    _loading = null;
    _isHidden = false;
    _isPlaying = false;
    _volume = 0;
    _generation++;
    _use(player);
  }

  /// Takes [player] and, for the app's whole life, pauses whenever the app
  /// leaves the screen.
  static void _use(MusicPlayer player) {
    _player = player;
    _lifecycle?.dispose();
    _lifecycle = AppLifecycleListener(onHide: _onHide, onShow: _onShow);
  }

  /// Quiet background music: mixes with other apps' audio and, on iPhone,
  /// is silenced by the silent switch.
  static final AudioContext _context = AudioContext(
    android: const AudioContextAndroid(
      contentType: AndroidContentType.music,
      usageType: AndroidUsageType.media,
      audioFocus: AndroidAudioFocus.none,
    ),
    iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
  );

  static bool get isMusicMuted => SharedPreferencesManager.isMusicMuted();

  /// Starts [music] (fading in), or keeps it going if it already plays.
  static void playMusic(AppMusic music) {
    if (_player == null) return;
    _wanted = music;
    // Runs on its own: the screen never waits for the music.
    unawaited(_apply(AppConstants.musicFadeIn));
  }

  /// Fades the music out and stops it.
  static void stopMusic() {
    if (_player == null) return;
    _wanted = null;
    unawaited(_apply(AppConstants.musicFadeOut));
  }

  static Future<void> setMusicMuted(bool isMuted) async {
    await SharedPreferencesManager.setMusicMuted(isMuted);
    if (_player == null) return;
    await _apply(isMuted ? AppConstants.musicMuteFade : AppConstants.musicResumeFadeIn);
  }

  static void _onHide() {
    _isHidden = true;
    _generation++;
    _endFade();
    _volume = 0;
    final player = _player;
    if (_isPlaying && player != null) unawaited(_quietly(player.pause));
    _isPlaying = false;
  }

  static void _onShow() {
    _isHidden = false;
    unawaited(_apply(AppConstants.musicResumeFadeIn));
  }

  /// Brings the player in line with what is wanted now, fading over [fade].
  static Future<void> _apply(Duration fade) async {
    final player = _player;
    if (player == null) return;
    final generation = ++_generation;
    final music = _wanted;
    final shouldPlay = music != null && !isMusicMuted && !_isHidden;
    try {
      if (shouldPlay) {
        await _start(player, music, generation);
        if (generation != _generation) return;
        await _fadeTo(AppConstants.musicVolume, fade, generation);
      } else if (_isPlaying) {
        await _fadeTo(0, fade, generation);
        if (generation != _generation) return;
        _isPlaying = false;
        // A flow that ended starts from the top next time; a mute only pauses.
        await (music == null ? player.stop() : player.pause());
      }
    } catch (error, stackTrace) {
      LoggerManager.error("Background music failed", error, stackTrace);
    }
  }

  static Future<void> _start(MusicPlayer player, AppMusic music, int generation) async {
    if (_loaded != music) {
      final loading = _loading ??= _load(player, music).whenComplete(() => _loading = null);
      await loading;
    }
    if (generation != _generation || _isPlaying) return;
    await player.setVolume(_volume);
    await player.resume();
    _isPlaying = true;
    if (generation == _generation) return;
    // Something changed while it was starting (the app left the screen, the
    // flow ended): hold it at once, or bring it in line with the newest wish.
    if (_isHidden) {
      _isPlaying = false;
      await player.pause();
    } else {
      unawaited(_apply(AppConstants.musicMuteFade));
    }
  }

  static Future<void> _load(MusicPlayer player, AppMusic music) async {
    await player.load(music.asset);
    _loaded = music;
  }

  /// Moves the volume to [target] over [over], eased so it never jumps.
  /// Counted in timer ticks, so it runs the same under a test's fake clock.
  static Future<void> _fadeTo(double target, Duration over, int generation) {
    _endFade();
    final from = _volume;
    final done = _fadeDone = Completer<void>();
    final steps = (over.inMicroseconds / _fadeStep.inMicroseconds).ceil();
    _fade = Timer.periodic(_fadeStep, (timer) {
      final k = steps <= 0 ? 1.0 : (timer.tick / steps).clamp(0.0, 1.0);
      if (generation == _generation) _setVolume(from + (target - from) * Curves.easeInOut.transform(k));
      if (k >= 1 || generation != _generation) _endFade();
    });
    return done.future;
  }

  /// Stops the running fade where it is, and lets whoever waits on it go on.
  static void _endFade() {
    _fade?.cancel();
    _fade = null;
    final done = _fadeDone;
    if (done != null && !done.isCompleted) done.complete();
    _fadeDone = null;
  }

  static void _setVolume(double volume) {
    _volume = volume;
    final player = _player;
    if (player != null) unawaited(_quietly(() => player.setVolume(volume)));
  }

  /// Runs a player call whose failure must not break anything — it is logged.
  static Future<void> _quietly(Future<void> Function() call) async {
    try {
      await call();
    } catch (error, stackTrace) {
      LoggerManager.warning("A background music call failed", error, stackTrace);
    }
  }
}

/// The app's [MusicPlayer]: one `audioplayers` player, looping, reading
/// assets by their full path.
class _AudioplayersMusicPlayer implements MusicPlayer {
  final AudioPlayer _player = AudioPlayer()..audioCache = AudioCache(prefix: '');

  @override
  Future<void> load(String asset) async {
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setSource(AssetSource(asset));
  }

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> resume() => _player.resume();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();
}
