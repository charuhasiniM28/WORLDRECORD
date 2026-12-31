import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:translia/app.dart';
import 'package:translia/models/auth_user.dart';
import 'package:translia/models/dictionary_entry.dart';
import 'package:translia/models/fill_blank_item.dart';
import 'package:translia/models/learning_history_entry.dart';
import 'package:translia/models/quiz_result.dart';
import 'package:translia/models/sentence_translation_item.dart';
import 'package:translia/providers/learning_controller.dart';
import 'package:translia/providers/settings_controller.dart';
import 'package:translia/screens/achievements_screen.dart';
import 'package:translia/screens/daily_challenge_screen.dart';
import 'package:translia/screens/learning_history_screen.dart';
import 'package:translia/screens/profile_screen.dart';
import 'package:translia/screens/progress_dashboard_screen.dart';
import 'package:translia/screens/quiz_result_screen.dart';
import 'package:translia/screens/settings_screen.dart';
import 'package:translia/screens/word_detail_screen.dart';
import 'package:translia/services/auth_service.dart';
import 'package:translia/services/pronunciation_service.dart';
import 'package:translia/widgets/widgets.dart';

class _WidgetFakePronunciationEngine implements PronunciationEngine {
  final List<String> spoken = <String>[];
  int pauseCount = 0;
  int stopCount = 0;

  @override
  Future<void> configure({
    required VoidCallback onStart,
    required VoidCallback onComplete,
    required VoidCallback onPause,
    required void Function(String message) onError,
  }) async {}

  @override
  Future<void> speak({
    required String text,
    required String languageCode,
    double speechRate = 0.45,
  }) async {
    spoken.add('$languageCode:$text');
  }

  @override
  Future<void> pause() async {
    pauseCount += 1;
  }

