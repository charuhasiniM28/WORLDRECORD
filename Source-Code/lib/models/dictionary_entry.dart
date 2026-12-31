import 'vocabulary_level.dart';

export 'vocabulary_level.dart';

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

/// A bilingual usage example pairing an English sentence with its clear Tamil
/// translation, a short context label, and an optional usage note.
class UsageExample {
  const UsageExample({
    required this.context,
    required this.english,
    required this.tamil,
    this.note = '',
  });

  final String context;
  final String english;
  final String tamil;
  final String note;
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
    this.examples = const <UsageExample>[],
    this.level = VocabularyLevel.beginner,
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
  final List<UsageExample> examples;
  final VocabularyLevel level;

  /// Returns structured [examples] when available, falling back to the primary
  /// [exampleEn] / [exampleTa] pair.
  List<UsageExample> get allExamples => examples.isNotEmpty
      ? examples
      : <UsageExample>[
          UsageExample(
            context: 'Everyday',
            english: exampleEn,
            tamil: exampleTa,
          ),
        ];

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
      level: VocabularyLevel.advanced,
      synonymsEn: <String>['Calm', 'Peace', 'Tranquility'],
      synonymsTa: <String>['சாந்தம்', 'நிம்மதி', 'தெளிவு'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Nature',
          english: 'The morning lake offered complete serenity.',
          tamil: 'காலை ஏரி முழுமையான மன அமைதியைத் தந்தது.',
          note: 'Literally: “மன அமைதி” refers to peace of mind.',
        ),
        UsageExample(
          context: 'Daily Life',
          english: 'Deep breathing brings serenity during busy hours.',
          tamil: 'பரபரப்பான நேரங்களில் ஆழமான மூச்சு மன அமைதியைத் தரும்.',
        ),
      ],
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
      examples: <UsageExample>[
        UsageExample(
          context: 'Culture',
          english: 'Language acts as a bridge between cultures.',
          tamil: 'மொழி கலாச்சாரங்களுக்கு இடையே பாலமாகச் செயல்படுகிறது.',
          note: '“பாலமாக” means “as a bridge”.',
        ),
        UsageExample(
          context: 'Travel',
          english: 'We walked across the bridge at sunset.',
          tamil: 'சூரிய அஸ்தமனத்தின் போது நாங்கள் பாலத்தைக் கடந்தோம்.',
        ),
      ],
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
      examples: <UsageExample>[
        UsageExample(
          context: 'Home',
          english: 'Warm sunlight filled the reading room.',
          tamil: 'வெதுவெதுப்பான சூரிய ஒளி வாசிப்பு அறையை நிரப்பியது.',
        ),
        UsageExample(
          context: 'Evening',
          english: 'Please turn on the light in the study.',
          tamil: 'படிப்பு அறையில் விளக்கு ஒளியைப் போடவும்.',
          note: '“ஒளி” is the literary word; “விளக்கு” means lamp.',
        ),
      ],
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
      level: VocabularyLevel.advanced,
      synonymsEn: <String>['Insight', 'Sagacity', 'Judgment'],
      synonymsTa: <String>['ஞானம்', 'விவேகம்', 'புரிதல்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Learning',
          english: 'True wisdom grows with patience and listening.',
          tamil: 'பொறுமையும் செவிமடுத்தலும் உண்மையான அறிவை வளர்க்கும்.',
        ),
        UsageExample(
          context: 'Family',
          english: 'Grandparents share wisdom through simple stories.',
          tamil: 'தாத்தா பாட்டிகள் எளிய கதைகள் மூலம் அறிவைப் பகிர்கிறார்கள்.',
        ),
      ],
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
      level: VocabularyLevel.advanced,
      synonymsEn: <String>['Thankfulness', 'Appreciation', 'Recognition'],
      synonymsTa: <String>['நன்றியுணர்வு', 'பாராட்டு', 'வணக்கம்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Mentorship',
          english: 'She expressed heartfelt gratitude to her mentor.',
          tamil: 'அவர் தனது வழிகாட்டிக்கு மனமார்ந்த நன்றியைத் தெரிவித்தார்.',
        ),
        UsageExample(
          context: 'Everyday',
          english: 'Saying “நன்றி” shows respect and gratitude.',
          tamil: '“நன்றி” என்று சொல்வது மரியாதையையும் நன்றியுணர்வையும் காட்டும்.',
        ),
      ],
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
      level: VocabularyLevel.advanced,
      synonymsEn: <String>['Bravery', 'Valor', 'Boldness'],
      synonymsTa: <String>['வீரம்', 'தைரியம்', 'மனவுறுதி'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Language',
          english: 'Speaking a new language takes courage.',
          tamil: 'புதிய மொழியைப் பேச துணிவு தேவை.',
        ),
        UsageExample(
          context: 'Work',
          english: 'She had the courage to ask a tough question.',
          tamil: 'கடினமான கேள்வியைக் கேட்க அவருக்குத் துணிவு இருந்தது.',
        ),
      ],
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
      level: VocabularyLevel.advanced,
      synonymsEn: <String>['Skyline', 'Vista', 'Outlook'],
      synonymsTa: <String>['தொடுவானம்', 'வானெல்லை', 'எல்லைக்கோடு'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Nature',
          english: 'Clouds glowed orange along the horizon.',
          tamil: 'அடிவானம் முழுவதும் மேகங்கள் செந்நிறமாக ஒளிர்ந்தன.',
        ),
        UsageExample(
          context: 'Travel',
          english: 'A small boat appeared on the distant horizon.',
          tamil: 'தூரத்து அடிவானத்தில் ஒரு சிறிய படகு தோன்றியது.',
        ),
      ],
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
      level: VocabularyLevel.advanced,
      synonymsEn: <String>['Balance', 'Unity', 'Concord'],
      synonymsTa: <String>['ஒத்திசைவு', 'ஒற்றுமை', 'சமநிலை'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Workplace',
          english: 'The team worked together in harmony.',
          tamil: 'குழுவினர் இணக்கமாக இணைந்து பணியாற்றினர்.',
        ),
        UsageExample(
          context: 'Community',
          english: 'Neighbors lived in harmony throughout the year.',
          tamil: 'அண்டை வீட்டார் ஆண்டு முழுவதும் இணக்கமாக வாழ்ந்தனர்.',
        ),
      ],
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
      level: VocabularyLevel.advanced,
      synonymsEn: <String>['Interest', 'Wonder', 'Inquisitiveness'],
      synonymsTa: <String>['விருப்பம்', 'அறியாசை', 'ஆவல்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Learning',
          english: 'Curiosity makes vocabulary learning enjoyable.',
          tamil: 'ஆர்வம் சொற்களஞ்சியக் கற்றலை இனிதாக்குகிறது.',
        ),
        UsageExample(
          context: 'Childhood',
          english: 'The child listened to the story with curiosity.',
          tamil: 'குழந்தை மிகுந்த ஆர்வத்துடன் கதையைக் கேட்டது.',
        ),
      ],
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
      level: VocabularyLevel.advanced,
      synonymsEn: <String>['Compassion', 'Gentleness', 'Warmth'],
      synonymsTa: <String>['இரக்கம்', 'அன்பு', 'தயவு'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Everyday',
          english: 'Small acts of kindness brighten someone’s day.',
          tamil: 'சிறிய கருணைச் செயல்கள் ஒருவரின் நாளை ஒளிரச் செய்யும்.',
        ),
        UsageExample(
          context: 'Community',
          english: 'She welcomed the new student with kindness.',
          tamil: 'அவர் புதிய மாணவரை கருணையுடன் வரவேற்றார்.',
        ),
      ],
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
      level: VocabularyLevel.intermediate,
      synonymsEn: <String>['Voyage', 'Path', 'Expedition'],
      synonymsTa: <String>['பிரயாணம்', 'வழி', 'பயணவழி'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Learning',
          english: 'Every fluent speaker began a daily journey.',
          tamil: 'சரளமாகப் பேசும் ஒவ்வொருவரும் தினசரி பயணத்தையே தொடங்கினர்.',
        ),
        UsageExample(
          context: 'Travel',
          english: 'Our train journey to Madurai was comfortable.',
          tamil: 'மதுரைக்குச் சென்ற எங்கள் ரயில் பயணம் சுகமாக இருந்தது.',
        ),
      ],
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
      level: VocabularyLevel.advanced,
      synonymsEn: <String>['Strength', 'Grit', 'Perseverance'],
      synonymsTa: <String>['விடாமுயற்சி', 'தாங்குதிறன்', 'உறுதி'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Learning',
          english: 'Daily practice builds steady resilience.',
          tamil: 'தினசரிப் பயிற்சி நிலையான மனவுறுதியை வளர்க்கிறது.',
        ),
        UsageExample(
          context: 'Sports',
          english: 'The athlete showed great resilience after the injury.',
          tamil: 'காயத்திற்குப் பிறகும் விளையாட்டு வீரர் மிகுந்த மனவுறுதியைக் காட்டினார்.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'greeting',
      english: 'Hello',
      tamil: 'வணக்கம்',
      pronunciation: '/va-nak-kam/',
      pronunciationEn: '/hə-ˈloʊ/',
      partOfSpeech: 'interjection',
      partOfSpeechTa: 'வாழ்த்துச்சொல்',
      meaningEn: 'A polite expression used when meeting or addressing someone.',
      meaningTa: 'ஒருவரைச் சந்திக்கும்போது அல்லது பேசத் தொடங்கும்போது கூறும் மரியாதைச் சொல்.',
      exampleEn: 'Hello, how are you today?',
      exampleTa: 'வணக்கம், இன்று நீங்கள் எப்படி இருக்கிறீர்கள்?',
      category: 'Greetings',
      synonymsEn: <String>['Greeting', 'Welcome', 'Hi'],
      synonymsTa: <String>['நல்வரவு', 'முகமன்', 'வந்தனம்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Conversation',
          english: 'Hello, how are you today?',
          tamil: 'வணக்கம், இன்று நீங்கள் எப்படி இருக்கிறீர்கள்?',
          note: '“வணக்கம்” is respectful for all ages and times of day.',
        ),
        UsageExample(
          context: 'Workplace',
          english: 'He greeted every guest with a warm hello.',
          tamil: 'அவர் ஒவ்வொரு விருந்தினரையும் அன்பான வணக்கத்துடன் வரவேற்றார்.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'learn',
      english: 'Learn',
      tamil: 'கற்றுக்கொள்',
      pronunciation: '/kat-ruk-kol/',
      pronunciationEn: '/lɜːrn/',
      partOfSpeech: 'verb',
      partOfSpeechTa: 'வினைச்சொல்',
      meaningEn: 'To gain knowledge or skill by study, practice, or experience.',
      meaningTa: 'படிப்பு, பயிற்சி அல்லது அனுபவம் மூலம் அறிவையும் திறமையையும் பெறுதல்.',
      exampleEn: 'I learn five new Tamil words every morning.',
      exampleTa: 'நான் தினமும் காலையில் ஐந்து புதிய தமிழ்ச் சொற்களைக் கற்றுக்கொள்கிறேன்.',
      category: 'Learning',
      synonymsEn: <String>['Study', 'Master', 'Acquire'],
      synonymsTa: <String>['படி', 'அறிந்துகொள்', 'பயிலு'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Habit',
          english: 'I learn five new Tamil words every morning.',
          tamil: 'நான் தினமும் காலையில் ஐந்து புதிய தமிழ்ச் சொற்களைக் கற்றுக்கொள்கிறேன்.',
        ),
        UsageExample(
          context: 'School',
          english: 'Children learn quickly through songs and stories.',
          tamil: 'குழந்தைகள் பாடல்கள் மற்றும் கதைகள் மூலம் விரைவாகக் கற்றுக்கொள்கிறார்கள்.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'speak',
      english: 'Speak',
      tamil: 'பேசு',
      pronunciation: '/pay-su/',
      pronunciationEn: '/spiːk/',
      partOfSpeech: 'verb',
      partOfSpeechTa: 'வினைச்சொல்',
      meaningEn: 'To say words aloud in order to express thoughts or converse.',
      meaningTa: 'எண்ணங்களை வெளிப்படுத்த அல்லது உரையாட சொற்களைக் கூறுதல்.',
      exampleEn: 'Please speak slowly so I can understand.',
      exampleTa: 'நான் புரிந்துகொள்ளும்படி தயவுசெய்து மெதுவாகப் பேசுங்கள்.',
      category: 'Everyday',
      synonymsEn: <String>['Talk', 'Converse', 'Express'],
      synonymsTa: <String>['உரையாடு', 'கூறு', 'சொல்லு'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Conversation',
          english: 'Please speak slowly so I can understand.',
          tamil: 'நான் புரிந்துகொள்ளும்படி தயவுசெய்து மெதுவாகப் பேசுங்கள்.',
          note: 'Adding “-ங்கள்” makes the verb polite.',
        ),
        UsageExample(
          context: 'Language',
          english: 'She can speak both Tamil and English fluently.',
          tamil: 'அவர் தமிழ் மற்றும் ஆங்கிலம் இரண்டையும் சரளமாகப் பேசுவார்.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'listen',
      english: 'Listen',
      tamil: 'செவிமடு',
      pronunciation: '/se-vi-ma-du/',
      pronunciationEn: '/ˈlɪs-ən/',
      partOfSpeech: 'verb',
      partOfSpeechTa: 'வினைச்சொல்',
      meaningEn: 'To give careful attention to a sound or someone speaking.',
      meaningTa: 'ஒலியை அல்லது ஒருவர் பேசுவதைக் கவனத்துடன் கேட்டல்.',
      exampleEn: 'Listen carefully to the pronunciation example.',
      exampleTa: 'உச்சரிப்பு எடுத்துக்காட்டைக் கவனமாகச் செவிமடுங்கள்.',
      category: 'Learning',
      level: VocabularyLevel.intermediate,
      synonymsEn: <String>['Hear', 'Attend', 'Heed'],
      synonymsTa: <String>['கேள்', 'கவனி', 'உற்றுக்கேள்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Study',
          english: 'Listen carefully to the pronunciation example.',
          tamil: 'உச்சரிப்பு எடுத்துக்காட்டைக் கவனமாகச் செவிமடுங்கள்.',
          note: 'In casual speech, “கேள்” (hear/listen) is also widely used.',
        ),
        UsageExample(
          context: 'Conversation',
          english: 'Good friends listen without interrupting.',
          tamil: 'நல்ல நண்பர்கள் குறுக்கிடாமல் செவிமடுப்பார்கள்.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'help',
      english: 'Help',
      tamil: 'உதவு',
      pronunciation: '/u-tha-vu/',
      pronunciationEn: '/help/',
      partOfSpeech: 'verb',
      partOfSpeechTa: 'வினைச்சொல்',
      meaningEn: 'To assist someone or make a task easier for them.',
      meaningTa: 'ஒருவருக்குத் துணையாக இருத்தல் அல்லது பணியை எளிதாக்குதல்.',
      exampleEn: 'Can you help me translate this sentence?',
      exampleTa: 'இந்த வாக்கியத்தை மொழிபெயர்க்க எனக்கு உதவ முடியுமா?',
      category: 'Everyday',
      synonymsEn: <String>['Assist', 'Support', 'Aid'],
      synonymsTa: <String>['துணைசெய்', 'ஒத்தாசை செய்', 'ஆதரி'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Conversation',
          english: 'Can you help me translate this sentence?',
          tamil: 'இந்த வாக்கியத்தை மொழிபெயர்க்க எனக்கு உதவ முடியுமா?',
        ),
        UsageExample(
          context: 'Community',
          english: 'Volunteers help newcomers find their way.',
          tamil: 'தன்னார்வலர்கள் புதிதாக வருபவர்களுக்கு வழி காண உதவுகிறார்கள்.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'bright',
      english: 'Bright',
      tamil: 'பிரகாசமான',
      pronunciation: '/pi-ra-kaa-sa-maa-na/',
      pronunciationEn: '/braɪt/',
      partOfSpeech: 'adjective',
      partOfSpeechTa: 'பெயரடை',
      meaningEn: 'Shining with strong light, vivid color, or sharp intelligence.',
      meaningTa: 'நல்ல ஒளி கொண்ட, தெளிவான அல்லது கூர்மையான அறிவுள்ள.',
      exampleEn: 'Today is a bright and breezy morning.',
      exampleTa: 'இன்று பிரகாசமான மற்றும் தென்றல் வீசும் காலை.',
      category: 'Nature',
      level: VocabularyLevel.intermediate,
      synonymsEn: <String>['Radiant', 'Clear', 'Vivid'],
      synonymsTa: <String>['ஒளிமயமான', 'தெளிவான', 'சுடரான'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Weather',
          english: 'Today is a bright and breezy morning.',
          tamil: 'இன்று பிரகாசமான மற்றும் தென்றல் வீசும் காலை.',
        ),
        UsageExample(
          context: 'Education',
          english: 'She has a bright future ahead.',
          tamil: 'அவருக்குப் பிரகாசமான எதிர்காலம் உள்ளது.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'gentle',
      english: 'Gentle',
      tamil: 'மென்மையான',
      pronunciation: '/men-mai-yaa-na/',
      pronunciationEn: '/ˈdʒen-təl/',
      partOfSpeech: 'adjective',
      partOfSpeechTa: 'பெயரடை',
      meaningEn: 'Mild, soft, and considerate in touch, tone, or manner.',
      meaningTa: 'பேச்சு, நடத்தை அல்லது தொடுகையில் இதமான மற்றும் அமைதியான.',
      exampleEn: 'A gentle breeze cooled the evening courtyard.',
      exampleTa: 'மென்மையான தென்றல் மாலை முற்றத்தைக் குளிர்வித்தது.',
      category: 'Emotions',
      level: VocabularyLevel.intermediate,
      synonymsEn: <String>['Soft', 'Mild', 'Tender'],
      synonymsTa: <String>['இதமான', 'பண்பான', 'சாந்தமான'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Nature',
          english: 'A gentle breeze cooled the evening courtyard.',
          tamil: 'மென்மையான தென்றல் மாலை முற்றத்தைக் குளிர்வித்தது.',
        ),
        UsageExample(
          context: 'Conversation',
          english: 'He gave a gentle reminder before the meeting.',
          tamil: 'கூட்டத்திற்கு முன்பு அவர் மென்மையான நினைவூட்டலைத் தெரிவித்தார்.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'honest',
      english: 'Honest',
      tamil: 'நேர்மையான',
      pronunciation: '/nair-mai-yaa-na/',
      pronunciationEn: '/ˈɒn-ɪst/',
      partOfSpeech: 'adjective',
      partOfSpeechTa: 'பெயரடை',
      meaningEn: 'Truthful, fair, and sincere in speech and actions.',
      meaningTa: 'பேச்சிலும் செயலிலும் உண்மையும் நியாயமும் உடைய.',
      exampleEn: 'An honest answer builds lasting trust.',
      exampleTa: 'நேர்மையான பதில் நீடித்த நம்பிக்கையை உருவாக்கும்.',
      category: 'Character',
      level: VocabularyLevel.intermediate,
      synonymsEn: <String>['Truthful', 'Sincere', 'Fair'],
      synonymsTa: <String>['உண்மையான', 'நியாயமான', 'நாணயமான'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Values',
          english: 'An honest answer builds lasting trust.',
          tamil: 'நேர்மையான பதில் நீடித்த நம்பிக்கையை உருவாக்கும்.',
        ),
        UsageExample(
          context: 'Workplace',
          english: 'We appreciate your honest feedback on the design.',
          tamil: 'வடிவமைப்பு குறித்த உங்கள் நேர்மையான கருத்தைப் பாராட்டுகிறோம்.',
        ),
      ],
    ),
    // Daily Life
    DictionaryEntry(
      id: 'morning',
      english: 'Morning',
      tamil: 'காலை',
      pronunciation: '/kaa-lai/',
      pronunciationEn: '/ˈmɔːr-nɪŋ/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'The early part of the day from sunrise until noon.',
      meaningTa: 'சூரிய உதயம் முதல் நண்பகல் வரையிலான நாளின் தொடக்கப் பகுதி.',
      exampleEn: 'I walk in the park every morning.',
      exampleTa: 'நான் தினமும் காலையில் பூங்காவில் நடக்கிறேன்.',
      category: 'Daily Life',
      synonymsEn: <String>['Dawn', 'Daybreak', 'Forenoon'],
      synonymsTa: <String>['விடியல்', 'புலரி', 'உதயம்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Routine',
          english: 'I walk in the park every morning.',
          tamil: 'நான் தினமும் காலையில் பூங்காவில் நடக்கிறேன்.',
        ),
        UsageExample(
          context: 'Greeting',
          english: 'Good morning, did you sleep well?',
          tamil: 'காலை வணக்கம், நீங்கள் நன்றாகத் தூங்கினீர்களா?',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'home',
      english: 'Home',
      tamil: 'வீடு',
      pronunciation: '/vee-du/',
      pronunciationEn: '/hoʊm/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'The place where one lives with family and feels comfortable.',
      meaningTa: 'ஒருவர் குடும்பத்துடன் வசிக்கும் மற்றும் நிம்மதி உணரும் இடம்.',
      exampleEn: 'We reached home before dinner.',
      exampleTa: 'இரவு உணவுக்கு முன்பே நாங்கள் வீட்டை அடைந்தோம்.',
      category: 'Daily Life',
      synonymsEn: <String>['House', 'Residence', 'Dwelling'],
      synonymsTa: <String>['இல்லம்', 'மனை', 'வசிப்பிடம்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Daily Life',
          english: 'We reached home before dinner.',
          tamil: 'இரவு உணவுக்கு முன்பே நாங்கள் வீட்டை அடைந்தோம்.',
        ),
        UsageExample(
          context: 'Family',
          english: 'Our home is always open to friends.',
          tamil: 'எங்கள் வீடு நண்பர்களுக்காக எப்போதும் திறந்திருக்கும்.',
        ),
      ],
    ),
    // Education
    DictionaryEntry(
      id: 'teacher',
      english: 'Teacher',
      tamil: 'ஆசிரியர்',
      pronunciation: '/aa-si-ri-yar/',
      pronunciationEn: '/ˈtiː-tʃər/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'A person who educates and guides students in a school or class.',
      meaningTa: 'பள்ளியில் அல்லது வகுப்பில் மாணவர்களுக்குக் கற்பித்து வழிகாட்டுபவர்.',
      exampleEn: 'Our teacher explained the grammar clearly.',
      exampleTa: 'எங்கள் ஆசிரியர் இலக்கணத்தைத் தெளிவாக விளக்கினார்.',
      category: 'Education',
      synonymsEn: <String>['Educator', 'Instructor', 'Mentor'],
      synonymsTa: <String>['குரு', 'பயிற்றுநர்', 'வழிகாட்டி'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Classroom',
          english: 'Our teacher explained the grammar clearly.',
          tamil: 'எங்கள் ஆசிரியர் இலக்கணத்தைத் தெளிவாக விளக்கினார்.',
        ),
        UsageExample(
          context: 'Respect',
          english: 'Students greet their teacher politely.',
          tamil: 'மாணவர்கள் தங்கள் ஆசிரியரை மரியாதையுடன் வரவேற்கிறார்கள்.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'book',
      english: 'Book',
      tamil: 'புத்தகம்',
      pronunciation: '/puth-tha-gam/',
      pronunciationEn: '/bʊk/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'A written or printed work bound together for reading and study.',
      meaningTa: 'வாசிப்பு மற்றும் படிப்பிற்காக எழுதப்பட்ட அல்லது அச்சிடப்பட்ட தொகுப்பு.',
      exampleEn: 'This book introduces basic Tamil phrases.',
      exampleTa: 'இந்தப் புத்தகம் அடிப்படைத் தமிழ்ச் சொற்றொடர்களை அறிமுகப்படுத்துகிறது.',
      category: 'Education',
      synonymsEn: <String>['Volume', 'Textbook', 'Edition'],
      synonymsTa: <String>['நூல்', 'ஏடு', 'கிரந்தம்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Study',
          english: 'This book introduces basic Tamil phrases.',
          tamil: 'இந்தப் புத்தகம் அடிப்படைத் தமிழ்ச் சொற்றொடர்களை அறிமுகப்படுத்துகிறது.',
        ),
        UsageExample(
          context: 'Library',
          english: 'Please return the library book on Friday.',
          tamil: 'நூலகப் புத்தகத்தை வெள்ளிக்கிழமை திருப்பிக் கொடுக்கவும்.',
        ),
      ],
    ),
    // Travel
    DictionaryEntry(
      id: 'ticket',
      english: 'Ticket',
      tamil: 'பயணச்சீட்டு',
      pronunciation: '/pa-ya-nach-cheet-tu/',
      pronunciationEn: '/ˈtɪk-ɪt/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'A pass or receipt entitling the holder to travel or enter.',
      meaningTa: 'பயணம் செய்ய அல்லது உள்ளே நுழைய அனுமதிக்கும் சீட்டு.',
      exampleEn: 'Please show your train ticket to the conductor.',
      exampleTa: 'உங்கள் ரயில் பயணச்சீட்டை நடத்துநரிடம் காட்டவும்.',
      category: 'Travel',
      level: VocabularyLevel.intermediate,
      synonymsEn: <String>['Pass', 'Fare', 'Voucher'],
      synonymsTa: <String>['சீட்டு', 'அனுமதிச்சீட்டு', 'கட்டணச்சீட்டு'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Transit',
          english: 'Please show your train ticket to the conductor.',
          tamil: 'உங்கள் ரயில் பயணச்சீட்டை நடத்துநரிடம் காட்டவும்.',
        ),
        UsageExample(
          context: 'Booking',
          english: 'We booked the bus ticket online.',
          tamil: 'நாங்கள் பேருந்து பயணச்சீட்டை இணையத்தில் முன்பதிவு செய்தோம்.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'station',
      english: 'Station',
      tamil: 'நிலையம்',
      pronunciation: '/ni-lai-yam/',
      pronunciationEn: '/ˈsteɪ-ʃən/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'A regular stopping place for trains, buses, or public transit.',
      meaningTa: 'ரயில்கள் அல்லது பேருந்துகள் வந்து நின்று செல்லும் இடம்.',
      exampleEn: 'The bus station is five minutes away.',
      exampleTa: 'பேருந்து நிலையம் ஐந்து நிமிட தூரத்தில் உள்ளது.',
      category: 'Travel',
      level: VocabularyLevel.intermediate,
      synonymsEn: <String>['Terminal', 'Stop', 'Depot'],
      synonymsTa: <String>['நிறுத்தம்', 'தளம்', 'முனையம்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Directions',
          english: 'The bus station is five minutes away.',
          tamil: 'பேருந்து நிலையம் ஐந்து நிமிட தூரத்தில் உள்ளது.',
        ),
        UsageExample(
          context: 'Arrival',
          english: 'Meet me near the main railway station gate.',
          tamil: 'பிரதான ரயில் நிலைய வாயிலின் அருகே என்னைச் சந்தியுங்கள்.',
        ),
      ],
    ),
    // Business
    DictionaryEntry(
      id: 'meeting',
      english: 'Meeting',
      tamil: 'கூட்டம்',
      pronunciation: '/koot-tam/',
      pronunciationEn: '/ˈmiː-tɪŋ/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'A scheduled gathering of people to discuss plans or work.',
      meaningTa: 'திட்டங்கள் அல்லது பணிகள் குறித்து விவாதிக்கக் கூடும் நிகழ்வு.',
      exampleEn: 'The team meeting starts at ten o’clock.',
      exampleTa: 'குழுவின் கூட்டம் பத்து மணிக்குத் தொடங்குகிறது.',
      category: 'Business',
      level: VocabularyLevel.intermediate,
      synonymsEn: <String>['Discussion', 'Conference', 'Session'],
      synonymsTa: <String>['ஆலோசனை', 'மாநாடு', 'சந்திப்பு'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Office',
          english: 'The team meeting starts at ten o’clock.',
          tamil: 'குழுவின் கூட்டம் பத்து மணிக்குத் தொடங்குகிறது.',
        ),
        UsageExample(
          context: 'Planning',
          english: 'We shared the notes after the meeting.',
          tamil: 'கூட்டத்திற்குப் பிறகு குறிப்புகளைப் பகிர்ந்தோம்.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'profit',
      english: 'Profit',
      tamil: 'இலாபம்',
      pronunciation: '/i-laa-bam/',
      pronunciationEn: '/ˈprɒf-ɪt/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'The financial gain earned after subtracting business costs.',
      meaningTa: 'செலவுகளைக் கழித்த பிறகு வணிகத்தில் கிடைக்கும் நிகர வருமானம்.',
      exampleEn: 'The small shop earned a steady profit this year.',
      exampleTa: 'இந்த ஆண்டு அந்தச் சிறிய கடை நிலையான இலாபம் ஈட்டியது.',
      category: 'Business',
      level: VocabularyLevel.advanced,
      synonymsEn: <String>['Gain', 'Return', 'Earnings'],
      synonymsTa: <String>['ஆதாயம்', 'வருவாய்', 'பயன்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Commerce',
          english: 'The small shop earned a steady profit this year.',
          tamil: 'இந்த ஆண்டு அந்தச் சிறிய கடை நிலையான இலாபம் ஈட்டியது.',
        ),
        UsageExample(
          context: 'Growth',
          english: 'They reinvested the profit into new tools.',
          tamil: 'கிடைத்த இலாபத்தைப் புதிய கருவிகளில் முதலீடு செய்தனர்.',
        ),
      ],
    ),
    // Food
    DictionaryEntry(
      id: 'meal',
      english: 'Meal',
      tamil: 'உணவு',
      pronunciation: '/u-na-vu/',
      pronunciationEn: '/miːl/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'Food prepared and eaten at a regular time of the day.',
      meaningTa: 'நாளின் குறிப்பிட்ட வேளையில் உண்ணத் தயாரிக்கப்படும் சாப்பாடு.',
      exampleEn: 'Breakfast is an important meal of the day.',
      exampleTa: 'காலை உணவு நாளின் முக்கியமான உணவாகும்.',
      category: 'Food',
      synonymsEn: <String>['Dish', 'Feast', 'Repast'],
      synonymsTa: <String>['சாப்பாடு', 'உண்டி', 'பதார்த்தம்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Health',
          english: 'Breakfast is an important meal of the day.',
          tamil: 'காலை உணவு நாளின் முக்கியமான உணவாகும்.',
        ),
        UsageExample(
          context: 'Hospitality',
          english: 'Thank you for the warm homemade meal.',
          tamil: 'வீட்டில் சமைத்த சுவையான உணவிற்கு மிக்க நன்றி.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'water',
      english: 'Water',
      tamil: 'தண்ணீர்',
      pronunciation: '/than-neer/',
      pronunciationEn: '/ˈwɔː-tər/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'A clear, essential liquid for drinking, cooking, and life.',
      meaningTa: 'குடிக்கவும் சமைக்கவும் உயிர்வாழவும் அவசியமான தெளிவான திரவம்.',
      exampleEn: 'Please drink plenty of clean water every day.',
      exampleTa: 'தினமும் போதுமான சுத்தமான தண்ணீர் குடிக்கவும்.',
      category: 'Food',
      synonymsEn: <String>['Liquid', 'Aqua', 'Spring'],
      synonymsTa: <String>['நீர்', 'புனல்', 'ஜலம்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Daily Health',
          english: 'Please drink plenty of clean water every day.',
          tamil: 'தினமும் போதுமான சுத்தமான தண்ணீர் குடிக்கவும்.',
        ),
        UsageExample(
          context: 'Dining',
          english: 'Could I have a glass of warm water?',
          tamil: 'ஒரு குவளை வெதுவெதுப்பான தண்ணீர் கிடைக்குமா?',
        ),
      ],
    ),
    // Technology
    DictionaryEntry(
      id: 'computer',
      english: 'Computer',
      tamil: 'கணினி',
      pronunciation: '/ka-ni-ni/',
      pronunciationEn: '/kəm-ˈpjuː-tər/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'An electronic machine used to store, process, and display data.',
      meaningTa: 'தகவல்களைச் சேமிக்கவும் செயலாக்கவும் பயன்படுத்தும் மின்னணு இயந்திரம்.',
      exampleEn: 'She writes software on her computer.',
      exampleTa: 'அவர் தனது கணினியில் மென்பொருள் எழுதுகிறார்.',
      category: 'Technology',
      level: VocabularyLevel.intermediate,
      synonymsEn: <String>['Device', 'System', 'Workstation'],
      synonymsTa: <String>['கணிப்பொறி', 'மடிக்கணினி', 'சாதனம்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Work',
          english: 'She writes software on her computer.',
          tamil: 'அவர் தனது கணினியில் மென்பொருள் எழுதுகிறார்.',
        ),
        UsageExample(
          context: 'Learning',
          english: 'Every student has access to a computer lab.',
          tamil: 'ஒவ்வொரு மாணவருக்கும் கணினி ஆய்வக வசதி உள்ளது.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'internet',
      english: 'Internet',
      tamil: 'இணையம்',
      pronunciation: '/i-nai-yam/',
      pronunciationEn: '/ˈɪn-tər-net/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'The global network connecting computers and mobile devices.',
      meaningTa: 'உலகம் முழுவதும் உள்ள கணினிகளையும் சாதனங்களையும் இணைக்கும் வலைப்பின்னல்.',
      exampleEn: 'The internet helps people learn new languages.',
      exampleTa: 'புதிய மொழிகளைக் கற்க இணையம் மக்களுக்கு உதவுகிறது.',
      category: 'Technology',
      level: VocabularyLevel.intermediate,
      synonymsEn: <String>['Web', 'Network', 'Online'],
      synonymsTa: <String>['வலைத்தளம்', 'வலைப்பின்னல்', 'இணையதளம்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Education',
          english: 'The internet helps people learn new languages.',
          tamil: 'புதிய மொழிகளைக் கற்க இணையம் மக்களுக்கு உதவுகிறது.',
        ),
        UsageExample(
          context: 'Daily Use',
          english: 'Check the internet connection before joining the call.',
          tamil: 'அழைப்பில் சேரும் முன் இணைய இணைப்பைச் சரிபார்க்கவும்.',
        ),
      ],
    ),
    // Communication
    DictionaryEntry(
      id: 'message',
      english: 'Message',
      tamil: 'செய்தி',
      pronunciation: '/sey-dhi/',
      pronunciationEn: '/ˈmes-ɪdʒ/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'Information sent or spoken from one person to another.',
      meaningTa: 'ஒருவரிடமிருந்து மற்றொருவருக்கு அனுப்பப்படும் அல்லது கூறப்படும் தகவல்.',
      exampleEn: 'I received your message this afternoon.',
      exampleTa: 'இன்று மதியம் உங்கள் செய்தியைப் பெற்றேன்.',
      category: 'Communication',
      level: VocabularyLevel.intermediate,
      synonymsEn: <String>['Note', 'Notice', 'Text'],
      synonymsTa: <String>['தகவல்', 'அறிவிப்பு', 'குறுஞ்செய்தி'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Chat',
          english: 'I received your message this afternoon.',
          tamil: 'இன்று மதியம் உங்கள் செய்தியைப் பெற்றேன்.',
        ),
        UsageExample(
          context: 'Work',
          english: 'Please leave a short message if I am busy.',
          tamil: 'நான் பணியில் இருந்தால் ஒரு சிறிய செய்தியை விட்டுச்செல்லவும்.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'question',
      english: 'Question',
      tamil: 'கேள்வி',
      pronunciation: '/kayl-vi/',
      pronunciationEn: '/ˈkwes-tʃən/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'A sentence asked to seek information or clarification.',
      meaningTa: 'தகவல் அல்லது தெளிவு பெறுவதற்காகக் கேட்கப்படும் வினா.',
      exampleEn: 'Feel free to ask any question in class.',
      exampleTa: 'வகுப்பில் எந்தக் கேள்வியையும் தயங்காமல் கேளுங்கள்.',
      category: 'Communication',
      level: VocabularyLevel.intermediate,
      synonymsEn: <String>['Inquiry', 'Query', 'Doubt'],
      synonymsTa: <String>['வினா', 'சந்தேகம்', 'விசாரணை'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Study',
          english: 'Feel free to ask any question in class.',
          tamil: 'வகுப்பில் எந்தக் கேள்வியையும் தயங்காமல் கேளுங்கள்.',
        ),
        UsageExample(
          context: 'Conversation',
          english: 'That is a thoughtful question about Tamil grammar.',
          tamil: 'தமிழ் இலக்கணம் பற்றிய சிந்திக்கத் தூண்டும் கேள்வி அது.',
        ),
      ],
    ),
    // Additional Advanced vocabulary
    DictionaryEntry(
      id: 'eloquence',
      english: 'Eloquence',
      tamil: 'சொல்லாட்சி',
      pronunciation: '/sol-laat-chi/',
      pronunciationEn: '/ˈel-ə-kwəns/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'Fluent, graceful, and persuasive speaking or writing.',
      meaningTa: 'தெளிவாகவும் அழகாகவும் ஈர்க்கும் விதமாகவும் பேசும் அல்லது எழுதும் திறன்.',
      exampleEn: 'Her eloquence inspired everyone in the hall.',
      exampleTa: 'அவரது சொல்லாட்சி அரங்கில் இருந்த அனைவரையும் ஊக்கப்படுத்தியது.',
      category: 'Communication',
      level: VocabularyLevel.advanced,
      synonymsEn: <String>['Articulateness', 'Fluency', 'Expression'],
      synonymsTa: <String>['நாவன்மை', 'பேச்சாற்றல்', 'எழுத்தாற்றல்'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Public Speaking',
          english: 'Her eloquence inspired everyone in the hall.',
          tamil: 'அவரது சொல்லாட்சி அரங்கில் இருந்த அனைவரையும் ஊக்கப்படுத்தியது.',
        ),
        UsageExample(
          context: 'Literature',
          english: 'Classical Tamil poetry is praised for its eloquence.',
          tamil: 'சங்கத் தமிழ் இலக்கியம் அதன் சொல்லாட்சிக்காகப் போற்றப்படுகிறது.',
        ),
      ],
    ),
    DictionaryEntry(
      id: 'perseverance',
      english: 'Perseverance',
      tamil: 'விடாமுயற்சி',
      pronunciation: '/vi-daa-mu-yar-chi/',
      pronunciationEn: '/ˌpɜːr-sə-ˈvɪər-əns/',
      partOfSpeech: 'noun',
      partOfSpeechTa: 'பெயர்ச்சொல்',
      meaningEn: 'Steady effort toward a goal despite difficulty or delay.',
      meaningTa: 'தடைகள் அல்லது தாமதங்கள் இருந்தாலும் இலக்கை நோக்கித் தொடர்ந்து முயற்சித்தல்.',
      exampleEn: 'Perseverance helps learners master Tamil script.',
      exampleTa: 'விடாமுயற்சி தமிழ் எழுத்துகளைச் சிறப்பாகக் கற்க உதவுகிறது.',
      category: 'Education',
      level: VocabularyLevel.advanced,
      synonymsEn: <String>['Persistence', 'Dedication', 'Resolve'],
      synonymsTa: <String>['தொடர்முயற்சி', 'உறுதிப்பாடு', 'முயற்சி'],
      examples: <UsageExample>[
        UsageExample(
          context: 'Learning',
          english: 'Perseverance helps learners master Tamil script.',
          tamil: 'விடாமுயற்சி தமிழ் எழுத்துகளைச் சிறப்பாகக் கற்க உதவுகிறது.',
        ),
        UsageExample(
          context: 'Career',
          english: 'His quiet perseverance led to a strong business.',
          tamil: 'அவரது அமைதியான விடாமுயற்சி வலுவான வணிகத்திற்கு வழிவகுத்தது.',
        ),
      ],
    ),
  ];
}
