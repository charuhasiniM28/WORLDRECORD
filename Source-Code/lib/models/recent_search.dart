import 'dictionary_entry.dart';

/// A persisted record of a previously searched English or Tamil term.
class RecentSearchItem {
  const RecentSearchItem({
    required this.query,
    required this.direction,
    required this.searchedAt,
  });

  final String query;
  final LanguageDirection direction;
  final DateTime searchedAt;

  bool get isTamil => direction == LanguageDirection.tamilToEnglish;

  Map<String, Object> toJson() => <String, Object>{
        'query': query,
        'direction': direction.name,
        'searchedAt': searchedAt.toIso8601String(),
      };

  factory RecentSearchItem.fromJson(Map<String, dynamic> json) {
    final rawDir = json['direction'] as String?;
    final direction = rawDir == LanguageDirection.tamilToEnglish.name
        ? LanguageDirection.tamilToEnglish
        : LanguageDirection.englishToTamil;
    final rawDate = json['searchedAt'] as String?;
    final parsedDate =
        rawDate != null ? DateTime.tryParse(rawDate) : null;
    return RecentSearchItem(
      query: (json['query'] as String? ?? '').trim(),
      direction: direction,
      searchedAt: parsedDate ?? DateTime.now(),
    );
  }
}
