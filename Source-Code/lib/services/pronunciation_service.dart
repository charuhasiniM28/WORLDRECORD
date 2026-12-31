import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Supported spoken pronunciation languages for Translia.
enum PronunciationLanguage {
  english,
  tamil,
}

extension PronunciationLanguageX on PronunciationLanguage {
  String get locale => switch (this) {
        PronunciationLanguage.english => 'en-US',
        PronunciationLanguage.tamil => 'ta-IN',
      };

  String get label => switch (this) {
        PronunciationLanguage.english => 'English',
        PronunciationLanguage.tamil => 'தமிழ்',
      };

  String get shortLabel => switch (this) {
        PronunciationLanguage.english => 'EN',
        PronunciationLanguage.tamil => 'TA',
      };
}

/// Playback lifecycle for audio pronunciation controls.
enum PlaybackStatus {
  idle,
  playing,
  paused,
}

/// Abstraction over text-to-speech so [PronunciationController] can be tested
/// reliably without invoking platform channels.
abstract class PronunciationEngine {
  Future<void> configure({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onPause,
    required void Function(String message) onError,
  });

  Future<void> speak({
    required String text,
    required String languageCode,
    double speechRate = 0.45,
  });

  Future<void> pause();

  Future<void> stop();

  Future<void> dispose();
}

/// Platform implementation powered by `flutter_tts` for Android and Web.
class FlutterTtsPronunciationEngine implements PronunciationEngine {
  FlutterTtsPronunciationEngine({FlutterTts? tts}) : _tts = tts ?? FlutterTts();

  final FlutterTts _tts;
  bool _configured = false;

  @override
  Future<void> configure({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onPause,
    required void Function(String message) onError,
  }) async {
    if (_configured) return;
    _configured = true;
    try {
      _tts.setStartHandler(onStart);
      _tts.setCompletionHandler(onComplete);
      _tts.setCancelHandler(onComplete);
      _tts.setPauseHandler(onPause);
      _tts.setErrorHandler((dynamic message) {
        final details = message?.toString().trim() ?? '';
        onError(
          details.isEmpty
              ? 'Pronunciation audio is unavailable on this device.'
              : details,
        );
      });
    } on MissingPluginException {
      _configured = false;
    } catch (_) {
      _configured = false;
    }
  }

  @override
  Future<void> speak({
    required String text,
    required String languageCode,
    double speechRate = 0.45,
  }) async {
    await _tts.setLanguage(languageCode);
    await _tts.setSpeechRate(speechRate);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    await _tts.speak(text);
  }

  @override
  Future<void> pause() async {
    await _tts.pause();
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
  }

  @override
  Future<void> dispose() async {
    try {
      await _tts.stop();
    } catch (_) {
      // Ignore shutdown errors on unsupported/headless platforms.
    }
  }
}

/// Coordinates play, pause, resume, and stop state for English and Tamil
/// word pronunciation audio across Translia screens.
class PronunciationController extends ChangeNotifier {
  PronunciationController({PronunciationEngine? engine})
      : _engine = engine ?? FlutterTtsPronunciationEngine();

  final PronunciationEngine _engine;

  /// App-wide default speech rate synced from user Settings (`0.25–0.85`).
  static double defaultSpeechRate = 0.45;

  PlaybackStatus _status = PlaybackStatus.idle;
  String? _activeKey;
  PronunciationLanguage? _activeLanguage;
  String? _errorMessage;
  bool _initialized = false;
  bool _disposed = false;

  PlaybackStatus get status => _status;
  String? get activeKey => _activeKey;
  PronunciationLanguage? get activeLanguage => _activeLanguage;
  String? get errorMessage => _errorMessage;

  bool isPlaying(String key) =>
      _activeKey == key && _status == PlaybackStatus.playing;

  bool isPaused(String key) =>
      _activeKey == key && _status == PlaybackStatus.paused;

  bool isActive(String key) =>
      _activeKey == key && _status != PlaybackStatus.idle;

  void _safeNotify() {
    if (!_disposed) notifyListeners();
  }

  Future<void> _ensureConfigured() async {
    if (_initialized) return;
    _initialized = true;
    await _engine.configure(
      onStart: () {
        if (_activeKey == null) return;
        _status = PlaybackStatus.playing;
        _safeNotify();
      },
      onComplete: () {
        _status = PlaybackStatus.idle;
        _activeKey = null;
        _activeLanguage = null;
        _safeNotify();
      },
      onPause: () {
        if (_activeKey == null) return;
        _status = PlaybackStatus.paused;
        _safeNotify();
      },
      onError: (String message) {
        _status = PlaybackStatus.idle;
        _activeKey = null;
        _activeLanguage = null;
        _errorMessage = message;
        _safeNotify();
      },
    );
  }

  /// Toggles playback for [key]. If [key] is currently playing, it pauses.
  /// If paused, it resumes by re-speaking the word cleanly across platforms.
  Future<void> togglePlayPause({
    required String key,
    required String text,
    required PronunciationLanguage language,
    double? speechRate,
  }) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    final effectiveRate = (speechRate ?? defaultSpeechRate).clamp(0.25, 0.85);

    await _ensureConfigured();
    _errorMessage = null;

    if (isPlaying(key)) {
      _status = PlaybackStatus.paused;
      _safeNotify();
      try {
        await _engine.pause();
      } catch (_) {
        // State stays paused so the user can replay cleanly.
      }
      return;
    }

    if (_activeKey != null && _activeKey != key) {
      try {
        await _engine.stop();
      } catch (_) {
        // Ignore stop errors before starting a new utterance.
      }
    }

    _activeKey = key;
    _activeLanguage = language;
    _status = PlaybackStatus.playing;
    _safeNotify();

    try {
      await _engine.speak(
        text: trimmed,
        languageCode: language.locale,
        speechRate: effectiveRate,
      );
    } on MissingPluginException {
      _status = PlaybackStatus.idle;
      _activeKey = null;
      _activeLanguage = null;
      _errorMessage =
          'Audio pronunciation is not supported on this platform yet.';
      _safeNotify();
    } catch (_) {
      _status = PlaybackStatus.idle;
      _activeKey = null;
      _activeLanguage = null;
      _errorMessage =
          'Unable to play ${language.label} pronunciation right now.';
      _safeNotify();
    }
  }

  /// Stops active pronunciation audio and resets state to idle.
  Future<void> stop() async {
    if (_status == PlaybackStatus.idle && _activeKey == null) return;
    _status = PlaybackStatus.idle;
    _activeKey = null;
    _activeLanguage = null;
    _safeNotify();
    try {
      await _engine.stop();
    } catch (_) {
      // Ignore stop failures cleanly.
    }
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  @override
  void dispose() {
    _disposed = true;
    _engine.dispose();
    super.dispose();
  }
}
