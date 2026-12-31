import 'package:material_ui/material_ui.dart';

import '../models/dictionary_entry.dart';
import '../services/pronunciation_service.dart';
import 'tamil_english_quiz.dart';

/// English-to-Tamil translation quiz displaying an English word, four Tamil
/// options (A–D), audio pronunciation, instant feedback, and score tracking.
class EnglishTamilQuiz extends StatelessWidget {
  const EnglishTamilQuiz({
    super.key,
    required this.entries,
    required this.allEntries,
    required this.pronunciationController,
    this.maxQuestions = 10,
    this.bestScore = 0,
    this.onWordAnswered,
    this.onQuizCompleted,
  });

  final List<DictionaryEntry> entries;
  final List<DictionaryEntry> allEntries;
  final PronunciationController pronunciationController;
  final int maxQuestions;
  final int bestScore;
  final void Function(DictionaryEntry entry, bool isCorrect)? onWordAnswered;
  final void Function(int score, int total)? onQuizCompleted;

  @override
  Widget build(BuildContext context) {
    return TamilEnglishQuiz(
      entries: entries,
      allEntries: allEntries,
      pronunciationController: pronunciationController,
      direction: QuizDirection.englishToTamil,
      maxQuestions: maxQuestions,
      bestScore: bestScore,
      onWordAnswered: onWordAnswered,
      onQuizCompleted: onQuizCompleted,
    );
  }
}