  @override
  Future<void> stop() async {
    stopCount += 1;
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets('Splash screen displays branding and navigates to onboarding',
      (tester) async {
    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showOnboarding: true,
        showLogin: false,
        splashDuration: Duration(milliseconds: 500),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byType(TransliaLogo), findsOneWidget);
    expect(find.text('Translia'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('தமிழ்'), findsOneWidget);
    expect(find.text('Loading Translia · தயாராகிறது...'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Instant Tamil–English Lookup'), findsOneWidget);
  });

  testWidgets('Onboarding supports Next, Back, and Get Started navigation',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: true,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Instant Tamil–English Lookup'), findsOneWidget);
    expect(find.text('Skip · தவிர்'), findsOneWidget);
    expect(find.text('Back'), findsNothing);

    await tester.tap(find.text('Next · அடுத்து'));
    await tester.pumpAndSettle();
    expect(find.text('Examples & Pronunciation'), findsOneWidget);
    expect(find.text('Back'), findsOneWidget);

    await tester.tap(find.text('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Instant Tamil–English Lookup'), findsOneWidget);

    await tester.tap(find.text('Next · அடுத்து'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Next · அடுத்து'));
    await tester.pumpAndSettle();
    expect(find.text('Bookmarks & Offline Access'), findsOneWidget);
    expect(find.text('Skip · தவிர்'), findsNothing);

    await tester.tap(find.text('Get Started · தொடங்கு'));
    await tester.pumpAndSettle();
    expect(find.text('Language Options'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('has_completed_onboarding'), isTrue);
  });

  testWidgets('Onboarding Skip navigates straight to home dashboard',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: true,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip · தவிர்'));
    await tester.pumpAndSettle();

    expect(find.text('Learning Statistics'), findsOneWidget);
  });

  testWidgets(
      'Login validates inputs, shows auth error, toggles visibility, signs in, and logs out',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const authService = AuthService();
    await authService.register(
      name: 'Hasini',
      email: 'hello@translia.app',
      password: 'secret123',
    );
    await authService.logout();

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign In · உள்நுழை'));
    await tester.pump();
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'invalid-email');
    await tester.enterText(fields.at(1), '123');
    await tester.pump();
    expect(find.text('Please enter a valid email address.'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters.'), findsOneWidget);

    final passwordFieldBefore = tester.widget<EditableText>(find.descendant(
      of: fields.at(1),
      matching: find.byType(EditableText),
    ));
    expect(passwordFieldBefore.obscureText, isTrue);

    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    final passwordFieldAfter = tester.widget<EditableText>(find.descendant(
      of: fields.at(1),
      matching: find.byType(EditableText),
    ));
    expect(passwordFieldAfter.obscureText, isFalse);

    await tester.tap(find.byTooltip('Hide password'));
    await tester.pump();

    await tester.enterText(fields.at(0), 'hello@translia.app');
    await tester.enterText(fields.at(1), 'wrongpass');
    await tester.tap(find.text('Sign In · உள்நுழை'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Invalid email or password.'), findsOneWidget);

    await tester.enterText(fields.at(1), 'secret123');
    await tester.tap(find.text('Sign In · உள்நுழை'));
    await tester.pumpAndSettle();
    expect(find.text('Active'), findsOneWidget);
    expect(find.textContaining('Hasini'), findsOneWidget);

    await tester.tap(find.byTooltip('Logout'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(await authService.restoreSession(), isNull);
  });

  testWidgets(
      'Registration validates fields, handles duplicate email, and signs in',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const authService = AuthService();
    await authService.register(
      name: 'Existing',
      email: 'taken@translia.app',
      password: 'password123',
    );
    await authService.logout();

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsOneWidget);

    await tester.tap(find.text('Create Account · பதிவு செய்'));
    await tester.pump();
    expect(find.text('Please enter your name.'), findsOneWidget);
    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
    expect(find.text('Please confirm your password.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'A');
    await tester.enterText(fields.at(1), 'bad-email');
    await tester.enterText(fields.at(2), '123456');
    await tester.enterText(fields.at(3), '654321');
    await tester.pump();
    expect(find.text('Name must be at least 2 characters.'), findsOneWidget);
    expect(find.text('Please enter a valid email address.'), findsOneWidget);
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.tap(find.byTooltip('Show confirm password'));
    await tester.pump();
    final confirmEditable = tester.widget<EditableText>(find.descendant(
      of: fields.at(3),
      matching: find.byType(EditableText),
    ));
    expect(confirmEditable.obscureText, isFalse);

    await tester.enterText(fields.at(0), 'Hasini');
    await tester.enterText(fields.at(1), 'taken@translia.app');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.enterText(fields.at(3), 'secret123');
    await tester.pump();
    await tester.tap(find.text('Create Account · பதிவு செய்'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(
      find.text('An account with this email already exists. Please sign in.'),
      findsOneWidget,
    );

    await tester.enterText(fields.at(1), 'hasini@translia.app');
    await tester.pump();
    await tester.tap(find.text('Create Account · பதிவு செய்'));
    await tester.pumpAndSettle();
    expect(find.text('Active'), findsOneWidget);
    expect(find.textContaining('Hasini'), findsOneWidget);
    expect(await authService.restoreSession(), isNotNull);
  });

  testWidgets('Login Continue as Guest creates guest session', (tester) async {
    tester.view.physicalSize = const Size(1080, 2200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: true,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue as Guest'));
    await tester.pumpAndSettle();

    expect(find.text('Guest'), findsOneWidget);
    expect(find.text('Learning Statistics'), findsOneWidget);
  });

  testWidgets('Home dashboard supports search, language switch, and daily word',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final dailyWord = DictionaryEntry.wordOfTheDay();

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Language Options'), findsOneWidget);
    expect(find.text('Word of the Day · இன்றைய சொல்'), findsOneWidget);
    expect(find.text(dailyWord.english), findsOneWidget);
    expect(find.text('Learning Statistics'), findsOneWidget);
    expect(find.text('Daily Learning Goal'), findsOneWidget);
    expect(find.text('Words Learned'), findsOneWidget);
    expect(find.text('Day Streak'), findsOneWidget);
    expect(find.text('Saved Words'), findsOneWidget);
    expect(find.text('Searches Today'), findsOneWidget);

    // Switch language direction to Tamil -> English
    await tester.tap(find.text('TA → EN'));
    await tester.pumpAndSettle();
    expect(find.text('தமிழ் அல்லது ஆங்கில சொல் தேடு...'), findsOneWidget);

    // Instant search filters words live
    await tester.enterText(find.byType(TextField), 'courage');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text('1 matching word'), findsOneWidget);
    expect(find.text('துணிவு'), findsOneWidget);

    // Clear search
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('1 matching word'), findsNothing);
  });

  testWidgets(
      'Bottom navigation switches between Home, Dictionary, Practice, Saved, and Profile',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    // All 5 destinations exist
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Dictionary'), findsOneWidget);
    expect(find.text('Practice'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Dictionary tab & category filter
    await tester.tap(find.text('Dictionary'));
    await tester.pumpAndSettle();
    expect(find.text('Dictionary · அகராதி'), findsOneWidget);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Values'));
    await tester.pumpAndSettle();
    expect(find.text('Wisdom'), findsOneWidget);
    expect(find.text('Gratitude'), findsOneWidget);

    // Practice tab: reveal flashcard & switch to Quick Quiz
    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();
    expect(find.text('Practice · பயிற்சி'), findsOneWidget);
    await tester.tap(find.text('Reveal Meaning'));
    await tester.pumpAndSettle();
    expect(find.text('Hide Meaning'), findsOneWidget);
    expect(find.text('Example · எடுத்துக்காட்டு'), findsOneWidget);
    await tester.tap(find.text('Quick Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Choose the matching translation'), findsOneWidget);

    // Saved tab shows default bookmarked word ("Bridge")
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('Saved · சேமிப்பு'), findsOneWidget);
    expect(find.text('1 saved'), findsOneWidget);
    expect(find.text('Bridge'), findsOneWidget);

    // Profile tab shows preferences and dark mode switch
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile · சுயவிவரம்'), findsOneWidget);
    expect(find.text('Preferences'), findsOneWidget);
    expect(find.text('Dark Mode'), findsOneWidget);
  });

  testWidgets('Tamil to English search finds meanings for Tamil and phonetic input',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    // Open dedicated Tamil -> English screen from Home
    await tester.tap(find.text('Tamil → EN'));
    await tester.pumpAndSettle();
    expect(find.text('தமிழ் → ஆங்கிலம் அகராதி'), findsOneWidget);

    // Search Tamil script word
    await tester.enterText(find.byType(TextField), 'அமைதி');
    await tester.tap(find.text('Find'));
    await tester.pumpAndSettle();
    expect(find.text('Serenity'), findsOneWidget);
    expect(
      find.text('A state of being calm, peaceful, and untroubled.'),
      findsOneWidget,
    );

    // Search phonetic/Tanglish spelling
    await tester.enterText(find.byType(TextField), 'nanri');
    await tester.tap(find.text('Find'));
    await tester.pumpAndSettle();
    expect(find.text('Gratitude'), findsOneWidget);

    // Clear reveals recent searches
    await tester.tap(find.byTooltip('Clear Tamil search'));
    await tester.pumpAndSettle();
    expect(find.text('Recent Searches'), findsOneWidget);
    expect(find.text('nanri'), findsOneWidget);

    // No match state
    await tester.enterText(find.byType(TextField), 'zzzzzz');
    await tester.tap(find.text('Find'));
    await tester.pumpAndSettle();
    expect(find.text('No English meaning found'), findsOneWidget);
  });

  testWidgets(
      'English to Tamil search finds Tamil meanings, saves history, and handles no match',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    // Open dedicated English -> Tamil screen from Home
    await tester.tap(find.text('EN → Tamil'));
    await tester.pumpAndSettle();
    expect(find.text('ஆங்கிலம் → தமிழ் அகராதி'), findsOneWidget);

    // Search English word
    await tester.enterText(find.byType(TextField), 'Serenity');
    await tester.tap(find.text('Find'));
    await tester.pumpAndSettle();
    expect(find.text('அமைதி'), findsOneWidget);
    expect(
      find.text('மன அமைதியான, சாந்தமான மற்றும் தெளிவான நிலை.'),
      findsOneWidget,
    );

    // Search by English definition keyword
    await tester.enterText(find.byType(TextField), 'thankful');
    await tester.tap(find.text('Find'));
    await tester.pumpAndSettle();
    expect(find.text('நன்றி'), findsOneWidget);

    // Clear reveals recent searches
    await tester.tap(find.byTooltip('Clear English search'));
    await tester.pumpAndSettle();
    expect(find.text('Recent Searches'), findsOneWidget);
    expect(find.text('thankful'), findsOneWidget);

    // No match state
    await tester.enterText(find.byType(TextField), 'zzzzzz');
    await tester.tap(find.text('Find'));
    await tester.pumpAndSettle();
    expect(find.text('No Tamil meaning found'), findsOneWidget);
  });

  testWidgets(
      'Detailed word screen displays bilingual translations, meanings, pronunciation, POS, and synonyms',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    // Open Dictionary tab and tap "Serenity"
    await tester.tap(find.text('Dictionary'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Serenity'));
    await tester.pumpAndSettle();

    // Header & hero translations
    expect(find.text('Word Details · சொல் விவரம்'), findsOneWidget);
    expect(find.text('Translations · மொழிபெயர்ப்புகள்'), findsOneWidget);
    expect(find.text('Serenity'), findsOneWidget);
    expect(find.text('அமைதி'), findsOneWidget);

    // Meanings in both languages
    expect(find.text('Meanings · பொருள்கள்'), findsOneWidget);
    expect(
      find.text('A state of being calm, peaceful, and untroubled.'),
      findsOneWidget,
    );
    expect(
      find.text('மன அமைதியான, சாந்தமான மற்றும் தெளிவான நிலை.'),
      findsOneWidget,
    );

    // Pronunciation in both languages
    expect(find.text('Pronunciation · உச்சரிப்பு'), findsOneWidget);
    expect(find.text('/sə-ˈren-ə-ti/'), findsOneWidget);
    expect(find.text('/a-mai-dhi/'), findsOneWidget);

    // Part of speech in both languages
    expect(find.text('Part of Speech · சொல் வகை'), findsOneWidget);
    expect(find.text('Noun'), findsWidgets);
    expect(find.text('பெயர்ச்சொல்'), findsWidgets);

    // Synonyms in both languages
    expect(find.text('Synonyms · இணைச்சொற்கள்'), findsOneWidget);
    expect(find.text('Calm'), findsOneWidget);
    expect(find.text('Tranquility'), findsOneWidget);
    expect(find.text('சாந்தம்'), findsOneWidget);
    expect(find.text('நிம்மதி'), findsOneWidget);

    // Examples & actions
    expect(find.text('Examples · எடுத்துக்காட்டுகள்'), findsOneWidget);
    expect(find.text('Example 1'), findsOneWidget);
    expect(find.text('Example 2'), findsOneWidget);
    expect(
      find.text('“The morning lake offered complete serenity.”'),
      findsOneWidget,
    );
    expect(
      find.text('“காலை ஏரி முழுமையான மன அமைதியைத் தந்தது.”'),
      findsOneWidget,
    );
    expect(
      find.text('“Deep breathing brings serenity during busy hours.”'),
      findsOneWidget,
    );
    await tester.tap(find.text('Mark Learned'));
    await tester.pumpAndSettle();
    expect(find.text('Learned'), findsWidgets);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets(
      'WordDetailScreen supports Play, Pause, Resume, and Stop audio for English and Tamil',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final learning = LearningController();
    await learning.initialize();
    final fakeEngine = _WidgetFakePronunciationEngine();
    final pronunciation = PronunciationController(engine: fakeEngine);
    final entry = DictionaryEntry.samples.first;

    await tester.pumpWidget(
      MaterialApp(
        home: WordDetailScreen(
          controller: learning,
          entry: entry,
          pronunciationController: pronunciation,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Play English pronunciation
    await tester.tap(find.byTooltip('Play English pronunciation'));
    await tester.pumpAndSettle();
    expect(fakeEngine.spoken, contains('en-US:Serenity'));
    expect(find.text('Playing...'), findsOneWidget);
    expect(find.text('Pause'), findsOneWidget);

    // Pause English pronunciation
    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();
    expect(fakeEngine.pauseCount, 1);
    expect(find.text('Paused'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);

    // Play Tamil pronunciation (stops English and speaks Tamil)
    await tester.tap(find.byTooltip('Play தமிழ் pronunciation'));
    await tester.pumpAndSettle();
    expect(fakeEngine.stopCount, 1);
    expect(fakeEngine.spoken, contains('ta-IN:அமைதி'));
    expect(find.byTooltip('Pause தமிழ் pronunciation'), findsOneWidget);

    // Stop Tamil pronunciation
    await tester.tap(find.byTooltip('Stop தமிழ் pronunciation'));
    await tester.pumpAndSettle();
    expect(find.text('Playing...'), findsNothing);
    expect(find.text('Paused'), findsNothing);

    pronunciation.dispose();
    learning.dispose();
  });

  testWidgets(
      'Vocabulary categories section displays all 7 topics and opens topic words',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Vocabulary Categories'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Vocabulary Categories'), findsOneWidget);
    expect(find.text('Daily Life'), findsOneWidget);
    expect(find.text('Education'), findsOneWidget);
    expect(find.text('Travel'), findsOneWidget);
    expect(find.text('Business'), findsOneWidget);
    expect(find.text('Food'), findsOneWidget);
    expect(find.text('Technology'), findsOneWidget);
    expect(find.text('Communication'), findsOneWidget);

    await tester.ensureVisible(find.text('Food'));
    await tester.tap(find.text('Food'));
    await tester.pumpAndSettle();

    expect(find.text('Meal'), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);
    expect(find.text('0 of 2 words learned'), findsOneWidget);

    await tester.tap(find.text('Meal'));
    await tester.pumpAndSettle();
    expect(find.text('Word Details · சொல் விவரம்'), findsOneWidget);
    expect(find.text('உணவு'), findsOneWidget);
  });

  testWidgets(
      'Vocabulary levels section displays Beginner, Intermediate, and Advanced and opens level words',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Vocabulary Levels'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('Vocabulary Levels'), findsOneWidget);
    expect(find.text('Beginner'), findsOneWidget);
    expect(find.text('தொடக்க நிலை'), findsOneWidget);
    expect(find.text('Intermediate'), findsOneWidget);
    expect(find.text('இடைநிலை'), findsOneWidget);
    expect(find.text('Advanced'), findsOneWidget);
    expect(find.text('மேம்பட்ட நிலை'), findsOneWidget);

    await tester.ensureVisible(find.text('Advanced'));
    await tester.tap(find.text('Advanced'));
    await tester.pumpAndSettle();

    expect(find.text('Serenity'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Eloquence'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Eloquence'), findsOneWidget);

    await tester.tap(find.text('Eloquence'));
    await tester.pumpAndSettle();
    expect(find.text('Word Details · சொல் விவரம்'), findsOneWidget);
    expect(find.text('சொல்லாட்சி'), findsOneWidget);
    expect(find.text('Advanced'), findsWidgets);
  });

  testWidgets(
      'Recent searches section records Tamil and English lookups with quick access',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Recent Searches'), findsOneWidget);
    expect(
      find.text(
        'No recent searches yet. Search an English or Tamil word for quick access here.',
      ),
      findsOneWidget,
    );

    // Search an English word
    await tester.enterText(find.byType(TextField), 'Serenity');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    // Search a Tamil word
    await tester.enterText(find.byType(TextField), 'ஒளி');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    // Clear search bar to reveal unified Recent Searches section
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();

    expect(find.text('Clear All'), findsOneWidget);
    expect(find.text('Serenity'), findsWidgets);
    expect(find.text('ஒளி'), findsWidgets);

    // Tap Tamil recent search for quick access directly to WordDetailScreen
    await tester.tap(find.text('ஒளி').first);
    await tester.pumpAndSettle();
    expect(find.text('Word Details · சொல் விவரம்'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Remove Serenity from recent searches'));
    await tester.pumpAndSettle();
    expect(
      find.byTooltip('Remove Serenity from recent searches'),
      findsNothing,
    );

    await tester.tap(find.text('Clear All'));
    await tester.pumpAndSettle();
    expect(find.text('Clear All'), findsNothing);
    expect(
      find.text(
        'No recent searches yet. Search an English or Tamil word for quick access here.',
      ),
      findsOneWidget,
    );
  });

  testWidgets(
      'Bookmark feature saves words, filters Saved list, supports Undo remove and Clear All',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    // Open Dictionary and bookmark 'Serenity'
    await tester.tap(find.text('Dictionary'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bookmark word').first);
    await tester.pumpAndSettle();

    // Switch to Saved tab — shows both default 'Bridge' and newly saved 'Serenity'
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(find.text('2 saved'), findsOneWidget);
    expect(find.text('Serenity'), findsOneWidget);
    expect(find.text('Bridge'), findsOneWidget);

    // Filter saved words
    await tester.enterText(find.byType(TextField), 'Serenity');
    await tester.pumpAndSettle();
    expect(find.text('Serenity'), findsWidgets);
    expect(find.text('Bridge'), findsNothing);

    await tester.tap(find.byTooltip('Clear saved filter'));
    await tester.pumpAndSettle();

    // Remove bookmark and Undo via snackbar
    await tester.tap(find.byTooltip('Remove bookmark').first);
    await tester.pumpAndSettle();
    expect(find.text('1 saved'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('2 saved'), findsOneWidget);

    // Clear All via confirmation dialog
    await tester.tap(find.byTooltip('Clear all saved words'));
    await tester.pumpAndSettle();
    expect(find.text('Clear all saved words?'), findsOneWidget);
    await tester.tap(find.text('Clear All'));
    await tester.pumpAndSettle();

    expect(find.text('0 saved'), findsOneWidget);
    expect(find.text('No saved words yet'), findsOneWidget);
    expect(find.text('Browse Dictionary'), findsOneWidget);
  });

  testWidgets(
      'Saved word screen supports review status filter, sorting, and flashcard revisit',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    // Bookmark 'Serenity' and 'Light' (Bridge is bookmarked by default)
    await tester.tap(find.text('Dictionary'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bookmark word').first); // Serenity
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Bookmark word').first); // Light
    await tester.pumpAndSettle();

    // Jump to Saved Words via the Home 'Saved Words' stat card
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Home'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Saved Words'));
    await tester.tap(find.text('Saved Words'));
    await tester.pumpAndSettle();

    expect(find.text('Revisit Favorites · மீள்பார்வை'), findsOneWidget);
    expect(find.text('3 saved'), findsOneWidget);

    // Filter by review status: Learned
    await tester.tap(find.widgetWithText(ChoiceChip, 'Learned (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Serenity'), findsNothing);

    // Reset back to All
    await tester.tap(find.widgetWithText(ChoiceChip, 'All (3)'));
    await tester.pumpAndSettle();

    // Sort alphabetically A–Z
    await tester.tap(find.byTooltip('Sort saved words'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sort: A–Z'));
    await tester.pumpAndSettle();
    expect(find.text('Sorted by A–Z'), findsOneWidget);

    // Search saved words using Tamil script
    await tester.enterText(find.byType(TextField), 'பாலம்');
    await tester.pumpAndSettle();
    expect(find.text('Bridge'), findsOneWidget);
    expect(find.text('Serenity'), findsNothing);

    await tester.tap(find.byTooltip('Clear saved filter'));
    await tester.pumpAndSettle();

    // Launch Review Saved flashcards/quiz mode
    await tester.tap(find.text('Review'));
    await tester.pumpAndSettle();
    expect(find.text('Review Saved · மீள்பார்வை'), findsOneWidget);
    expect(find.text('Card 1 of 3'), findsOneWidget);
  });

  testWidgets(
      'Bilingual flashcard flips with 3D animation between Tamil front and English meaning back',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Practice'));
    await tester.pumpAndSettle();

    // Front face shows Tamil word ("அமைதி") and hides English meaning
    expect(find.byType(BilingualFlashcard), findsOneWidget);
    expect(find.text('தமிழ் → EN'), findsOneWidget);
    expect(find.text('அமைதி'), findsOneWidget);
    expect(find.text('English Meaning'), findsNothing);
    expect(
      find.text('A state of being calm, peaceful, and untroubled.'),
      findsNothing,
    );

    // Tap card to trigger 3D flip animation to the English back face
    await tester.tap(find.byType(BilingualFlashcard));
    await tester.pump(const Duration(milliseconds: 210));
    await tester.pumpAndSettle();

    expect(find.text('English Meaning'), findsOneWidget);
    expect(find.text('Serenity'), findsOneWidget);
    expect(
      find.text('A state of being calm, peaceful, and untroubled.'),
      findsOneWidget,
    );
    expect(find.text('Example · எடுத்துக்காட்டு'), findsOneWidget);
    expect(find.text('Hide Meaning'), findsOneWidget);

    // Flip back to Tamil front
    await tester.tap(find.byType(BilingualFlashcard));
    await tester.pumpAndSettle();
    expect(find.text('அமைதி'), findsOneWidget);
    expect(find.text('English Meaning'), findsNothing);

    // Swap direction chip to EN -> தமிழ்
    await tester.tap(find.byTooltip('Swap flashcard front language'));
    await tester.pumpAndSettle();
    expect(find.text('EN → தமிழ்'), findsOneWidget);
    expect(find.text('Serenity'), findsOneWidget);

    // Next Card advances to Bridge and Previous returns to Serenity
    await tester.tap(find.text('Next Card'));
    await tester.pumpAndSettle();
    expect(find.text('Card 2 of 36'), findsOneWidget);
    expect(find.text('Bridge'), findsOneWidget);

    await tester.tap(find.text('Previous'));
    await tester.pumpAndSettle();
    expect(find.text('Card 1 of 36'), findsOneWidget);
    expect(find.text('Serenity'), findsOneWidget);
  });

  testWidgets(
      'Tamil to English quiz shows four options, instant answer feedback, results, and restart',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final learning = LearningController();
    await learning.initialize();
    final fakeEngine = _WidgetFakePronunciationEngine();
    final pronunciation = PronunciationController(engine: fakeEngine);
    final entries = DictionaryEntry.samples.take(2).toList();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: TamilEnglishQuiz(
              entries: entries,
              allEntries: DictionaryEntry.samples,
              pronunciationController: pronunciation,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Question 1: Tamil word "அமைதி" with 4 labeled options (A–D)
    expect(find.byType(TamilEnglishQuiz), findsOneWidget);
    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.text('அமைதி'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('D'), findsOneWidget);

    // Select correct English answer ("Serenity") -> instant positive feedback
    await tester.tap(find.text('Serenity'));
    await tester.pumpAndSettle();
    expect(find.text('Correct! · சரியான பதில்!'), findsOneWidget);
    expect(find.text('Score: 1 / 1'), findsOneWidget);

    // Advance to Question 2 ("பாலம்" -> "Bridge")
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    expect(find.text('Question 2 of 2'), findsOneWidget);
    expect(find.text('பாலம்'), findsOneWidget);

    // Tap a wrong option (label 'A' — shifted so 'Bridge' is at index 1)
    await tester.tap(find.text('A'));
    await tester.pumpAndSettle();
    expect(find.text('Not quite · தவறான பதில்'), findsOneWidget);
    expect(find.text('Correct answer: Bridge'), findsOneWidget);
    expect(find.text('Score: 1 / 2'), findsOneWidget);

    // View final results summary and restart
    await tester.tap(find.text('View Results'));
    await tester.pumpAndSettle();
    expect(find.text('Quiz Complete · வினாடி வினா முடிந்தது'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);

    await tester.tap(find.text('Restart Quiz'));
    await tester.pumpAndSettle();
    expect(find.text('Question 1 of 2'), findsOneWidget);
    expect(find.text('Score: 0 / 0'), findsOneWidget);

    pronunciation.dispose();
    learning.dispose();
  });

  testWidgets(
      'English to Tamil quiz shows English question, four Tamil options, feedback, and score tracking',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final learning = LearningController();
    await learning.initialize();
    final fakeEngine = _WidgetFakePronunciationEngine();
    final pronunciation = PronunciationController(engine: fakeEngine);
    final entries = DictionaryEntry.samples.take(2).toList();
    int? completedScore;
    int? completedTotal;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: EnglishTamilQuiz(
              entries: entries,
              allEntries: DictionaryEntry.samples,
              pronunciationController: pronunciation,
              bestScore: 1,
              onQuizCompleted: (score, total) {
                completedScore = score;
                completedTotal = total;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Question 1: English word "Serenity" with 4 labeled Tamil options (A–D)
    expect(find.byType(EnglishTamilQuiz), findsOneWidget);
    expect(find.text('EN → தமிழ்'), findsOneWidget);
    expect(find.text('Choose the Tamil translation'), findsOneWidget);
    expect(find.text('Serenity'), findsOneWidget);
    expect(find.text('Best: 1'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.text('C'), findsOneWidget);
    expect(find.text('D'), findsOneWidget);

    // Select correct Tamil answer ("அமைதி") -> instant positive feedback
    await tester.tap(find.text('அமைதி'));
    await tester.pumpAndSettle();
    expect(find.text('Correct! · சரியான பதில்!'), findsOneWidget);
    expect(find.text('Score: 1 / 1'), findsOneWidget);

    // Advance to Question 2 ("Bridge" -> "பாலம்")
    await tester.tap(find.text('Next Question'));
    await tester.pumpAndSettle();
    expect(find.text('Bridge'), findsOneWidget);

    await tester.tap(find.text('பாலம்'));
    await tester.pumpAndSettle();
    expect(find.text('Streak: 2'), findsOneWidget);
    expect(find.text('Score: 2 / 2'), findsOneWidget);

    // View final results summary and confirm callback fired with 2 / 2
    await tester.tap(find.text('View Results'));
    await tester.pumpAndSettle();
    expect(find.text('Quiz Complete · வினாடி வினா முடிந்தது'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Best Score: 2'), findsOneWidget);
    expect(completedScore, 2);
    expect(completedTotal, 2);

    pronunciation.dispose();
    learning.dispose();
  });

  testWidgets(
      'Fill in the blanks activity supports bilingual word bank, hints, typing, feedback, and results',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakeEngine = _WidgetFakePronunciationEngine();
    final pronunciation = PronunciationController(engine: fakeEngine);
    final items = FillBlankItem.samples.take(2).toList();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: FillInBlanksActivity(
              pronunciationController: pronunciation,
              items: items,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Default EN -> தமிழ் mode: English clue + Tamil blank
    expect(find.byType(FillInBlanksActivity), findsOneWidget);
    expect(find.text('Sentence 1 of 2'), findsOneWidget);
    expect(
      find.text('“I walk in the park every morning.”'),
      findsOneWidget,
    );
    expect(
      find.text('நான் தினமும் _____ பூங்காவில் நடக்கிறேன்.'),
      findsOneWidget,
    );

    // Toggle Hint
    await tester.tap(find.text('Hint'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Early part of the day'), findsOneWidget);

    // Tap correct Tamil option chip ("காலை")
    await tester.tap(find.widgetWithText(ActionChip, 'காலை'));
    await tester.pumpAndSettle();
    expect(find.text('Correct! · சரியான பதில்!'), findsOneWidget);
    expect(find.text('Score: 1 / 1'), findsOneWidget);

    // Advance to sentence 2 and type a wrong Tamil answer
    await tester.tap(find.text('Next Sentence'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'தவறு');
    await tester.tap(find.text('Check'));
    await tester.pumpAndSettle();
    expect(find.text('Not quite · தவறான பதில்'), findsOneWidget);
    expect(find.text('Missing word: வணக்கம்'), findsOneWidget);

    // View results summary
    await tester.tap(find.text('View Results'));
    await tester.pumpAndSettle();
    expect(find.text('Activity Complete · பயிற்சி முடிந்தது'), findsOneWidget);
    expect(find.text('Score: 1 / 2'), findsOneWidget);

    // Practice Again and switch to தமிழ் -> EN mode
    await tester.tap(find.text('Practice Again'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'தமிழ் → EN'));
    await tester.pumpAndSettle();
    expect(
      find.text('I walk in the park every _____.'),
      findsOneWidget,
    );

    pronunciation.dispose();
  });

  testWidgets(
      'Word matching activity connects Tamil words with English meanings and completes rounds',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakeEngine = _WidgetFakePronunciationEngine();
    final pronunciation = PronunciationController(engine: fakeEngine);
    int? completedMatches;
    int? completedAttempts;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: WordMatchingActivity(
              entries: DictionaryEntry.samples.take(6).toList(),
              pronunciationController: pronunciation,
              roundSize: 3,
              onRoundCompleted: (matched, attempts) {
                completedMatches = matched;
                completedAttempts = attempts;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(WordMatchingActivity), findsOneWidget);
    expect(find.text('Matched: 0 / 3'), findsOneWidget);
    expect(find.text('Round 1'), findsOneWidget);
    expect(find.text('தமிழ் சொற்கள்'), findsOneWidget);
    expect(find.text('English Meanings'), findsOneWidget);

    // Wrong match attempt: "அமைதி" (Serenity) + "Bridge"
    await tester.tap(find.text('அமைதி'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bridge'));
    await tester.pumpAndSettle();
    expect(
      find.text('Not a match — try again! · மீண்டும் முயற்சிக்கவும்'),
      findsOneWidget,
    );
    expect(find.text('Attempts: 1'), findsOneWidget);
    expect(find.text('Matched: 0 / 3'), findsOneWidget);

    // Correct match (Tamil -> English): "அமைதி" + "Serenity"
    await tester.tap(find.text('அமைதி'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Serenity'));
    await tester.pumpAndSettle();
    expect(find.text('Matched! · சரியான இணைப்பு!'), findsOneWidget);
    expect(find.text('Matched: 1 / 3'), findsOneWidget);

    // Correct match (English -> Tamil order): "Bridge" + "பாலம்"
    await tester.tap(find.text('Bridge'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('பாலம்'));
    await tester.pumpAndSettle();
    expect(find.text('Matched: 2 / 3'), findsOneWidget);
    expect(find.text('Streak: 2'), findsOneWidget);

    // Final match: "ஒளி" + "Light" -> completes round with 3 / 4 (75%)
    await tester.tap(find.text('ஒளி'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    expect(
      find.text('All Pairs Matched! · அனைத்தும் இணைக்கப்பட்டது!'),
      findsOneWidget,
    );
    expect(find.text('Accuracy: 75%'), findsOneWidget);
    expect(find.text('Attempts: 4'), findsNWidgets(2));
    expect(completedMatches, 3);
    expect(completedAttempts, 4);

    // Advance to Round 2 with new words
    await tester.tap(find.text('Next Round'));
    await tester.pumpAndSettle();
    expect(find.text('Round 2'), findsOneWidget);
    expect(find.text('Matched: 0 / 3'), findsOneWidget);
    expect(find.text('Wisdom'), findsOneWidget);

    pronunciation.dispose();
  });

  testWidgets(
      'Sentence translation practice evaluates exact and partial Tamil to English answers with feedback',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final fakeEngine = _WidgetFakePronunciationEngine();
    final pronunciation = PronunciationController(engine: fakeEngine);
    final items = SentenceTranslationItem.samples.take(2).toList();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: SentenceTranslationActivity(
              pronunciationController: pronunciation,
              items: items,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Prompt displays Tamil sentence and toggles pronunciation guide
    expect(find.byType(SentenceTranslationActivity), findsOneWidget);
    expect(find.text('Sentence 1 of 2'), findsOneWidget);
    expect(
      find.text('காலை வணக்கம், நீங்கள் எப்படி இருக்கிறீர்கள்?'),
      findsOneWidget,
    );
    await tester.tap(find.text('Show Pronunciation'));
    await tester.pumpAndSettle();
    expect(
      find.text('Kaalai vanakkam, neengal eppadi irukkireergal?'),
      findsOneWidget,
    );

    // Build exact English answer using word-bank chips
    for (final word in items.first.wordBank) {
      await tester.tap(find.widgetWithText(ActionChip, word));
      await tester.pump();
    }
    await tester.tap(find.text('Check Translation'));
    await tester.pumpAndSettle();
    expect(
      find.text('Great translation! · சரியான மொழிபெயர்ப்பு!'),
      findsOneWidget,
    );
    expect(find.text('Exact: 1'), findsOneWidget);

    // Advance to sentence 2 and submit a close/partial translation
    await tester.tap(find.text('Next Sentence'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'I drink');
    await tester.pump();
    await tester.tap(find.text('Check Translation'));
    await tester.pumpAndSettle();
    expect(find.text('Almost there! · மிக அருகில்!'), findsOneWidget);
    expect(find.text('water'), findsWidgets);
    expect(find.text('Try Again'), findsOneWidget);

    // Complete activity -> View Summary
    await tester.tap(find.text('View Summary'));
    await tester.pumpAndSettle();
    expect(find.text('Practice Complete · பயிற்சி முடிந்தது'), findsOneWidget);
    expect(find.text('Practice Again'), findsOneWidget);

    pronunciation.dispose();
  });

  testWidgets(
      'QuizResultScreen displays score, correct/incorrect counts, feedback, and answer filters',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final samples = DictionaryEntry.samples;
    var retaken = false;
    final result = QuizResult(
      quizTitle: 'தமிழ் → EN Quiz',
      isEnglishToTamil: false,
      bestStreak: 2,
      previousBestScore: 1,
      answers: <QuizAnswerRecord>[
        QuizAnswerRecord(
          entry: samples[0],
          selectedOption: samples[0],
          isCorrect: true,
        ),
        QuizAnswerRecord(
          entry: samples[1],
          selectedOption: samples[1],
          isCorrect: true,
        ),
        QuizAnswerRecord(
          entry: samples[2],
          selectedOption: samples[3],
          isCorrect: false,
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: QuizResultScreen(
          result: result,
          onRetake: () => retaken = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Quiz Results · வினாடி வினா முடிவுகள்'), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);
    expect(find.text('2 / 3'), findsOneWidget);
    expect(find.text('New Best!'), findsOneWidget);
    expect(find.text('Correct'), findsOneWidget);
    expect(find.text('Incorrect'), findsOneWidget);
    expect(find.text('Performance Feedback'), findsOneWidget);
    expect(find.text('Good Progress! · நன்று!'), findsOneWidget);

    // Filter to Incorrect answers only
    await tester.tap(find.widgetWithText(ChoiceChip, 'Incorrect (1)'));
    await tester.pumpAndSettle();
    expect(find.text('ஒளி'), findsOneWidget);
    expect(find.text('Your answer: Wisdom'), findsOneWidget);
    expect(find.text('Correct answer: Light'), findsOneWidget);
    expect(find.text('அமைதி'), findsNothing);

    // Filter to Correct answers only
    await tester.tap(find.widgetWithText(ChoiceChip, 'Correct (2)'));
    await tester.pumpAndSettle();
    expect(find.text('அமைதி'), findsOneWidget);
    expect(find.text('பாலம்'), findsOneWidget);
    expect(find.text('ஒளி'), findsNothing);

    // Tap Retake Quiz
    await tester.tap(find.text('Retake Quiz'));
    await tester.pumpAndSettle();
    expect(retaken, isTrue);
  });

  testWidgets(
      'ProgressDashboardScreen displays learned words, quizzes, accuracy, and 7-day activity',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = LearningController();
    await controller.initialize();
    await controller.recordSearch('Light');
    await controller.toggleLearned('wisdom');
    await controller.recordQuizScore(
      englishToTamil: false,
      score: 4,
      totalQuestions: 5,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProgressDashboardScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Learning Progress · கற்றல் முன்னேற்றம்'),
      findsOneWidget,
    );
    expect(find.text('Words Learned'), findsOneWidget);
    expect(find.text('Quizzes Done'), findsOneWidget);
    expect(find.text('Quiz Accuracy'), findsOneWidget);
    expect(find.text('Active Today'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('4 / 5'), findsOneWidget);
    expect(find.text('Daily Learning Activity'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Mastery by Level'), findsOneWidget);
    expect(find.text('Beginner'), findsOneWidget);
    expect(find.text('Intermediate'), findsOneWidget);
    expect(find.text('Advanced'), findsOneWidget);
    expect(find.text('Quiz Performance'), findsOneWidget);
    expect(find.text('Best தமிழ் → EN Score'), findsOneWidget);

    controller.dispose();
  });

  testWidgets(
      'LearningHistoryScreen filters words, translations, and activities and revisits words',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = LearningController();
    await controller.initialize();
    await controller.toggleLearned('serenity');
    await controller.recordSearch('பாலம்');
    await controller.recordCompletedActivity(
      type: LearningActivityType.wordMatch,
      title: 'Tamil ↔ English Match',
      subtitle: 'Matched 5 pairs (100%)',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: LearningHistoryScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Learning History · கற்றல் வரலாறு'), findsOneWidget);
    expect(find.text('Serenity'), findsOneWidget);
    expect(find.text('பாலம்'), findsOneWidget);
    expect(find.text('Tamil ↔ English Match'), findsOneWidget);

    // Filter to Activities only
    await tester.tap(find.widgetWithText(ChoiceChip, 'Activities (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Tamil ↔ English Match'), findsOneWidget);
    expect(find.text('Serenity'), findsNothing);

    // Filter to Words only and revisit Serenity -> opens WordDetailScreen
    await tester.tap(find.widgetWithText(ChoiceChip, 'Words (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Serenity'), findsOneWidget);
    await tester.tap(find.text('Serenity'));
    await tester.pumpAndSettle();
    expect(find.text('Word Details · சொல் விவரம்'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();

    // Clear learning history via confirmation dialog
    await tester.tap(find.byTooltip('Clear learning history'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Clear All'));
    await tester.pumpAndSettle();
    expect(find.text('No learning history yet'), findsOneWidget);

    controller.dispose();
  });

  testWidgets(
      'DailyChallengeScreen shows 3 daily words with examples and tracks completion',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = LearningController();
    await controller.initialize();
    final fakeEngine = _WidgetFakePronunciationEngine();
    final pronunciation = PronunciationController(engine: fakeEngine);
    final words = controller.dailyChallenge.words;

    await tester.pumpWidget(
      MaterialApp(
        home: DailyChallengeScreen(
          controller: controller,
          pronunciationController: pronunciation,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Daily Challenge · தினசரி சவால்'), findsOneWidget);
    expect(find.text('0 of 3 words completed (0%)'), findsOneWidget);
    for (final word in words) {
      expect(find.text(word.english), findsOneWidget);
      expect(find.text('“${word.exampleEn}”'), findsOneWidget);
    }

    // Complete all 3 daily words
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Mark Complete').first);
      await tester.pumpAndSettle();
    }

    expect(
      find.text('Challenge Complete! · இன்றைய சவால் முடிந்தது!'),
      findsOneWidget,
    );
    expect(find.text('3 of 3 words completed (100%)'), findsOneWidget);
    expect(find.text('Streak: 1d'), findsOneWidget);
    expect(find.text('Completed'), findsNWidgets(3));

    pronunciation.dispose();
    controller.dispose();
  });

  testWidgets(
      'AchievementsScreen displays streak, XP rank, milestones, and badge filters',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = LearningController();
    await controller.initialize();
    await controller.recordQuizScore(
      englishToTamil: false,
      score: 4,
      totalQuestions: 5,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AchievementsScreen(controller: controller),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Streaks & Badges · சாதனைகள்'), findsOneWidget);
    expect(find.text('1-Day Streak'), findsOneWidget);
    expect(find.text('Streak Milestones'), findsOneWidget);
    expect(find.text('Achievements & Badges'), findsOneWidget);
    expect(find.text('First Step'), findsOneWidget);
    expect(find.text('Quiz Starter'), findsOneWidget);
    expect(find.text('Sharp Mind'), findsOneWidget);

    // Filter to Unlocked badges only
    await tester.tap(find.widgetWithText(ChoiceChip, 'Unlocked (3)'));
    await tester.pumpAndSettle();
    expect(find.text('First Step'), findsOneWidget);
    expect(find.text('Streak Master'), findsNothing);

    // Filter to Locked badges only
    await tester.tap(find.widgetWithText(ChoiceChip, 'Locked (5)'));
    await tester.pumpAndSettle();
    expect(find.text('Streak Master'), findsOneWidget);
    expect(find.text('First Step'), findsNothing);

    controller.dispose();
  });

  testWidgets(
      'ProfileScreen displays personal info, learning statistics, and unlocked achievements',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final controller = LearningController();
    await controller.initialize();
    await controller.recordQuizScore(
      englishToTamil: false,
      score: 4,
      totalQuestions: 5,
    );

    final session = AuthSession(
      user: AuthUser(
        id: 'u1',
        name: 'Hasini',
        email: 'hasini@translia.app',
        createdAt: DateTime(2026, 12, 31),
      ),
      token: 'tok',
      signedInAt: DateTime(2026, 12, 31),
      expiresAt: DateTime(2027, 1, 7),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProfileScreen(
          learningController: controller,
          session: session,
          onLogout: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Personal info
    expect(find.text('Personal Information'), findsOneWidget);
    expect(find.text('Hasini'), findsWidgets);
    expect(find.text('hasini@translia.app'), findsWidgets);
    expect(find.text('Dec 31, 2026'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);

    // Learning statistics
    expect(find.text('Learning Statistics'), findsOneWidget);
    expect(find.text('Learned'), findsOneWidget);
    expect(find.text('Quizzes'), findsOneWidget);
    expect(find.text('Accuracy'), findsOneWidget);
    expect(find.text('80%'), findsOneWidget);
    expect(find.text('Daily Learning Goal'), findsOneWidget);

    // Achievements preview & link
    expect(find.text('Achievements'), findsOneWidget);
    expect(find.text('First Step'), findsOneWidget);
    expect(find.text('Quiz Starter'), findsOneWidget);
    expect(find.text('Sharp Mind'), findsOneWidget);

    await tester.tap(find.text('View All'));
    await tester.pumpAndSettle();
    expect(find.text('Streaks & Badges · சாதனைகள்'), findsOneWidget);

    controller.dispose();
  });

  testWidgets(
      'SettingsScreen updates theme, language, notifications, sound, and resets local data',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 3200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final settings = AppSettingsController();
    await settings.initialize();
    final learning = LearningController();
    await learning.initialize();
    await learning.recordSearch('Serenity');
    await learning.recordQuizScore(
      englishToTamil: false,
      score: 4,
      totalQuestions: 5,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SettingsScreen(
          settingsController: settings,
          learningController: learning,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Settings · அமைப்புகள்'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Language Preferences'), findsOneWidget);
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Sound & Audio Controls'), findsOneWidget);
    expect(find.text('Local Data & Persistence'), findsOneWidget);

    // Switch theme to Dark & language to தமிழ்
    await tester.tap(find.widgetWithText(ChoiceChip, 'Dark'));
    await tester.pumpAndSettle();
    expect(settings.themeMode, ThemeMode.dark);

    await tester.tap(find.widgetWithText(ChoiceChip, 'தமிழ்'));
    await tester.pumpAndSettle();
    expect(settings.appLanguage.name, 'tamil');

    // Switch lookup direction
    await tester.tap(find.widgetWithText(ChoiceChip, 'TA → EN'));
    await tester.pumpAndSettle();
    expect(learning.direction, LanguageDirection.tamilToEnglish);

    // Toggle notifications & sound switches
    await tester.tap(find.text('Daily Vocabulary Reminders'));
    await tester.pumpAndSettle();
    expect(settings.dailyReminders, isFalse);

    await tester.tap(find.text('Sound Effects'));
    await tester.pumpAndSettle();
    expect(settings.soundEffects, isFalse);

    await tester.tap(find.text('Auto-Pronounce Words'));
    await tester.pumpAndSettle();
    expect(settings.autoPronounce, isTrue);

    // Verify local persistence summary and reset confirmation
    expect(find.text('Bookmarks Saved'), findsOneWidget);
    expect(find.text('Learning History'), findsOneWidget);
    expect(find.text('Learning Progress'), findsOneWidget);

    await tester.tap(find.text('Reset Learning Data'));
    await tester.pumpAndSettle();
    expect(find.text('Reset learning data?'), findsOneWidget);
    await tester.tap(find.text('Reset Data'));
    await tester.pumpAndSettle();

    expect(learning.bookmarkedEntries, isEmpty);
    expect(learning.learningHistory, isEmpty);
    expect(learning.stats.completedQuizzes, 0);

    settings.dispose();
    learning.dispose();
  });

  testWidgets('Theme toggle switches between light and dark modes',
      (tester) async {
    await tester.pumpWidget(
      const TransliaApp(
        initialThemeMode: ThemeMode.light,
        showSplash: false,
        showOnboarding: false,
        showLogin: false,
      ),
    );
    await tester.pump();

    expect(find.byTooltip('Switch to dark mode'), findsOneWidget);
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Switch to light mode'), findsOneWidget);
  });
}
