import 'dart:math' as math;

import 'dictionary_entry.dart';

/// Captures a single answered question inside a bilingual translation quiz.
class QuizAnswerRecord {
  const QuizAnswerRecord({
    required this.entry,
    required this.selectedOption,
    required this.isCorrect,
  });

  final DictionaryEntry entry;
  final DictionaryEntry selectedOption;
  final bool isCorrect;
}

/// Aggregated quiz outcome containing score totals, correct/incorrect answer
/// breakdowns, and tiered bilingual performance feedback.
class QuizResult {
  const QuizResult({
    required this.quizTitle,
    required this.isEnglishToTamil,
    required this.answers,
    required this.bestStreak,
    this.previousBestScore = 0,
  });

  final String quizTitle;
  final bool isEnglishToTamil;
  final List<QuizAnswerRecord> answers;
  final int bestStreak;
  final int previousBestScore;

  int get totalQuestions => answers.length;

  List<QuizAnswerRecord> get correctAnswers =>
      answers.where((a) => a.isCorrect).toList();

  List<QuizAnswerRecord> get incorrectAnswers =>
      answers.where((a) => !a.isCorrect).toList();

  int get correctCount => correctAnswers.length;

  int get incorrectCount => incorrectAnswers.length;

  int get totalScore => correctCount;

  int get bestScore => math.max(previousBestScore, totalScore);

  bool get isNewBestScore =>
      totalScore > 0 && totalScore > previousBestScore;

  int get accuracyPercent => totalQuestions == 0
      ? 0
      : ((correctCount / totalQuestions) * 100).round();

  String get performanceTitle {
    final pct = accuracyPercent;
    if (pct >= 90) return 'Outstanding! · மிகச் சிறப்பு!';
    if (pct >= 75) return 'Great Job! · அருமை!';
    if (pct >= 50) return 'Good Progress! · நன்று!';
    return 'Keep Practicing! · தொடர்ந்து பயிற்சி செய்யுங்கள்!';
  }

  String get performanceFeedback {
    final pct = accuracyPercent;
    if (pct >= 90) {
      return 'You have a strong command of these Tamil–English translations. Try a higher vocabulary level next!';
    }
    if (pct >= 75) {
      return 'Solid accuracy! Review the few missed words below to reach a perfect score.';
    }
    if (pct >= 50) {
      return 'You are building momentum. Revisit the missed translations with flashcards and audio.';
    }
    return 'Every great learner starts here. Practice the missed words slowly and retake the quiz.';
  }

  String get performanceTip {
    if (incorrectCount == 0) {
      return 'Tip: Switch quiz directions or explore the next proficiency level to keep growing.';
    }
    return isEnglishToTamil
        ? 'Tip: Read the Tamil script aloud and pair each word with its example sentence.'
        : 'Tip: Listen to the Tamil pronunciation first, then recall the English meaning before looking at options.';
  }
}
