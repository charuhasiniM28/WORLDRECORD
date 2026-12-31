/// Kind of entry recorded inside Translia's chronological learning history.
enum LearningActivityType {
  wordStudied,
  translation,
  quiz,
  flashcards,
  fillBlanks,
  wordMatch,
  sentencePractice,
}

extension LearningActivityTypeX on LearningActivityType {
  String get label => switch (this) {
        LearningActivityType.wordStudied => 'Word',
        LearningActivityType.translation => 'Translation',
        LearningActivityType.quiz => 'Quiz',
        LearningActivityType.flashcards => 'Flashcards',
        LearningActivityType.fillBlanks => 'Fill Blanks',
        LearningActivityType.wordMatch => 'Word Match',
        LearningActivityType.sentencePractice => 'Sentence Practice',
      };

  String get labelTa => switch (this) {
        LearningActivityType.wordStudied => 'சொல்',
        LearningActivityType.translation => 'மொழிபெயர்ப்பு',
        LearningActivityType.quiz => 'வினாடி வினா',
        LearningActivityType.flashcards => 'அட்டைகள்',
        LearningActivityType.fillBlanks => 'நிரப்புதல்',
        LearningActivityType.wordMatch => 'இணைத்தல்',
        LearningActivityType.sentencePractice => 'வாக்கியம்',
      };

  bool get isCompletedActivity =>
      this != LearningActivityType.wordStudied &&
      this != LearningActivityType.translation;
}

/// Persisted record of a studied word, translation lookup, or completed
/// practice activity.
class LearningHistoryEntry {
  const LearningHistoryEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    this.entryId,
    this.detail,
    this.isTamilQuery = false,
  });

  final String id;
  final LearningActivityType type;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final String? entryId;
  final String? detail;
  final bool isTamilQuery;

  String formattedTime({DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final entryDay = DateTime(timestamp.year, timestamp.month, timestamp.day);
    final hh = timestamp.hour.toString().padLeft(2, '0');
    final mm = timestamp.minute.toString().padLeft(2, '0');
    final diffDays = today.difference(entryDay).inDays;

    if (diffDays == 0) return 'Today · $hh:$mm';
    if (diffDays == 1) return 'Yesterday · $hh:$mm';
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[timestamp.month - 1]} ${timestamp.day} · $hh:$mm';
  }

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'type': type.name,
        'title': title,
        'subtitle': subtitle,
        'timestamp': timestamp.toIso8601String(),
        'entryId': entryId,
        'detail': detail,
        'isTamilQuery': isTamilQuery,
      };

  factory LearningHistoryEntry.fromJson(Map<String, dynamic> json) {
    final rawType = json['type'] as String?;
    final type = LearningActivityType.values.firstWhere(
      (value) => value.name == rawType,
      orElse: () => LearningActivityType.wordStudied,
    );
    final rawTimestamp = json['timestamp'] as String?;
    return LearningHistoryEntry(
      id: json['id'] as String? ?? '',
      type: type,
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      timestamp:
          rawTimestamp != null ? DateTime.tryParse(rawTimestamp) ?? DateTime.now() : DateTime.now(),
      entryId: json['entryId'] as String?,
      detail: json['detail'] as String?,
      isTamilQuery: json['isTamilQuery'] as bool? ?? false,
    );
  }
}
