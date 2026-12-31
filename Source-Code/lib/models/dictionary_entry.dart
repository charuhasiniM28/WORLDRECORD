/// Translation direction for Translia's bilingual dictionary experience.
enum LanguageDirection {
  englishToTamil,
  tamilToEnglish,
}

extension LanguageDirectionX on LanguageDirection {
  String get shortLabel => switch (this) {
        LanguageDirection.englishToTamil => 'EN → TA',
        LanguageDirection.tamilToEnglish => 'TA → EN',
      };

  String get title => switch (this) {
        LanguageDirection.englishToTamil => 'English → Tamil',
        LanguageDirection.tamilToEnglish => 'தமிழ் → English',
      };

  String get searchHint => switch (this) {
        LanguageDirection.englishToTamil => 'Search English or Tamil word...',
        LanguageDirection.tamilToEnglish => 'தமிழ் அல்லது ஆங்கில சொல் தேடு...',
      };
}

/// Offline bilingual dictionary entry with pronunciation and examples.
class DictionaryEntry {
  const DictionaryEntry({
    required this.id,
    required this.english,
    required this.tamil,
    required this.pronunciation,
    required this.partOfSpeech,
    required this.meaningEn,
    required this.meaningTa,
    required this.exampleEn,
    required this.exampleTa,
    required this.category,
  });

  final String id;
  final String english;
  final String tamil;
  final String pronunciation;
  final String partOfSpeech;
  final String meaningEn;
  final String meaningTa;
  final String exampleEn;
  final String exampleTa;
  final String category;

