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
  ];
}
