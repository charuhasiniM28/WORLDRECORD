/// Grading tier produced when evaluating a learner's English translation of
/// a Tamil sentence.
enum TranslationGrade {
  exact,
  close,
  needsWork,
}

/// Structured evaluation feedback comparing a learner's input against the
/// reference translation and essential keywords.
class TranslationFeedback {
  const TranslationFeedback({
    required this.grade,
    required this.matchRatio,
    required this.matchedKeywords,
    required this.missingKeywords,
  });

  final TranslationGrade grade;
  final double matchRatio;
  final List<String> matchedKeywords;
  final List<String> missingKeywords;

  bool get isExact => grade == TranslationGrade.exact;
  bool get isClose => grade == TranslationGrade.close;
}

/// A simple Tamil sentence paired with accepted English translations, core
/// keywords for constructive feedback, a quick word bank, and a grammar note.
class SentenceTranslationItem {
  const SentenceTranslationItem({
    required this.id,
    required this.context,
    required this.tamil,
    required this.pronunciation,
    required this.referenceEnglish,
    required this.acceptedAnswers,
    required this.keywords,
    required this.wordBank,
    required this.grammarNote,
  });

  final String id;
  final String context;
  final String tamil;
  final String pronunciation;
  final String referenceEnglish;
  final List<String> acceptedAnswers;
  final List<String> keywords;
  final List<String> wordBank;
  final String grammarNote;

