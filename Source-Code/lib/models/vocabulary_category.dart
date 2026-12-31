/// Curated bilingual vocabulary topic shown in Translia's categories section.
class VocabularyCategory {
  const VocabularyCategory({
    required this.id,
    required this.title,
    required this.titleTa,
    required this.description,
  });

  final String id;
  final String title;
  final String titleTa;
  final String description;

  /// The 7 core everyday learning topics.
  static const List<VocabularyCategory> all = <VocabularyCategory>[
    VocabularyCategory(
      id: 'daily_life',
      title: 'Daily Life',
      titleTa: 'தினசரி வாழ்க்கை',
      description: 'Common words for routines, home, and everyday moments.',
    ),
    VocabularyCategory(
      id: 'education',
      title: 'Education',
      titleTa: 'கல்வி',
      description: 'Essential terms for school, study, and learning.',
    ),
    VocabularyCategory(
      id: 'travel',
      title: 'Travel',
      titleTa: 'பயணம்',
      description: 'Useful words for trips, directions, and transit.',
    ),
    VocabularyCategory(
      id: 'business',
      title: 'Business',
      titleTa: 'வணிகம்',
      description: 'Key vocabulary for meetings, offices, and commerce.',
    ),
    VocabularyCategory(
      id: 'food',
      title: 'Food',
      titleTa: 'உணவு',
      description: 'Everyday terms for meals, drinks, and dining.',
    ),
    VocabularyCategory(
      id: 'technology',
      title: 'Technology',
      titleTa: 'தொழில்நுட்பம்',
      description: 'Modern words for computers, apps, and the web.',
    ),
    VocabularyCategory(
      id: 'communication',
      title: 'Communication',
      titleTa: 'தொடர்பு',
      description: 'Practical words for messages, talks, and questions.',
    ),
  ];
}
