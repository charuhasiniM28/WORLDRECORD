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
    this.pronunciationEn = '',
    this.partOfSpeechTa = '',
    this.synonymsEn = const <String>[],
    this.synonymsTa = const <String>[],
  });

  final String id;
  final String english;
  final String tamil;
  final String pronunciation;
  final String pronunciationEn;
  final String partOfSpeech;
  final String partOfSpeechTa;
  final String meaningEn;
  final String meaningTa;
  final String exampleEn;
  final String exampleTa;
  final String category;
  final List<String> synonymsEn;
  final List<String> synonymsTa;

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
      pronunciationEn: '/sə-ˈren-ə-ti/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'A state of being calm, peaceful, and untroubled.',
      meaningTa: 'மன அமைதியான, சாந்தமான மற்றும் தெளிவான நிலை.',
      exampleEn: 'The morning lake offered complete serenity.',
      exampleTa: 'காலை ஏரி முழுமையான மன அமைதியைத் தந்தது.',
      category: 'Emotions',
      synonymsEn: <String>['Calm', 'Peace', 'Tranquility'],
      synonymsTa: <String>['சாந்தம்', 'நிம்மதி', 'தெளிவு'],
    ),
    DictionaryEntry(
      id: 'bridge',
      english: 'Bridge',
      tamil: 'பாலம்',
      pronunciation: '/paa-lam/',
      pronunciationEn: '/brɪdʒ/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'A structure or link connecting two sides or languages.',
      meaningTa: 'இரு பக்கங்களையும் அல்லது மொழிகளையும் இணைக்கும் வழி.',
      exampleEn: 'Language acts as a bridge between cultures.',
      exampleTa: 'மொழி கலாச்சாரங்களுக்கு இடையே பாலமாகச் செயல்படுகிறது.',
      category: 'Everyday',
      synonymsEn: <String>['Link', 'Connection', 'Span'],
      synonymsTa: <String>['இணைப்பு', 'தொடர்பு', 'வழி'],
    ),
    DictionaryEntry(
      id: 'light',
      english: 'Light',
      tamil: 'ஒளி',
      pronunciation: '/o-li/',
      pronunciationEn: '/laɪt/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'Natural or artificial radiance that makes things visible.',
      meaningTa: 'பொருட்களைக் காண உதவும் இயற்கை அல்லது செயற்கை வெளிச்சம்.',
      exampleEn: 'Warm sunlight filled the reading room.',
      exampleTa: 'வெதுவெதுப்பான சூரிய ஒளி வாசிப்பு அறையை நிரப்பியது.',
      category: 'Nature',
      synonymsEn: <String>['Radiance', 'Glow', 'Brightness'],
      synonymsTa: <String>['வெளிச்சம்', 'பிரகாசம்', 'கதிர்'],
    ),
    DictionaryEntry(
      id: 'wisdom',
      english: 'Wisdom',
      tamil: 'அறிவு',
      pronunciation: '/a-ri-vu/',
      pronunciationEn: '/ˈwɪz-dəm/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'Good judgment grounded in experience and understanding.',
      meaningTa: 'அனுபவம் மற்றும் புரிதலின் அடிப்படையில் எழும் நல்லறிவு.',
      exampleEn: 'True wisdom grows with patience and listening.',
      exampleTa: 'பொறுமையும் செவிமடுத்தலும் உண்மையான அறிவை வளர்க்கும்.',
      category: 'Values',
      synonymsEn: <String>['Insight', 'Sagacity', 'Judgment'],
      synonymsTa: <String>['ஞானம்', 'விவேகம்', 'புரிதல்'],
    ),
    DictionaryEntry(
      id: 'gratitude',
      english: 'Gratitude',
      tamil: 'நன்றி',
      pronunciation: '/nan-ri/',
      pronunciationEn: '/ˈɡræt-ɪ-tuːd/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'The warm quality of being thankful and appreciative.',
      meaningTa: 'பெற்ற உதவிக்குப் பாராட்டும் உணர்வு.',
      exampleEn: 'She expressed heartfelt gratitude to her mentor.',
      exampleTa: 'அவர் தனது வழிகாட்டிக்கு மனமார்ந்த நன்றியைத் தெரிவித்தார்.',
      category: 'Values',
      synonymsEn: <String>['Thankfulness', 'Appreciation', 'Recognition'],
      synonymsTa: <String>['நன்றியுணர்வு', 'பாராட்டு', 'வணக்கம்'],
    ),
    DictionaryEntry(
      id: 'courage',
      english: 'Courage',
      tamil: 'துணிவு',
      pronunciation: '/thu-ni-vu/',
      pronunciationEn: '/ˈkɜːr-ɪdʒ/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'Strength of mind to face challenges without giving up.',
      meaningTa: 'சவால்களை அச்சமின்றி எதிர்கொள்ளும் மன வலிமை.',
      exampleEn: 'Speaking a new language takes courage.',
      exampleTa: 'புதிய மொழியைப் பேச துணிவு தேவை.',
      category: 'Character',
      synonymsEn: <String>['Bravery', 'Valor', 'Boldness'],
      synonymsTa: <String>['வீரம்', 'தைரியம்', 'மனவுறுதி'],
    ),
    DictionaryEntry(
      id: 'horizon',
      english: 'Horizon',
      tamil: 'அடிவானம்',
      pronunciation: '/a-di-vaa-nam/',
      pronunciationEn: '/hə-ˈraɪ-zən/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'The distant line where the sky appears to meet the earth.',
      meaningTa: 'வானமும் பூமியும் சந்திப்பதாகத் தோன்றும் தொலைவுக் கோடு.',
      exampleEn: 'Clouds glowed orange along the horizon.',
      exampleTa: 'அடிவானம் முழுவதும் மேகங்கள் செந்நிறமாக ஒளிர்ந்தன.',
      category: 'Nature',
      synonymsEn: <String>['Skyline', 'Vista', 'Outlook'],
      synonymsTa: <String>['தொடுவானம்', 'வானெல்லை', 'எல்லைக்கோடு'],
    ),
    DictionaryEntry(
      id: 'harmony',
      english: 'Harmony',
      tamil: 'இணக்கம்',
      pronunciation: '/i-nak-kam/',
      pronunciationEn: '/ˈhɑːr-mə-ni/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'Agreement and pleasing balance between parts or people.',
      meaningTa: 'பொருட்கள் அல்லது மனிதர்களுக்கு இடையே உள்ள ஒத்திசைவு.',
      exampleEn: 'The team worked together in harmony.',
      exampleTa: 'குழுவினர் இணக்கமாக இணைந்து பணியாற்றினர்.',
      category: 'Emotions',
      synonymsEn: <String>['Balance', 'Unity', 'Concord'],
      synonymsTa: <String>['ஒத்திசைவு', 'ஒற்றுமை', 'சமநிலை'],
    ),
    DictionaryEntry(
      id: 'curiosity',
      english: 'Curiosity',
      tamil: 'ஆர்வம்',
      pronunciation: '/aar-vam/',
      pronunciationEn: '/ˌkjʊr-i-ˈɒs-ə-ti/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'A strong desire to learn, ask questions, and discover.',
      meaningTa: 'புதியவற்றை அறியவும் கற்கவும் தோன்றும் தீவிர விருப்பம்.',
      exampleEn: 'Curiosity makes vocabulary learning enjoyable.',
      exampleTa: 'ஆர்வம் சொற்களஞ்சியக் கற்றலை இனிதாக்குகிறது.',
      category: 'Learning',
      synonymsEn: <String>['Interest', 'Wonder', 'Inquisitiveness'],
      synonymsTa: <String>['விருப்பம்', 'அறியாசை', 'ஆவல்'],
    ),
    DictionaryEntry(
      id: 'kindness',
      english: 'Kindness',
      tamil: 'கருணை',
      pronunciation: '/ka-ru-nai/',
      pronunciationEn: '/ˈkaɪnd-nəs/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'Being considerate, generous, and gentle toward others.',
      meaningTa: 'பிறரிடம் அன்பு, இரக்கம் மற்றும் பணிவு காட்டும் பண்பு.',
      exampleEn: 'Small acts of kindness brighten someone’s day.',
      exampleTa: 'சிறிய கருணைச் செயல்கள் ஒருவரின் நாளை ஒளிரச் செய்யும்.',
      category: 'Values',
      synonymsEn: <String>['Compassion', 'Gentleness', 'Warmth'],
      synonymsTa: <String>['இரக்கம்', 'அன்பு', 'தயவு'],
    ),
    DictionaryEntry(
      id: 'journey',
      english: 'Journey',
      tamil: 'பயணம்',
      pronunciation: '/pa-ya-nam/',
      pronunciationEn: '/ˈdʒɜːr-ni/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'Traveling from one place or stage of learning to another.',
      meaningTa: 'ஒரு இடத்திலிருந்து அல்லது நிலையிலிருந்து மற்றொன்றுக்குச் செல்லுதல்.',
      exampleEn: 'Every fluent speaker began a daily journey.',
      exampleTa: 'சரளமாகப் பேசும் ஒவ்வொருவரும் தினசரி பயணத்தையே தொடங்கினர்.',
      category: 'Learning',
      synonymsEn: <String>['Voyage', 'Path', 'Expedition'],
      synonymsTa: <String>['பிரயாணம்', 'வழி', 'பயணவழி'],
    ),
    DictionaryEntry(
      id: 'resilience',
      english: 'Resilience',
      tamil: 'மனவுறுதி',
      pronunciation: '/ma-na-vu-ru-dhi/',
      pronunciationEn: '/rɪ-ˈzɪl-jəns/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'The ability to recover quickly and keep moving forward.',
      meaningTa: 'தடைகளைத் தாண்டி விரைவாக மீண்டு முன்னேறும் திறன்.',
      exampleEn: 'Daily practice builds steady resilience.',
      exampleTa: 'தினசரிப் பயிற்சி நிலையான மனவுறுதியை வளர்க்கிறது.',
      category: 'Character',
      synonymsEn: <String>['Strength', 'Grit', 'Perseverance'],
      synonymsTa: <String>['விடாமுயற்சி', 'தாங்குதிறன்', 'உறுதி'],
    ),
  ];
}
