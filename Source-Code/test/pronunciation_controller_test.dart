import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:translia/services/pronunciation_service.dart';

class _FakePronunciationEngine implements PronunciationEngine {
  VoidCallback? onStart;
  VoidCallback? onComplete;
  VoidCallback? onPause;
  void Function(String message)? onError;

  final List<String> calls = <String>[];
  String? lastText;
  String? lastLanguageCode;
  bool shouldThrowOnSpeak = false;

  @override
  Future<void> configure({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onPause,
    required void Function(String message) onError,
  }) async {
    this.onStart = onStart;
    this.onComplete = onComplete;
    this.onPause = onPause;
    this.onError = onError;
  }

  @override
  Future<void> speak({
    required String text,
    required String languageCode,
    double speechRate = 0.45,
  }) async {
    calls.add('speak:$languageCode:$text');
    if (shouldThrowOnSpeak) {
      throw Exception('TTS engine error');
    }
    lastText = text;
    lastLanguageCode = languageCode;
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
  }

  @override
  Future<void> stop() async {
    calls.add('stop');
  }

  @override
  Future<void> dispose() async {
    calls.add('dispose');
  }
}

void main() {
  group('PronunciationController', () {
    test('toggles play, pause, resume, and stop cleanly for English', () async {
      final engine = _FakePronunciationEngine();
      final controller = PronunciationController(engine: engine);

      expect(controller.status, PlaybackStatus.idle);

      // Play
      await controller.togglePlayPause(
        key: 'en_serenity',
        text: 'Serenity',
        language: PronunciationLanguage.english,
      );
      expect(controller.isPlaying('en_serenity'), isTrue);
      expect(controller.activeLanguage, PronunciationLanguage.english);
      expect(engine.lastLanguageCode, 'en-US');
      expect(engine.lastText, 'Serenity');

      // Pause
      await controller.togglePlayPause(
        key: 'en_serenity',
        text: 'Serenity',
        language: PronunciationLanguage.english,
      );
      expect(controller.isPaused('en_serenity'), isTrue);
      expect(controller.isPlaying('en_serenity'), isFalse);
      expect(engine.calls, contains('pause'));

      // Resume
      await controller.togglePlayPause(
        key: 'en_serenity',
        text: 'Serenity',
        language: PronunciationLanguage.english,
      );
      expect(controller.isPlaying('en_serenity'), isTrue);
      expect(
        engine.calls.where((c) => c == 'speak:en-US:Serenity'),
        hasLength(2),
      );

      // Stop
      await controller.stop();
      expect(controller.status, PlaybackStatus.idle);
      expect(controller.activeKey, isNull);
      expect(engine.calls, contains('stop'));

      controller.dispose();
    });

    test('switches from English word to Tamil word using ta-IN locale',
        () async {
      final engine = _FakePronunciationEngine();
      final controller = PronunciationController(engine: engine);

      await controller.togglePlayPause(
        key: 'en_bridge',
        text: 'Bridge',
        language: PronunciationLanguage.english,
      );
      expect(controller.isPlaying('en_bridge'), isTrue);

      await controller.togglePlayPause(
        key: 'ta_bridge',
        text: 'பாலம்',
        language: PronunciationLanguage.tamil,
      );
      expect(controller.isPlaying('en_bridge'), isFalse);
      expect(controller.isPlaying('ta_bridge'), isTrue);
      expect(engine.lastLanguageCode, 'ta-IN');
      expect(engine.lastText, 'பாலம்');
      expect(engine.calls, contains('stop'));

      controller.dispose();
    });

    test('resets to idle when engine reports completion', () async {
      final engine = _FakePronunciationEngine();
      final controller = PronunciationController(engine: engine);

      await controller.togglePlayPause(
        key: 'ta_light',
        text: 'ஒளி',
        language: PronunciationLanguage.tamil,
      );
      expect(controller.isPlaying('ta_light'), isTrue);

      engine.onComplete?.call();
      expect(controller.status, PlaybackStatus.idle);
      expect(controller.activeKey, isNull);

      controller.dispose();
    });

    test('exposes friendly error message and resets state when speak fails',
        () async {
      final engine = _FakePronunciationEngine()..shouldThrowOnSpeak = true;
      final controller = PronunciationController(engine: engine);

      await controller.togglePlayPause(
        key: 'ta_err',
        text: 'அமைதி',
        language: PronunciationLanguage.tamil,
      );

      expect(controller.status, PlaybackStatus.idle);
      expect(controller.errorMessage, isNotNull);

      controller.clearError();
      expect(controller.errorMessage, isNull);

      controller.dispose();
    });
  });
}
