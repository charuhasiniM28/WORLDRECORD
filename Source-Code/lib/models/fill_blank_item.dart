/// A bilingual fill-in-the-blank sentence challenge designed to sharpen both
/// English → Tamil and Tamil → English translation skills.
class FillBlankItem {
  const FillBlankItem({
    required this.id,
    required this.context,
    required this.englishSentence,
    required this.englishBlank,
    required this.englishAnswer,
    required this.englishOptions,
    required this.englishPronunciation,
    required this.tamilSentence,
    required this.tamilBlank,
    required this.tamilAnswer,
    required this.tamilOptions,
    required this.tamilPronunciation,
    required this.hint,
  });

  final String id;
  final String context;

  /// Complete English sentence shown as translation clue or post-answer review.
  final String englishSentence;

  /// English sentence containing `_____` where [englishAnswer] belongs.
  final String englishBlank;
  final String englishAnswer;
  final List<String> englishOptions;
  final String englishPronunciation;

  /// Complete Tamil sentence shown as translation clue or post-answer review.
  final String tamilSentence;

  /// Tamil sentence containing `_____` where [tamilAnswer] belongs.
  final String tamilBlank;
  final String tamilAnswer;
  final List<String> tamilOptions;
  final String tamilPronunciation;

  final String hint;

  /// Curated bilingual fill-in-the-blank sentence challenges.
  static const List<FillBlankItem> samples = <FillBlankItem>[
    FillBlankItem(
      id: 'fb_morning_walk',
      context: 'Daily Life',
      englishSentence: 'I walk in the park every morning.',
      englishBlank: 'I walk in the park every _____.',
      englishAnswer: 'morning',
      englishOptions: <String>['morning', 'station', 'ticket', 'message'],
      englishPronunciation: '/ˈmɔːr-nɪŋ/',
      tamilSentence: 'நான் தினமும் காலை பூங்காவில் நடக்கிறேன்.',
      tamilBlank: 'நான் தினமும் _____ பூங்காவில் நடக்கிறேன்.',
      tamilAnswer: 'காலை',
      tamilOptions: <String>['காலை', 'நிலையம்', 'செய்தி', 'கணினி'],
      tamilPronunciation: '/kaa-lai/',
      hint: 'Early part of the day after sunrise.',
    ),
    FillBlankItem(
      id: 'fb_hello_greeting',
      context: 'Greetings',
      englishSentence: 'Hello, how are you today?',
      englishBlank: '_____, how are you today?',
      englishAnswer: 'Hello',
      englishOptions: <String>['Hello', 'Profit', 'Book', 'Water'],
      englishPronunciation: '/hə-ˈloʊ/',
      tamilSentence: 'வணக்கம், இன்று நீங்கள் எப்படி இருக்கிறீர்கள்?',
      tamilBlank: '_____, இன்று நீங்கள் எப்படி இருக்கிறீர்கள்?',
      tamilAnswer: 'வணக்கம்',
      tamilOptions: <String>['வணக்கம்', 'நன்றி', 'அமைதி', 'பயணம்'],
      tamilPronunciation: '/va-nak-kam/',
      hint: 'Respectful greeting used when meeting someone.',
    ),
    FillBlankItem(
      id: 'fb_water_health',
      context: 'Food',
      englishSentence: 'Please drink clean water every day.',
      englishBlank: 'Please drink clean _____ every day.',
      englishAnswer: 'water',
      englishOptions: <String>['water', 'book', 'question', 'bridge'],
      englishPronunciation: '/ˈwɔː-tər/',
      tamilSentence: 'தினமும் சுத்தமான தண்ணீர் குடிக்கவும்.',
      tamilBlank: 'தினமும் சுத்தமான _____ குடிக்கவும்.',
      tamilAnswer: 'தண்ணீர்',
      tamilOptions: <String>['தண்ணீர்', 'புத்தகம்', 'கூட்டம்', 'கேள்வி'],
      tamilPronunciation: '/than-neer/',
      hint: 'Clear liquid essential for drinking and life.',
    ),
    FillBlankItem(
      id: 'fb_teacher_grammar',
      context: 'Education',
      englishSentence: 'Our teacher explained the lesson clearly.',
      englishBlank: 'Our _____ explained the lesson clearly.',
      englishAnswer: 'teacher',
      englishOptions: <String>['teacher', 'ticket', 'horizon', 'meal'],
      englishPronunciation: '/ˈtiː-tʃər/',
      tamilSentence: 'எங்கள் ஆசிரியர் பாடத்தைத் தெளிவாக விளக்கினார்.',
      tamilBlank: 'எங்கள் _____ பாடத்தைத் தெளிவாக விளக்கினார்.',
      tamilAnswer: 'ஆசிரியர்',
      tamilOptions: <String>['ஆசிரியர்', 'வீடு', 'இணையம்', 'ஒளி'],
      tamilPronunciation: '/aa-si-ri-yar/',
      hint: 'A person who educates students in school.',
    ),
    FillBlankItem(
      id: 'fb_bus_station',
      context: 'Travel',
      englishSentence: 'The bus station is five minutes away.',
      englishBlank: 'The bus _____ is five minutes away.',
      englishAnswer: 'station',
      englishOptions: <String>['station', 'wisdom', 'meal', 'internet'],
      englishPronunciation: '/ˈsteɪ-ʃən/',
      tamilSentence: 'பேருந்து நிலையம் ஐந்து நிமிட தூரத்தில் உள்ளது.',
      tamilBlank: 'பேருந்து _____ ஐந்து நிமிட தூரத்தில் உள்ளது.',
      tamilAnswer: 'நிலையம்',
      tamilOptions: <String>['நிலையம்', 'கருணை', 'அறிவு', 'துணிவு'],
      tamilPronunciation: '/ni-lai-yam/',
      hint: 'A regular stopping place for buses or trains.',
    ),
    FillBlankItem(
      id: 'fb_team_meeting',
      context: 'Business',
      englishSentence: 'The team meeting starts at ten.',
      englishBlank: 'The team _____ starts at ten.',
      englishAnswer: 'meeting',
      englishOptions: <String>['meeting', 'light', 'water', 'serenity'],
      englishPronunciation: '/ˈmiː-tɪŋ/',
      tamilSentence: 'குழுவின் கூட்டம் பத்து மணிக்குத் தொடங்குகிறது.',
      tamilBlank: 'குழுவின் _____ பத்து மணிக்குத் தொடங்குகிறது.',
      tamilAnswer: 'கூட்டம்',
      tamilOptions: <String>['கூட்டம்', 'பாலம்', 'உணவு', 'அடிவானம்'],
      tamilPronunciation: '/koot-tam/',
      hint: 'A scheduled gathering to discuss work.',
    ),
    FillBlankItem(
      id: 'fb_internet_learn',
      context: 'Technology',
      englishSentence: 'The internet helps people learn new languages.',
      englishBlank: 'The _____ helps people learn new languages.',
      englishAnswer: 'internet',
      englishOptions: <String>['internet', 'courage', 'home', 'ticket'],
      englishPronunciation: '/ˈɪn-tər-net/',
      tamilSentence: 'புதிய மொழிகளைக் கற்க இணையம் உதவுகிறது.',
      tamilBlank: 'புதிய மொழிகளைக் கற்க _____ உதவுகிறது.',
      tamilAnswer: 'இணையம்',
      tamilOptions: <String>['இணையம்', 'சாந்தம்', 'பயணச்சீட்டு', 'ஆர்வம்'],
      tamilPronunciation: '/i-nai-yam/',
      hint: 'Global network connecting computers worldwide.',
    ),
    FillBlankItem(
      id: 'fb_ask_question',
      context: 'Communication',
      englishSentence: 'Feel free to ask any question in class.',
      englishBlank: 'Feel free to ask any _____ in class.',
      englishAnswer: 'question',
      englishOptions: <String>['question', 'profit', 'bridge', 'morning'],
      englishPronunciation: '/ˈkwes-tʃən/',
      tamilSentence: 'வகுப்பில் எந்தக் கேள்வி வேண்டுமானாலும் கேளுங்கள்.',
      tamilBlank: 'வகுப்பில் எந்தக் _____ வேண்டுமானாலும் கேளுங்கள்.',
      tamilAnswer: 'கேள்வி',
      tamilOptions: <String>['கேள்வி', 'இலாபம்', 'உணவு', 'துணிவு'],
      tamilPronunciation: '/kayl-vi/',
      hint: 'A sentence asked to seek information.',
    ),
    FillBlankItem(
      id: 'fb_courage_speak',
      context: 'Character',
      englishSentence: 'Speaking a new language takes courage.',
      englishBlank: 'Speaking a new language takes _____.',
      englishAnswer: 'courage',
      englishOptions: <String>['courage', 'station', 'book', 'computer'],
      englishPronunciation: '/ˈkɜːr-ɪdʒ/',
      tamilSentence: 'புதிய மொழியைப் பேச துணிவு தேவை.',
      tamilBlank: 'புதிய மொழியைப் பேச _____ தேவை.',
      tamilAnswer: 'துணிவு',
      tamilOptions: <String>['துணிவு', 'கணினி', 'வீடு', 'செய்தி'],
      tamilPronunciation: '/thu-ni-vu/',
      hint: 'Strength of mind to face challenges.',
    ),
    FillBlankItem(
      id: 'fb_bridge_cultures',
      context: 'Everyday',
      englishSentence: 'Language acts as a bridge between cultures.',
      englishBlank: 'Language acts as a _____ between cultures.',
      englishAnswer: 'bridge',
      englishOptions: <String>['bridge', 'meal', 'question', 'morning'],
      englishPronunciation: '/brɪdʒ/',
      tamilSentence: 'மொழி கலாச்சாரங்களுக்கு இடையே பாலம் போலச் செயல்படுகிறது.',
      tamilBlank: 'மொழி கலாச்சாரங்களுக்கு இடையே _____ போலச் செயல்படுகிறது.',
      tamilAnswer: 'பாலம்',
      tamilOptions: <String>['பாலம்', 'உணவு', 'ஆசிரியர்', 'இணையம்'],
      tamilPronunciation: '/paa-lam/',
      hint: 'A link connecting two sides.',
    ),
  ];
}
