/// Proficiency tier for Translia's bilingual Tamil–English vocabulary words.
enum VocabularyLevel {
  beginner,
  intermediate,
  advanced,
}

extension VocabularyLevelX on VocabularyLevel {
  String get label => switch (this) {
        VocabularyLevel.beginner => 'Beginner',
        VocabularyLevel.intermediate => 'Intermediate',
        VocabularyLevel.advanced => 'Advanced',
      };

  String get labelTa => switch (this) {
        VocabularyLevel.beginner => 'தொடக்க நிலை',
        VocabularyLevel.intermediate => 'இடைநிலை',
        VocabularyLevel.advanced => 'மேம்பட்ட நிலை',
      };

  String get description => switch (this) {
        VocabularyLevel.beginner =>
          'Essential everyday words for greetings, home, food, and simple verbs.',
        VocabularyLevel.intermediate =>
          'Practical vocabulary for travel, work, technology, and conversations.',
        VocabularyLevel.advanced =>
          'Expressive values, literary terms, and nuanced abstract concepts.',
      };

  String get descriptionTa => switch (this) {
        VocabularyLevel.beginner =>
          'வாழ்த்துகள், வீடு, உணவு மற்றும் எளிய வினைச்சொற்கள்.',
        VocabularyLevel.intermediate =>
          'பயணம், பணி, தொழில்நுட்பம் மற்றும் உரையாடல் சொற்கள்.',
        VocabularyLevel.advanced =>
          'மதிப்புகள், இலக்கியச் சொற்கள் மற்றும் ஆழமான கருத்துகள்.',
      };
}