  /// Normalizes text for fair grading (case-, punctuation-, and extra-space
  /// insensitive).
  static String normalize(String text) {
    return text
        .toLowerCase()
        .replaceAll(RegExp(r"[^\w\s]"), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Evaluates [userInput] against [referenceEnglish], [acceptedAnswers], and
  /// core [keywords], returning actionable bilingual-friendly feedback.
  TranslationFeedback evaluate(String userInput) {
    final normalizedInput = normalize(userInput);
    final accepted = <String>{
      normalize(referenceEnglish),
      ...acceptedAnswers.map(normalize),
    };

    if (accepted.contains(normalizedInput)) {
      return TranslationFeedback(
        grade: TranslationGrade.exact,
        matchRatio: 1.0,
        matchedKeywords: List<String>.from(keywords),
        missingKeywords: const <String>[],
      );
    }

    final inputTokens = normalizedInput
        .split(' ')
        .where((token) => token.isNotEmpty)
        .toSet();
    final matched = <String>[];
    final missing = <String>[];
    for (final keyword in keywords) {
      final normKeyword = normalize(keyword);
      if (inputTokens.contains(normKeyword) ||
          normalizedInput.contains(normKeyword)) {
        matched.add(keyword);
      } else {
        missing.add(keyword);
      }
    }

    final ratio = keywords.isEmpty ? 0.0 : matched.length / keywords.length;
    final grade = ratio >= 0.6
        ? TranslationGrade.close
        : TranslationGrade.needsWork;

    return TranslationFeedback(
      grade: grade,
      matchRatio: ratio,
      matchedKeywords: matched,
      missingKeywords: missing,
    );
  }

  /// 10 simple everyday Tamil sentences for beginner–intermediate translation
  /// practice.
  static const List<SentenceTranslationItem> samples =
      <SentenceTranslationItem>[
    SentenceTranslationItem(
      id: 'st_good_morning',
      context: 'Greetings',
      tamil: 'காலை வணக்கம், நீங்கள் எப்படி இருக்கிறீர்கள்?',
      pronunciation: 'Kaalai vanakkam, neengal eppadi irukkireergal?',
      referenceEnglish: 'Good morning, how are you?',
      acceptedAnswers: <String>[
        'Good morning how are you doing',
        'Hello good morning how are you',
      ],
      keywords: <String>['good', 'morning', 'how', 'are', 'you'],
      wordBank: <String>['Good', 'morning,', 'how', 'are', 'you?'],
      grammarNote:
          '“நீங்கள்” is the respectful “you”, and “எப்படி” means “how”.',
    ),
    SentenceTranslationItem(
      id: 'st_drink_water',
      context: 'Food',
      tamil: 'நான் தினமும் தண்ணீர் குடிக்கிறேன்.',
      pronunciation: 'Naan dhinamum thanneer kudikkiren.',
      referenceEnglish: 'I drink water every day.',
      acceptedAnswers: <String>[
        'I drink water daily',
        'Everyday I drink water',
      ],
      keywords: <String>['I', 'drink', 'water'],
      wordBank: <String>['I', 'drink', 'water', 'every', 'day.'],
      grammarNote:
          'Tamil uses Subject–Object–Verb order: “I (நான்) daily (தினமும்) water (தண்ணீர்) drink (குடிக்கிறேன்)”.',
    ),
    SentenceTranslationItem(
      id: 'st_read_book',
      context: 'Education',
      tamil: 'நான் ஒரு புத்தகம் படிக்கிறேன்.',
      pronunciation: 'Naan oru puththagam padikkiren.',
      referenceEnglish: 'I am reading a book.',
      acceptedAnswers: <String>[
        'I read a book',
      ],
      keywords: <String>['I', 'book'],
      wordBank: <String>['I', 'am', 'reading', 'a', 'book.'],
      grammarNote:
          'The present ending “-கிறேன்” signals an ongoing action by “I” (“நான்”).',
    ),
    SentenceTranslationItem(
      id: 'st_bus_station',
      context: 'Travel',
      tamil: 'பேருந்து நிலையம் எங்கே இருக்கிறது?',
      pronunciation: 'Perundhu nilaiyam enge irukkiradhu?',
      referenceEnglish: 'Where is the bus station?',
      acceptedAnswers: <String>[
        'Where is the bus stop',
        'Where is bus station',
      ],
      keywords: <String>['where', 'bus', 'station'],
      wordBank: <String>['Where', 'is', 'the', 'bus', 'station?'],
      grammarNote:
          '“எங்கே” means “where” and typically comes right before the verb “இருக்கிறது” (is).',
    ),
    SentenceTranslationItem(
      id: 'st_thank_you',
      context: 'Daily Life',
      tamil: 'உங்கள் உதவிக்கு மிக்க நன்றி.',
      pronunciation: 'Ungal udhavikku mikka nanri.',
      referenceEnglish: 'Thank you very much for your help.',
      acceptedAnswers: <String>[
        'Thanks a lot for your help',
        'Thank you for your help',
      ],
      keywords: <String>['thank', 'your', 'help'],
      wordBank: <String>['Thank', 'you', 'very', 'much', 'for', 'your', 'help.'],
      grammarNote:
          '“உதவிக்கு” adds the “-க்கு” (“for/to”) ending to “உதவி” (help).',
    ),
    SentenceTranslationItem(
      id: 'st_speak_slowly',
      context: 'Communication',
      tamil: 'தயவுசெய்து மெதுவாகப் பேசுங்கள்.',
      pronunciation: 'Thayavuseydhu medhuvaagap pesungal.',
      referenceEnglish: 'Please speak slowly.',
      acceptedAnswers: <String>[
        'Please talk slowly',
        'Kindly speak slowly',
      ],
      keywords: <String>['please', 'speak', 'slowly'],
      wordBank: <String>['Please', 'speak', 'slowly.'],
      grammarNote:
          'Adding “-ங்கள்” to “பேசு” turns the command into a polite request.',
    ),
    SentenceTranslationItem(
      id: 'st_going_home',
      context: 'Daily Life',
      tamil: 'நாங்கள் இப்போது வீட்டிற்குச் செல்கிறோம்.',
      pronunciation: 'Naangal ippozhudhu veettirkuch selgirom.',
      referenceEnglish: 'We are going home now.',
      acceptedAnswers: <String>[
        'We go home now',
        'Now we are going home',
      ],
      keywords: <String>['we', 'going', 'home', 'now'],
      wordBank: <String>['We', 'are', 'going', 'home', 'now.'],
      grammarNote:
          '“வீட்டிற்கு” means “to home”, and “-கிறோம்” marks “we” in present tense.',
    ),
    SentenceTranslationItem(
      id: 'st_meeting_starts',
      context: 'Business',
      tamil: 'கூட்டம் பத்து மணிக்குத் தொடங்குகிறது.',
      pronunciation: 'Koottam paththu manikkuth thodangugiradhu.',
      referenceEnglish: 'The meeting starts at ten.',
      acceptedAnswers: <String>[
        'The meeting starts at ten o clock',
        'The meeting begins at ten',
        'The meeting starts at 10',
        'Meeting starts at ten',
      ],
      keywords: <String>['meeting', 'ten'],
      wordBank: <String>['The', 'meeting', 'starts', 'at', 'ten.'],
      grammarNote:
          '“பத்து மணிக்கு” literally means “at the ten o’clock hour”.',
    ),
    SentenceTranslationItem(
      id: 'st_learn_tamil',
      context: 'Education',
      tamil: 'நான் தமிழ் கற்றுக்கொள்கிறேன்.',
      pronunciation: 'Naan Tamil katrukkolgiren.',
      referenceEnglish: 'I am learning Tamil.',
      acceptedAnswers: <String>[
        'I learn Tamil',
      ],
      keywords: <String>['I', 'Tamil'],
      wordBank: <String>['I', 'am', 'learning', 'Tamil.'],
      grammarNote:
          '“கற்றுக்கொள்” is a compound verb meaning “to learn (for oneself)”.',
    ),
    SentenceTranslationItem(
      id: 'st_receive_message',
      context: 'Technology',
      tamil: 'எனக்கு உங்கள் செய்தி கிடைத்தது.',
      pronunciation: 'Enakku ungal seydhi kidaithadhu.',
      referenceEnglish: 'I received your message.',
      acceptedAnswers: <String>[
        'I got your message',
        'Your message reached me',
      ],
      keywords: <String>['I', 'your', 'message'],
      wordBank: <String>['I', 'received', 'your', 'message.'],
      grammarNote:
          'Tamil often uses dative “எனக்கு” (“to me”) with verbs like “கிடைத்தது” (was received).',
    ),
  ];
}