  bool matchesQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return true;
    return english.toLowerCase().contains(normalized) ||
        tamil.toLowerCase().contains(normalized) ||
        pronunciation.toLowerCase().contains(normalized) ||
        meaningEn.toLowerCase().contains(normalized) ||
        meaningTa.toLowerCase().contains(normalized) ||
        category.toLowerCase().contains(normalized);
  }

  /// Matches English headword, English definition, or category
  /// (case-insensitive).
  bool matchesEnglishQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    return english.toLowerCase().contains(normalized) ||
        meaningEn.toLowerCase().contains(normalized) ||
        category.toLowerCase().contains(normalized);
  }

  /// Matches Tamil Unicode text, Tamil meaning, or simplified phonetic/Tanglish
  /// spelling (ignoring slashes, hyphens, and spaces).
  bool matchesTamilQuery(String query) {
    final normalized = query.trim().toLowerCase();
    if (normalized.isEmpty) return false;
    final compactQuery = normalized.replaceAll(RegExp(r'[\s\-/]'), '');
    final compactPronunciation =
        pronunciation.toLowerCase().replaceAll(RegExp(r'[\s\-/]'), '');
    return tamil.toLowerCase().contains(normalized) ||
        meaningTa.toLowerCase().contains(normalized) ||
        compactPronunciation.contains(compactQuery);
  }

  /// Selects a deterministic word of the day from [entries] based on [date].
  static DictionaryEntry wordOfTheDay({
    DateTime? date,
    List<DictionaryEntry> entries = samples,
  }) {
    final day = date ?? DateTime.now();
    final dayIndex =
        DateTime(day.year, day.month, day.day).difference(DateTime(2026)).inDays;
    final safeIndex = ((dayIndex % entries.length) + entries.length) % entries.length;
    return entries[safeIndex];
  }

  static const List<DictionaryEntry> samples = <DictionaryEntry>[
    DictionaryEntry(
      id: 'serenity',
      english: 'Serenity',
      tamil: 'அமைதி',
      pronunciation: '/a-mai-dhi/',
      partOfSpeech: 'noun',
      meaningEn: 'A state of being calm, peaceful, and untroubled.',
      meaningTa: 'மன அமைதியான, சாந்தமான மற்றும் தெளிவான நிலை.',
      exampleEn: 'The morning lake offered complete serenity.',
      exampleTa: 'காலை ஏரி முழுமையான மன அமைதியைத் தந்தது.',
      category: 'Emotions',
    ),
    DictionaryEntry(
      id: 'bridge',
      english: 'Bridge',
      tamil: 'பாலம்',
      pronunciation: '/paa-lam/',
      partOfSpeech: 'noun',
      meaningEn: 'A structure or link connecting two sides or languages.',
      meaningTa: 'இரு பக்கங்களையும் அல்லது மொழிகளையும் இணைக்கும் வழி.',
      exampleEn: 'Language acts as a bridge between cultures.',
      exampleTa: 'மொழி கலாச்சாரங்களுக்கு இடையே பாலமாகச் செயல்படுகிறது.',
      category: 'Everyday',
    ),
    DictionaryEntry(
      id: 'light',
      english: 'Light',
      tamil: 'ஒளி',
      pronunciation: '/o-li/',
      partOfSpeech: 'noun',
      meaningEn: 'Natural or artificial radiance that makes things visible.',
      meaningTa: 'பொருட்களைக் காண உதவும் இயற்கை அல்லது செயற்கை வெளிச்சம்.',
      exampleEn: 'Warm sunlight filled the reading room.',
      exampleTa: 'வெதுவெதுப்பான சூரிய ஒளி வாசிப்பு அறையை நிரப்பியது.',
      category: 'Nature',
    ),
    DictionaryEntry(
      id: 'wisdom',
      english: 'Wisdom',
      tamil: 'அறிவு',
      pronunciation: '/a-ri-vu/',
      partOfSpeech: 'noun',
      meaningEn: 'Good judgment grounded in experience and understanding.',
      meaningTa: 'அனுபவம் மற்றும் புரிதலின் அடிப்படையில் எழும் நல்லறிவு.',
      exampleEn: 'True wisdom grows with patience and listening.',
      exampleTa: 'பொறுமையும் செவிமடுத்தலும் உண்மையான அறிவை வளர்க்கும்.',
      category: 'Values',
    ),
    DictionaryEntry(
      id: 'gratitude',
      english: 'Gratitude',
      tamil: 'நன்றி',
      pronunciation: '/nan-ri/',
      partOfSpeech: 'noun',
      meaningEn: 'The warm quality of being thankful and appreciative.',
      meaningTa: 'பெற்ற உதவிக்குப் பாராட்டும் உணர்வு.',
      exampleEn: 'She expressed heartfelt gratitude to her mentor.',
      exampleTa: 'அவர் தனது வழிகாட்டிக்கு மனமார்ந்த நன்றியைத் தெரிவித்தார்.',
      category: 'Values',
    ),
    DictionaryEntry(
      id: 'courage',
      english: 'Courage',
      tamil: 'துணிவு',
      pronunciation: '/thu-ni-vu/',
      partOfSpeech: 'noun',
      meaningEn: 'Strength of mind to face challenges without giving up.',
      meaningTa: 'சவால்களை அச்சமின்றி எதிர்கொள்ளும் மன வலிமை.',
      exampleEn: 'Speaking a new language takes courage.',
      exampleTa: 'புதிய மொழியைப் பேச துணிவு தேவை.',
      category: 'Character',
    ),
    DictionaryEntry(
      id: 'horizon',
      english: 'Horizon',
      tamil: 'அடிவானம்',
      pronunciation: '/a-di-vaa-nam/',
      partOfSpeech: 'noun',
      meaningEn: 'The distant line where the sky appears to meet the earth.',
      meaningTa: 'வானமும் பூமியும் சந்திப்பதாகத் தோன்றும் தொலைவுக் கோடு.',
      exampleEn: 'Clouds glowed orange along the horizon.',
      exampleTa: 'அடிவானம் முழுவதும் மேகங்கள் செந்நிறமாக ஒளிர்ந்தன.',
      category: 'Nature',
    ),
    DictionaryEntry(
      id: 'harmony',
      english: 'Harmony',
      tamil: 'இணக்கம்',
      pronunciation: '/i-nak-kam/',
      partOfSpeech: 'noun',
      meaningEn: 'Agreement and pleasing balance between parts or people.',
      meaningTa: 'பொருட்கள் அல்லது மனிதர்களுக்கு இடையே உள்ள ஒத்திசைவு.',
      exampleEn: 'The team worked together in harmony.',
      exampleTa: 'குழுவினர் இணக்கமாக இணைந்து பணியாற்றினர்.',
      category: 'Emotions',
    ),
    DictionaryEntry(
      id: 'curiosity',
      english: 'Curiosity',
      tamil: 'ஆர்வம்',
      pronunciation: '/aar-vam/',
      partOfSpeech: 'noun',
      meaningEn: 'A strong desire to learn, ask questions, and discover.',
      meaningTa: 'புதியவற்றை அறியவும் கற்கவும் தோன்றும் தீவிர விருப்பம்.',
      exampleEn: 'Curiosity makes vocabulary learning enjoyable.',
      exampleTa: 'ஆர்வம் சொற்களஞ்சியக் கற்றலை இனிதாக்குகிறது.',
      category: 'Learning',
    ),
    DictionaryEntry(
      id: 'kindness',
      english: 'Kindness',
      tamil: 'கருணை',
      pronunciation: '/ka-ru-nai/',
      partOfSpeech: 'noun',
      meaningEn: 'Being considerate, generous, and gentle toward others.',
      meaningTa: 'பிறரிடம் அன்பு, இரக்கம் மற்றும் பணிவு காட்டும் பண்பு.',
      exampleEn: 'Small acts of kindness brighten someone’s day.',
      exampleTa: 'சிறிய கருணைச் செயல்கள் ஒருவரின் நாளை ஒளிரச் செய்யும்.',
      category: 'Values',
    ),
    DictionaryEntry(
      id: 'journey',
      english: 'Journey',
      tamil: 'பயணம்',
      pronunciation: '/pa-ya-nam/',
      partOfSpeech: 'noun',
      meaningEn: 'Traveling from one place or stage of learning to another.',
      meaningTa: 'ஒரு இடத்திலிருந்து அல்லது நிலையிலிருந்து மற்றொன்றுக்குச் செல்லுதல்.',
      exampleEn: 'Every fluent speaker began a daily journey.',
      exampleTa: 'சரளமாகப் பேசும் ஒவ்வொருவரும் தினசரி பயணத்தையே தொடங்கினர்.',
      category: 'Learning',
    ),
    DictionaryEntry(
      id: 'resilience',
      english: 'Resilience',
      tamil: 'மனவுறுதி',
      pronunciation: '/ma-na-vu-ru-dhi/',
      partOfSpeech: 'noun',
      meaningEn: 'The ability to recover quickly and keep moving forward.',
      meaningTa: 'தடைகளைத் தாண்டி விரைவாக மீண்டு முன்னேறும் திறன்.',
      exampleEn: 'Daily practice builds steady resilience.',
      exampleTa: 'தினசரிப் பயிற்சி நிலையான மனவுறுதியை வளர்க்கிறது.',
      category: 'Character',
    ),
  ];
}
