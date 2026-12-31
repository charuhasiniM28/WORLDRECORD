# Translia

> **Platform:** Android & Web (Flutter)  
> **Package Name:** `translia` (`com.example.translia`)  
> **Version:** `1.0.0+1`  
> **Status:** Release-Ready (`v1.0.0+1` APK built & verified — 74/74 tests passing)

---

## Description

Translia is a complete, offline-first bilingual **Tamil–English dictionary and vocabulary learning app** built with Flutter and Material 3.  
This repository includes the custom `TransliaLogo` emblem, animated `SplashScreen`, 3-slide `OnboardingScreen`, offline salted SHA-256 authentication (`AuthService` / `AuthController`, `LoginScreen`, `RegisterScreen`, guest mode), 5-tab `MainShell` (**Home**, **Dictionary**, **Practice**, **Saved**, **Profile**), dedicated **`EnglishToTamilSearchScreen`** & **`TamilToEnglishSearchScreen`**, **`WordDetailScreen`** (bilingual translations, meanings, pronunciations, parts of speech, synonyms & 72 example sentences across 36 balanced words), **`flutter_tts` Play/Pause audio pronunciation** (synced with Settings speech speed), **7 vocabulary categories**, **3 proficiency levels**, **3D flip `BilingualFlashcard`**, **`TamilEnglishQuiz` & `EnglishTamilQuiz`** with **`QuizResultScreen`**, **`FillInBlanksActivity`**, **`WordMatchingActivity`**, **`SentenceTranslationActivity`**, **Recent Searches**, **Bookmarks & Saved Words**, **Daily Challenge**, **Progress Dashboard**, **Learning History**, **Streaks & Achievements (8 badges + XP ranks)**, **User Profile**, and **Settings** with full local data persistence.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter `3.50.4`, Dart `3.14.4` |
| **UI & Design** | Material 3 (`material_ui`, light & dark `ThemeData`, `ThemeExtension`) |
| **Typography & Fonts** | `google_fonts` (`Plus Jakarta Sans` for English, `Noto Sans Tamil` for Tamil) |
| **Audio Pronunciation (TTS)** | `flutter_tts` (`en-US` & `ta-IN` playback with play/pause/stop controls) |
| **Local Storage & Auth** | `shared_preferences`, `crypto` (salted SHA-256 hashing) |
| **App Icons** | `flutter_launcher_icons` (optional, via `assets/icon.png`) |
| **Testing & Quality** | `flutter_test`, `flutter analyze`, `flutter_lints` |
| **Version Control** | Git, GitHub (`commit-progression-changelog-builder` workflow) |

---

## Design System

All design tokens live in `Source-Code/lib/theme/` (barrel export: `theme.dart`), and reusable components live in `Source-Code/lib/widgets/` (barrel export: `widgets.dart`).

### Color Palette (`lib/theme/app_colors.dart`)

| Token | Light | Dark | Usage |
|---|---|---|---|
| **Primary (Indigo)** | `#4338CA` | `#A5B4FC` | Primary actions, active highlights, links |
| **Secondary (Teal)** | `#0D9488` | `#5EEAD4` | Secondary accents, Tamil badges, flow states |
| **Tertiary (Amber)** | `#D97706` | `#FCD34D` | Highlights, warm accents |
| **Background** | `#F6F7FB` | `#0B1120` | App scaffold canvas |
| **Surface** | `#FFFFFF` | `#131C31` | Cards, navigation bar, sheets |
| **Success** | `#15803D` | `#4ADE80` | Confirmations & valid states |
| **Warning** | `#B45309` | `#FBBF24` | Cautions & notices |
| **Error** | `#DC2626` | `#F87171` | Destructive actions & validation errors |
| **Info** | `#0284C7` | `#38BDF8` | Informational hints |

Custom semantic tokens (`success`, `warning`, `info`, `cardBorder`, `mutedText`, `heroGradient`) are exposed via the `TransliaColors` `ThemeExtension` and accessed with `context.transliaColors`.

### Typography — English & Tamil (`lib/theme/app_typography.dart`)

- **English:** `Plus Jakarta Sans` (with fallback to `Noto Sans Tamil`, `sans-serif`).
- **Tamil:** `Noto Sans Tamil` (with fallback to `Plus Jakarta Sans`, `sans-serif`) and generous line heights (`1.4–1.55`) to prevent clipping of Tamil vowel signs (`ி`, `ீ`, `ு`, `ூ`, `ை`).
- Helpers: `AppTypography.english(...)`, `AppTypography.tamil(...)`, and `AppTypography.textTheme(...)`.
- **Offline font bundling:** `Source-Code/assets/fonts/` is created and registered in `pubspec.yaml`. At runtime, `google_fonts` loads fonts over the network and falls back to system fonts when offline (or in tests where `GoogleFonts.config.allowRuntimeFetching = false`). To bundle fonts strictly offline, place the `.ttf` files for `Plus Jakarta Sans` and `Noto Sans Tamil` inside `Source-Code/assets/fonts/`.

### Spacing, Radii & Sizing (`lib/theme/app_spacing.dart`)

- **4-pt / 8-pt spacing scale:** `xxs = 4`, `xs = 8`, `sm = 12`, `md = 16`, `lg = 20`, `xl = 24`, `xxl = 32`, `xxxl = 48`.
- **Border radii:** `radiusXs = 8`, `radiusSm = 12`, `radiusMd = 16`, `radiusLg = 20`, `radiusXl = 24`, `radiusPill = 999`.
- **Button heights:** `small = 40`, `medium = 48`, `large = 54`.
- **Max content width:** `720` (responsive layout on web/tablets).

### Reusable Components (`lib/widgets/`)

- **`WordDetailSheet` (`showWordDetailSheet`)** — Shared modal bottom sheet displaying English/Tamil meanings, pronunciation, category & part-of-speech badges, bilingual examples, save, and mark-learned toggles.
- **`OnboardingIllustration`** — Custom vector dictionary illustrations for Lookup (`EN ↔ TA` search card), Pronunciation (waveform + example sentence card), and Offline Bookmarks (saved words + offline-ready badge).
- **`TransliaLogo`** — Crisp vector-drawn emblem pairing English **`A`** and Tamil **`அ`** tiles linked by a subtle bridge arc, supporting both gradient (`onGradient: true`) and light-surface (`onGradient: false`) modes.
- **`TransliaButton`** — Variants: `primary`, `secondary`, `outlined`, `ghost`, `destructive`; sizes: `small`, `medium`, `large`; supports leading icons, `isLoading` spinner, and `fullWidth`.
- **`TransliaCard`** — Variants: `outlined`, `filled`, `elevated`, `gradient`; consistent padding, border radius, and optional `onTap` ripple.
- **`LanguageBadge`** — Compact bilingual pill tags with English (`EN`) and Tamil (`TA`) typography presets.
- **`SectionHeader`** — Consistent title, optional subtitle, and trailing widget layout.

---

## Splash Screen & Branding

- **Entry Flow (`lib/screens/splash_screen.dart`):** On launch, `TransliaApp` opens the full-screen gradient `SplashScreen` using the `TransliaColors.heroGradient` palette with soft ambient orbs.
- **Logo & Bilingual Branding:** Displays the `TransliaLogo` (`A` ↔ `அ`) inside a gently pulsing translucent halo alongside the **Translia** wordmark, `English ↔ தமிழ்` badges, and bilingual taglines.
- **Smooth Animations & Loading Bar:** Choreographed entrance animation (logo scale + fade, wordmark slide-up + fade, footer fade-in) paired with a gliding gradient pill loading indicator and `"Loading Translia · தயாராகிறது..."` status label.
- **Seamless Transition:** After `2.4 s` (configurable via `splashDuration`), `SplashScreen` fades smoothly into `OnboardingScreen` (first launch) or `HomeScreen` (returning users) using a `PageRouteBuilder` fade + subtle scale transition (`450 ms`, `Curves.easeOutCubic`).

---

## Onboarding Screens

First-launch users are guided through a 3-slide bilingual Tamil–English dictionary introduction (`lib/screens/onboarding_screen.dart`), backed by `OnboardingItem` (`lib/models/onboarding_item.dart`) and persisted with `PreferencesService` (`lib/services/preferences_service.dart`):

1. **Instant Tamil–English Lookup (`விரைவான தமிழ்–ஆங்கிலத் தேடல்`)** — Mock bilingual search bar (`Light` ↔ `ஒளி`) and dictionary result card illustration.
2. **Examples & Pronunciation (`உச்சரிப்பு & எடுத்துக்காட்டுகள்`)** — Word card (`வணக்கம்`), `CustomPainter` audio waveform, and bilingual example sentence preview.
3. **Bookmarks & Offline Access (`சேமிப்பு & ஆஃப்லைன் அணுகல்`)** — Saved word cards (`Bridge · பாலம்`, `Serenity · அமைதி`) and offline-ready pill badge.

**Navigation Controls:** Swipeable `PageView`, animated dot indicators, **`Skip · தவிர்`**, **`Back`**, **`Next · அடுத்து`**, and **`Get Started · தொடங்கு`** (marks onboarding complete in `shared_preferences`). Returning users can also replay onboarding anytime via the book icon in the `HomeScreen` app bar.

---

## Login Screen

The bilingual login screen (`lib/screens/login_screen.dart`) follows the onboarding flow (or opens directly after splash for returning users) and can also be revisited from the `HomeScreen` app bar sign-in icon:

- **Email & Password Fields:** Keyboard-friendly `TextFormField` inputs with autofill hints, leading icons, and **`Done`** submit handling inside a scroll-safe `TransliaCard`.
- **Password Visibility Toggle:** Trailing eye icon button switching obscured/visible text with accessible **`Show password`** / **`Hide password`** tooltips.
- **Input Validation (`lib/utils/validators.dart`):** Trims email whitespace, validates email format with regex, checks non-empty password and minimum 6-character length, and enables live re-validation after the first submit attempt.
- **Actions & Scope:** Includes **`Sign In · உள்நுழை`** (with loading indicator & inline error banner), **`Create Account`** link to registration, **`Continue as Guest`**, **`Forgot password?`** notice, and light/dark theme toggle.

---

## Registration Screen

Accessible from `LoginScreen` via **`Create Account`**, the bilingual registration screen (`lib/screens/register_screen.dart`) lets new users register an offline account:

- **Form Fields:** Full name, email address, password, and confirm password inside a scroll-safe `TransliaCard` with autofill hints and leading icons.
- **Validation (`lib/utils/validators.dart`):**
  - `Validators.name` — non-empty, trimmed, minimum 2 characters.
  - `Validators.email` — non-empty, trimmed, valid email format.
  - `Validators.password` — non-empty, minimum 6 characters (re-validates confirm password live after first submit).
  - `Validators.confirmPassword` — non-empty and exact match with password.
- **Visibility Toggles & Feedback:** Independent show/hide toggles for both password fields, inline duplicate-email error banner, **`Create Account · பதிவு செய்`** submit button with loading state, **`Already have an account? Sign In`** link back to login, and light/dark theme toggle.

---

## Authentication & Session Management

Translia implements offline-first local authentication and session management (no remote backend required yet):

- **Models (`lib/models/auth_user.dart`):** `AuthUser` (id, name, email, initials, createdAt), `AuthSession` (user, token, signedInAt, expiresAt, isGuest, expiry check), and `AuthException`.
- **Service (`lib/services/auth_service.dart`):** Stores registered accounts (`translia_auth_users`) and active session (`translia_auth_session`) in `shared_preferences`. Hashes passwords with a per-user random salt and **SHA-256** (`package:crypto`). Supports:
  - `register(...)` — rejects duplicate emails (case-insensitive) and starts a 7-day session.
  - `login(...)` — verifies salted SHA-256 hash and creates a fresh session.
  - `continueAsGuest()` — starts a local guest session (`isGuest: true`).
  - `restoreSession()` — restores valid saved sessions on launch and auto-clears expired/corrupted ones.
  - `logout()` — clears only the active session while keeping registered accounts intact.
- **State (`lib/providers/auth_controller.dart`):** `AuthController` (`ChangeNotifier`) drives startup restoration, login, registration, guest mode, logout, and error state across `TransliaApp`, `LoginScreen`, `RegisterScreen`, and `HomeScreen` (greeting status badge, user initials avatar, and **`Logout`** / **`Sign In`** actions).

---

## Home Dashboard

The main dashboard (`lib/screens/home_screen.dart`), powered by `DictionaryEntry` (`lib/models/dictionary_entry.dart`), `LearningStats` (`lib/models/learning_stats.dart`), and `LearningController` (`lib/providers/learning_controller.dart`):

- **Personalized Bilingual Greeting:** Time-aware English and Tamil greeting (`Good morning` / `காலை வணக்கம்`, `Good afternoon` / `மதிய வணக்கம்`, `Good evening` / `மாலை வணக்கம்`) with the active user's first name, avatar initials, and `Active` / `Guest` badge.
- **Instant Bilingual Search Bar:** Live filtering across 36 curated English–Tamil words (nouns, verbs, adjectives, greeting, topic, and level vocabulary), pronunciations, meanings, and categories, with clear button and search count tracking.
- **Recent Searches (`சமீபத்திய தேடல்கள்`):** Unified quick-access list of previously searched Tamil and English words directly below the search bar (when idle), with direction badges, matched translation previews, per-item remove, and `Clear All`.
- **Language Options Toggle:** Interactive **`EN → TA` (`English → Tamil`)** and **`TA → EN` (`தமிழ் → English`)** selector persisted via `shared_preferences`, dynamically updating search hints and primary/secondary script hierarchy.
- **Word of the Day (`இன்றைய சொல்`) & Daily Challenge:** Gradient hero card rotating deterministically by date, followed by the **`DailyChallengeCard`** previewing 3 fresh words with examples, live `X / 3` progress, and streak badge.
- **Learning Statistics & Dashboard:** Daily goal progress bar (`X / 10 words learned`), 2×2 metric grid tracking **Words Learned**, **Day Streak**, **Saved Words**, and **Searches Today**, plus a **`Dashboard`** button opening the full **`ProgressDashboardScreen`**.
- **Vocabulary Levels (`சொல் நிலைகள்`):** Bilingual **Beginner (`தொடக்க நிலை`)**, **Intermediate (`இடைநிலை`)**, and **Advanced (`மேம்பட்ட நிலை`)** cards with descriptions, learned progress bars, and navigation to `LevelWordsScreen`.
- **Vocabulary Categories (`சொல் வகைகள்`):** Responsive topic grid featuring **Daily Life**, **Education**, **Travel**, **Business**, **Food**, **Technology**, and **Communication** with word counts, learned progress, and navigation to `CategoryWordsScreen`.
- **Explore Words & Detailed View:** Quick word tiles open the full bilingual `WordDetailScreen` with English/Tamil translations, meanings, pronunciations, parts of speech, synonyms, example sentences, copy, save, and mark-learned actions.

---

## Bottom Navigation (`lib/screens/main_shell.dart`)

`MainShell` hosts five persistent sections inside an `IndexedStack` backed by a Material 3 `NavigationBar`:

| Tab | Screen | Highlights |
|---|---|---|
| **Home** | `HomeScreen` | Greeting, live search, language direction toggle, Word of the Day, learning stats |
| **Dictionary** | `DictionaryScreen` | Full bilingual catalog, search bar, direction chip (`EN → TA` / `TA → EN`), **level filter chips** (`All Levels`, `Beginner`, `Intermediate`, `Advanced`), category filter chips, and dedicated **`EN → Tamil`** & **`TA → EN`** search shortcuts |
| **Practice** | `PracticeScreen` | **3D flip `BilingualFlashcard`**, bilingual **Quick Quiz**, **`FillInBlanksActivity`**, **`WordMatchingActivity`**, and **`SentenceTranslationActivity`** (translate simple Tamil sentences to English with keyword feedback) |
| **Saved** | `SavedScreen` | Revisit banner with **`Review`** flashcard/quiz launch, live `NavigationBar` count badge, Tamil/English search, review-status & level filters, **Sort (`Default` / `A–Z` / `Category`)**, audio pronunciation, swipe/tap remove with **Undo**, **Clear All** dialog, and empty-state link to Dictionary |
| **Profile** | `ProfileScreen` | Gradient identity & XP rank card, **Personal Information** (name, email, member since, preferred direction), **Learning Statistics** (6 metrics + daily goal bar), **Achievements** unlocked badge chips, quick links to Dashboard/Badges/History, preferences, and `Logout` / `Sign In` |

---

## English → Tamil Dictionary Search

A dedicated screen (`lib/screens/english_to_tamil_search_screen.dart`), accessible from both **`HomeScreen`** (**`EN → Tamil`**) and **`DictionaryScreen`** (**`EN → Tamil`** chip):

- **English Word & Keyword Search:** Enter an English word (e.g., `Serenity`, `Bridge`, `Light`) or a definition/category keyword via `DictionaryEntry.matchesEnglishQuery(...)` to look up its Tamil meaning.
- **Quick Suggestions & Recent History:** Tap-ready English suggestion chips plus persisted recent searches (`translia_recent_english_searches` in `shared_preferences`, case-insensitively deduplicated) with **`Clear`** support.
- **Rich Tamil Meaning Cards:** Shows the English word, pronunciation, Tamil translation (`Noto Sans Tamil`) & Tamil definition, part-of-speech & category badges, bilingual example sentences, **Bookmark**, and **`Mark Learned`** controls. Tapping opens the full `WordDetailScreen`.
- **No-Match State:** Honest offline fallback message suggesting quick sample English words when a term isn't found in the starter dataset.

---

## Tamil → English Dictionary Search

A dedicated screen (`lib/screens/tamil_to_english_search_screen.dart`), accessible from both **`HomeScreen`** (**`Tamil → EN`**) and **`DictionaryScreen`** (**`TA → EN`** chip):

- **Tamil Unicode & Phonetic Search:** Enter Tamil script (e.g., `அமைதி`, `ஒளி`, `பாலம்`) or phonetic/Tanglish spelling (e.g., `nanri`, `oli`, `paalam`) via `DictionaryEntry.matchesTamilQuery(...)`.
- **Quick Suggestions & Recent History:** Tap-ready Tamil suggestion chips plus persisted recent searches (`translia_recent_tamil_searches` in `shared_preferences`) with **`Clear`** support.
- **Rich English Meaning Cards:** Shows the Tamil word, pronunciation, English translation & definition, part-of-speech & category badges, bilingual example sentences, **Bookmark**, and **`Mark Learned`** controls. Tapping opens the full `WordDetailScreen`.
- **No-Match State:** Honest offline fallback message suggesting quick sample Tamil words when a term isn't found in the starter dataset.

---

## Detailed Word Screen

A full bilingual word detail view (`lib/screens/word_detail_screen.dart`), opened whenever a user taps a word across **`HomeScreen`**, **`DictionaryScreen`**, **`SavedScreen`**, **`EnglishToTamilSearchScreen`**, or **`TamilToEnglishSearchScreen`**:

- **Translations Hero Card:** Category and bilingual part-of-speech badges, prominent English word & Tamil translation (`Noto Sans Tamil`), and learned status pill.
- **Meanings (`Meanings · பொருள்கள்`):** Clear English and Tamil definitions side by side in a structured card.
- **Pronunciation (`Pronunciation · உச்சரிப்பு`):** Separate English phonetic guide (`pronunciationEn`, e.g., `/sə-ˈren-ə-ti/`) and Tamil transliteration (`pronunciation`, e.g., `/a-mai-dhi/`) cards with **Play / Pause / Resume / Stop** audio controls (`flutter_tts`).
- **Part of Speech (`Part of Speech · சொல் வகை`):** Grammatical classification displayed in both English (e.g., `Noun`) and Tamil (`partOfSpeechTa`, e.g., `பெயர்ச்சொல்`).
- **Synonyms (`Synonyms · இணைச்சொற்கள்`):** Grouped English (`synonymsEn`) and Tamil (`synonymsTa`) synonym chips for all 20 curated words.
- **Examples & Actions:** Multiple numbered `UsageExample` cards pairing clear English sentences and Tamil translations with context badges (`Nature`, `Conversation`, `Workplace`, `Travel`, etc.) and optional usage notes, app bar **Copy** (clipboard + snackbar confirmation) and **Bookmark** toggles, plus **`Mark Learned`** / **`Learned`** and **`Save`** / **`Saved`** controls synced live with `LearningController`.
- `WordDetailSheet` remains available for quick bottom-sheet previews and now supports an optional **`View Full Details`** action.

---

## Bilingual Vocabulary & Example Sentences

Translia's offline starter dictionary (`lib/models/dictionary_entry.dart`) now includes **36 curated English–Tamil vocabulary words** across nouns, verbs, adjectives, a greeting, 7 everyday topics, and 3 proficiency levels, each backed by `UsageExample` pairs (2 per word, **72 clear bilingual examples**):

| Part of Speech | Sample Words |
|---|---|
| **Nouns (`பெயர்ச்சொல்`)** | `Serenity · அமைதி`, `Bridge · பாலம்`, `Light · ஒளி`, `Wisdom · அறிவு`, `Gratitude · நன்றி`, `Courage · துணிவு`, `Horizon · அடிவானம்`, `Harmony · இணக்கம்`, `Curiosity · ஆர்வம்`, `Kindness · கருணை`, `Journey · பயணம்`, `Resilience · மனவுறுதி` |
| **Verbs (`வினைச்சொல்`)** | `Learn · கற்றுக்கொள்`, `Speak · பேசு`, `Listen · செவிமடு`, `Help · உதவு` |
| **Adjectives (`பெயரடை`)** | `Bright · பிரகாசமான`, `Gentle · மென்மையான`, `Honest · நேர்மையான` |
| **Greeting (`வாழ்த்துச்சொல்`)** | `Hello · வணக்கம்` |

Each `UsageExample` stores a **context label**, **English sentence**, **clear Tamil translation**, and optional **usage note**, displayed in full on `WordDetailScreen` and previewed on revealed flashcards in `PracticeScreen`.

---

## Vocabulary Categories

A responsive bilingual topic grid (`lib/widgets/vocabulary_categories_section.dart`) on **`HomeScreen`** powered by `VocabularyCategory` (`lib/models/vocabulary_category.dart`), opening `CategoryWordsScreen` (`lib/screens/category_words_screen.dart`) with a learned progress bar, in-category filter, Play/Pause pronunciation, and bookmark controls:

| Topic | தமிழ் | Sample Words |
|---|---|---|
| **Daily Life** | `தினசரி வாழ்க்கை` | `Morning · காலை`, `Home · வீடு` |
| **Education** | `கல்வி` | `Teacher · ஆசிரியர்`, `Book · புத்தகம்` |
| **Travel** | `பயணம்` | `Ticket · பயணச்சீட்டு`, `Station · நிலையம்` |
| **Business** | `வணிகம்` | `Meeting · கூட்டம்`, `Profit · இலாபம்` |
| **Food** | `உணவு` | `Meal · உணவு`, `Water · தண்ணீர்` |
| **Technology** | `தொழில்நுட்பம்` | `Computer · கணினி`, `Internet · இணையம்` |
| **Communication** | `தொடர்பு` | `Message · செய்தி`, `Question · கேள்வி` |

All 7 topics also appear automatically as filter chips in **`DictionaryScreen`**.

---

## Recent Searches

A unified persisted history section (`lib/widgets/recent_searches_section.dart`) on **`HomeScreen`** powered by `RecentSearchItem` (`lib/models/recent_search.dart`) and `LearningController`:

- **Combined Tamil & English History:** Captures lookups from the Home search bar (auto-detecting Tamil Unicode `[\u0B80-\u0BFF]` to tag direction), `EnglishToTamilSearchScreen`, and `TamilToEnglishSearchScreen` under `translia_recent_searches_history` (up to 10 most recent, case-insensitively deduplicated).
- **Instant Quick Access:** Displays each searched term with its `EN → TA` / `TA → EN` direction badge and matched translation preview. Tapping an exact match opens **`WordDetailScreen`** directly; partial queries open the matching directional search screen pre-filled with the term.
- **Manage History:** Includes a subtle empty state, per-item **`×`** removal, and a **`Clear All`** action.

---

## Bookmarks & Saved Words

Full offline favorites management backed by `LearningController` (`translia_bookmarked_words` in `shared_preferences`) and **`SavedScreen`** (`lib/screens/saved_screen.dart`):

- **Save & Remove Everywhere:** Toggle bookmarks from `HomeScreen`, `DictionaryScreen`, `WordDetailScreen`, `EnglishToTamilSearchScreen`, `TamilToEnglishSearchScreen`, `CategoryWordsScreen`, and `LevelWordsScreen` using `toggleBookmark`, `addBookmark`, `removeBookmark`, and `clearBookmarks`.
- **Quick Entry & Live Badge:** Jump straight to `SavedScreen` from the **Saved** tab (with a live Material 3 count `Badge`), the **`Saved Words`** stat card on `HomeScreen`, or the **`Saved`** metric card on `ProfileScreen`.
- **Search, Filter & Sort:** Search saved vocabulary in **English or Tamil**, filter by **review status** (`All`, `To Review`, `Learned`) and **level** (`All`, `Beginner`, `Intermediate`, `Advanced`), and sort by **`Default`**, **`A–Z`**, or **`Category`**, with a one-tap **`Reset Filters`** action when nothing matches.
- **Revisit & Manage:** Displays a **`Revisit Favorites · மீள்பார்வை`** progress banner with a **`Review`** button that launches `PracticeScreen` scoped to your saved words (while sourcing quiz distractors from the full catalog), **Play/Pause** pronunciation buttons, swipe/tap removal with an **`Undo`** snackbar, and a **`Clear All`** confirmation dialog.
- **Empty State:** Friendly prompt with a **`Browse Dictionary`** button when no words are saved.

---

## Bilingual 3D Flip Flashcards

A reusable **`BilingualFlashcard`** widget (`lib/widgets/bilingual_flashcard.dart`) hosted inside **`PracticeScreen`** (`lib/screens/practice_screen.dart`):

- **Smooth 3D Y-Axis Flip Animation:** Uses `AnimationController` (`420 ms`, `Curves.easeInOutCubic`) with perspective `Matrix4.rotationY` and counter-rotation on the back face so text is never mirrored.
- **Tamil Front → English Meaning Back (Default):** Front displays the **Tamil word** (`Noto Sans Tamil`), transliteration, category/level badges, **Play/Pause** audio button, and flip cue. Back reveals the **English word**, part of speech, clear **English meaning**, bilingual **Example · எடுத்துக்காட்டு**, and English audio button.
- **Side Swap & Navigation:** Includes a **`தமிழ் → EN` / `EN → தமிழ்`** chip to swap the starting side, **`Reveal Meaning` / `Hide Meaning`**, **`Mark Learned` / `Learned`**, **`Previous`**, and **`Next Card`** controls (stopping audio automatically when advancing).

---

## Tamil → English Multiple-Choice Quiz

A dedicated **`TamilEnglishQuiz`** widget (`lib/widgets/tamil_english_quiz.dart`) hosted under the **`Quick Quiz`** tab in **`PracticeScreen`** (and reused for Saved Words review):

- **Tamil Word Prompt + Audio:** Displays the Tamil word (`Noto Sans Tamil`), phonetic transliteration, level badge, and an inline **Play/Pause** Tamil pronunciation button.
- **Four Varied Options (`A`–`D`):** Rotates 3 distinct distractors from the full dictionary catalog per question and moves the correct English answer across `A`, `B`, `C`, and `D`.
- **Instant Answer Feedback:** Highlights the correct option in green (`check_circle_rounded`) and any wrong selection in red (`cancel_rounded`), immediately showing an animated banner (`Correct! · சரியான பதில்!` or `Not quite · தவறான பதில்` + `Correct answer: ...`) along with the English definition.
- **Score, Streak & Results Summary:** Tracks live score, answer streak (`Streak: N` when ≥ 2), question progress bar, and finishes with a **`Quiz Complete · வினாடி வினா முடிந்தது`** summary card (Score, Accuracy %, Best Streak) and **`Restart Quiz`**.

---

## English → Tamil Translation Quiz

A dedicated **`EnglishTamilQuiz`** widget (`lib/widgets/english_tamil_quiz.dart`, powered by the shared `QuizDirection.englishToTamil` engine) available right inside **`PracticeScreen → Quick Quiz`** via the **`தமிழ் → EN` / `EN → தமிழ்`** toggle:

- **English Question + Audio:** Displays the English word, IPA phonetic pronunciation, `EN → தமிழ்` & level badges, and an inline **Play/Pause** English audio button.
- **Four Tamil Options (`A`–`D`):** Rotates 3 distinct Tamil distractors from the catalog and moves the correct Tamil translation across `A`–`D`.
- **Instant Answer Feedback & Score Tracking:** Highlights correct/wrong selections immediately with the Tamil meaning, tracks live **`Score: X / Y`**, **`Streak: N`**, and **persisted best scores** per quiz direction (`translia_best_quiz_ta_en` and `translia_best_quiz_en_ta` in `shared_preferences`), finishing with a results summary and **`Restart Quiz`**.

---

## Fill-in-the-Blanks Translation Activity

An interactive **`FillInBlanksActivity`** widget (`lib/widgets/fill_in_blanks_activity.dart`) backed by **`FillBlankItem`** (`lib/models/fill_blank_item.dart`) inside the **`Fill Blanks`** tab of **`PracticeScreen`**:

- **10 Bilingual Sentence Challenges:** Spans Daily Life, Greetings, Food, Education, Travel, Business, Technology, Communication, Character, and Everyday contexts with exact English and Tamil blanks (`_____`).
- **Both Translation Directions (`EN → தமிழ்` / `தமிழ் → EN`):** Displays a full reference sentence in the known language and asks the learner to fill the missing word in the translated sentence.
- **Word Bank + Typing + Hints:** Tap one of 4 word-bank chips **or** type the missing word and tap **`Check`**, toggle **`Hint`** for a clue + phonetic pronunciation, and play audio for the target word.
- **Instant Feedback & Summary:** Fills the blank in place (green/red), shows the full translated sentence on every answer, tracks live score & streak, and concludes with **`Activity Complete · பயிற்சி முடிந்தது`** and **`Practice Again`**.

---

## Tamil → English Word Matching

An interactive **`WordMatchingActivity`** widget (`lib/widgets/word_matching_activity.dart`) inside the **`Match`** tab of **`PracticeScreen`**:

- **Two-Column Matching Board:** Displays **Tamil words** (`தமிழ் சொற்கள்`, with transliteration and **Play/Pause** Tamil audio) on the left and shuffled **English meanings** (word + short definition cue) on the right.
- **Tap-to-Connect & Curved Connectors:** Tap either side first and connect it to its matching partner. Each correct pair draws a smooth color-coded Bézier connector line (`CustomPainter`) directly between the matched cards.
- **Instant Feedback & Rounds:** Wrong pairs highlight briefly in red (`Not a match — try again! · மீண்டும் முயற்சிக்கவும்`) while remaining retryable. Tracks live **`Matched`**, **`Attempts`**, and **`Streak`**, finishing each round with **`All Pairs Matched! · அனைத்தும் இணைக்கப்பட்டது!`** (Accuracy %, Attempts, Best Streak), **`Play Again`**, and **`Next Round`** cycling through the 36-word catalog.

---

## Sentence Translation Practice

An interactive **`SentenceTranslationActivity`** widget (`lib/widgets/sentence_translation_activity.dart`) backed by **`SentenceTranslationItem`** (`lib/models/sentence_translation_item.dart`) inside the **`Translate`** tab of **`PracticeScreen`**:

- **10 Simple Everyday Tamil Sentences:** Spans Greetings, Food, Education, Travel, Daily Life, Communication, Business, and Technology with Tamil audio pronunciation and a toggleable Tanglish guide (`Show Pronunciation`).
- **Word Bank + Free Typing:** Tap word-bank chips to assemble a translation or type freely in English.
- **Constructive Graded Feedback:** `evaluate()` normalizes case/punctuation and grades answers as **Exact** (`Great translation! · சரியான மொழிபெயர்ப்பு!`), **Close** (`Almost there! · மிக அருகில்!`, listing missing keywords), or **Needs Work** (`Keep trying! · மீண்டும் கவனியுங்கள்`), always showing the reference English translation, English audio playback, grammar note, and **`Try Again`** when not exact.
- **Progress & Summary:** Tracks exact matches, streaks, and concludes with **`Practice Complete · பயிற்சி முடிந்தது`** and **`Practice Again`**.

---

## Quiz Result Screen

A dedicated **`QuizResultScreen`** (`lib/screens/quiz_result_screen.dart`), backed by **`QuizResult`** and **`QuizAnswerRecord`** (`lib/models/quiz_result.dart`), opened via **`View Detailed Results`** after completing either the Tamil → English or English → Tamil quiz:

- **Score Hero & Accuracy Ring:** Circular accuracy indicator (`XX%`), total score (`score / total`), **`Best Score`** badge (plus **`New Best!`** indicator), and tiered bilingual performance headline (`Outstanding!`, `Great Job!`, `Good Progress!`, or `Keep Practicing!`).
- **Outcome Breakdown Cards:** Displays exact counts for **Correct**, **Incorrect**, and **Best Streak** side by side.
- **Performance Feedback:** Tailored study guidance and direction-specific tip inside a dedicated feedback card.
- **Filterable Answer Review:** Switch between **`All`**, **`Correct`**, and **`Incorrect`** answers; missed items show both **`Your answer`** and **`Correct answer`** with the meaning.
- **Actions:** **`Retake Quiz`** (returns and restarts cleanly) and **`Done`**.

---

## Learning Progress Dashboard

A dedicated **`ProgressDashboardScreen`** (`lib/screens/progress_dashboard_screen.dart`), accessible from both **`HomeScreen`** (**`Dashboard`** button) and **`ProfileScreen`** (**`Learning Progress Dashboard`** row):

- **Mastery Hero Card:** Circular vocabulary mastery ring (`wordsLearned / 36`), streak days, and saved favorites count.
- **Key Metrics Grid:** Displays **Words Learned**, **Quizzes Done**, overall **Quiz Accuracy %**, and **Active Today** count.
- **7-Day Daily Learning Activity Chart:** Proportional vertical bar chart tracking daily activity (`translia_daily_activity_map`, rolling 30-day history) automatically updated on searches, learned words, and completed quizzes, with **Today** highlighted.
- **Mastery by Level & Quiz Performance:** Progress bars for **Beginner**, **Intermediate**, and **Advanced**, plus persisted **`Correct / Total Answers`**, **`Best தமிழ் → EN Score`**, **`Best EN → தமிழ் Score`**, and a **`View Learning History`** button.

---

## Learning History Screen

A dedicated chronological timeline (`lib/screens/learning_history_screen.dart`), backed by **`LearningHistoryEntry`** and **`LearningActivityType`** (`lib/models/learning_history_entry.dart`), accessible from **`ProgressDashboardScreen`** (**`View Learning History`**) and **`ProfileScreen`** (**`Learning History`**):

- **Automatic Activity Logging:** Persists up to 50 recent entries under `translia_learning_history_log` whenever you study/learn a word, run a Tamil or English translation lookup, complete a quiz, or finish a **`Word Match`** round.
- **Summary Counts, Search & Filters:** Shows counts for **Words**, **Translations**, and **Activities**, live search across Tamil/English titles and activity types, and **`All` / `Words` / `Translations` / `Activities`** filter chips.
- **One-Tap Revisit:** Tapping a studied word or matching lookup opens **`WordDetailScreen`** directly; partial translation lookups reopen the matching directional search screen pre-filled with your query.
- **Manage History:** Supports per-item **`×`** removal and a **`Clear All`** confirmation dialog (keeping bookmarks and aggregate dashboard totals intact).

---

## Daily Vocabulary Challenge

A daily 3-word Tamil–English learning challenge powered by **`DailyChallenge`** (`lib/models/daily_challenge.dart`), previewed via **`DailyChallengeCard`** (`lib/widgets/daily_challenge_card.dart`) on **`HomeScreen`**, and completed inside **`DailyChallengeScreen`** (`lib/screens/daily_challenge_screen.dart`):

- **Fresh Daily Trio:** Deterministically selects 3 distinct words per calendar date so each day brings new bilingual vocabulary with pronunciations, meanings, and example sentences.
- **Audio & Example Sentences:** Every word card includes English & Tamil **Play/Pause** audio buttons, bilingual definitions, an **`Example · எடுத்துக்காட்டு`** sentence box, and a **`Details`** button opening `WordDetailScreen`.
- **Completion & Streak Tracking:** Persists daily progress (`translia_daily_challenge_date`, `translia_daily_challenge_done_ids`) and challenge streak (`translia_daily_challenge_streak`, `translia_daily_challenge_last_complete`), auto-resets each new day, marks completed words as learned, and logs completion to **`LearningHistoryScreen`** and **`ProgressDashboardScreen`**.

---

## Learning Streak & Achievements System

A gamified consistency and rewards system (`lib/models/achievement.dart` & `lib/screens/achievements_screen.dart`), accessible from **`HomeScreen`** (tapping the **`Day Streak`** tile), **`ProgressDashboardScreen`** (**`Streaks & Badges`**), and **`ProfileScreen`** (**`Streaks & Achievements`**):

- **Consecutive-Day Streak Tracking:** Tracks `translia_last_active_date` and `translia_streak_days` so active days advance your streak automatically (and reset cleanly if a day is missed).
- **XP & Learner Ranks:** Earn XP from learned words, completed quizzes, daily challenges, and unlocked badges to advance across 5 bilingual ranks: **Newcomer (`புதியவர்`)** → **Explorer (`ஆய்வாளர்`)** → **Apprentice (`பயிலுநர்`)** → **Scholar (`அறிஞர்`)** → **Master (`மேதை`)**.
- **Streak Milestones:** Visual rewards strip for **1d Starter**, **3d Consistent** (`Flame Crown`), and **7d Champion** (`Gold Halo`).
- **8 Unlockable Badges & Filterable View:** Switch between **`All`**, **`Unlocked`**, and **`Locked`**:

| Badge | தமிழ் | Tier | Goal | Reward |
|---|---|---|---|---|
| **First Step** | `முதல் அடி` | Bronze | Learn 1 word | `+25 XP · Starter Seal` |
| **Word Explorer** | `சொல் ஆய்வாளர்` | Silver | Learn 5 words | `+75 XP · Explorer Emblem` |
| **Vocab Scholar** | `சொல் அறிஞர்` | Gold | Learn 15 words | `+150 XP · Scholar Crest` |
| **Word Collector** | `சொல் சேகரிப்பாளர்` | Bronze | Bookmark 3 words | `+25 XP · Bookmark Ribbon` |
| **Quiz Starter** | `வினாடி வினா தொடக்கம்` | Bronze | Complete 1 quiz | `+30 XP · Quiz Star` |
| **Sharp Mind** | `கூர்மை அறிவு` | Gold | 80%+ quiz accuracy | `+120 XP · Precision Medal` |
| **Daily Champion** | `தினசரி வெற்றியாளர்` | Silver | Complete a Daily Challenge | `+100 XP · Daily Trophy` |
| **Streak Master** | `தொடர் முயற்சியாளர்` | Platinum | 3-day learning streak | `+250 XP · Flame Crown` |

---

## User Profile Screen

An upgraded **`ProfileScreen`** (`lib/screens/profile_screen.dart`) bringing personal details, learning statistics, and achievements together in one view:

- **Hero Identity & Rank Card:** Avatar initials with halo ring, name, account status badge (`Active` / `Guest` / `Offline`), email, bilingual learner rank, XP badge, progress bar to the next rank, and unlocked badge ratio.
- **Personal Information (`தனிப்பட்ட தகவல்`):** Full name, email/guest status, formatted **`Member Since`** date, and preferred lookup direction.
- **Learning Statistics (`கற்றல் புள்ளிவிவரங்கள்`):** 6 live metrics (**Learned**, **Saved**, **Streak**, **Quizzes**, **Accuracy**, **Today**) with quick taps into Saved and Streaks, daily goal progress bar, and a **`Dashboard`** shortcut.
- **Achievements Preview (`சாதனைகள்`):** Tier-colored chips for every unlocked badge plus **`View All`** opening `AchievementsScreen`, alongside **Settings**, **Preferences**, **Learning History**, **Dark Mode**, and **`Logout` / `Sign In`**.

---

## Settings & Local Data Persistence

A full **`SettingsScreen`** (`lib/screens/settings_screen.dart`), powered by **`AppSettingsController`** (`lib/providers/settings_controller.dart`) and **`PreferencesService`** (`lib/services/preferences_service.dart`), accessible from **`ProfileScreen`** (AppBar gear icon or **`Settings`** row):

- **Appearance (`தோற்றம்`):** Choose **`Light`**, **`Dark`**, or **`System`** theme mode (persisted and applied immediately across the entire app).
- **Language Preferences (`மொழி விருப்பங்கள்`):** Choose **App Display Language** (`Bilingual`, `English`, `தமிழ்`) and **Default Lookup Direction** (`EN → TA`, `TA → EN`).
- **Notifications (`அறிவிப்புகள்`):** Toggle **Daily Vocabulary Reminders**, pick custom **Reminder Time** (`showTimePicker`), and configure **Quiz & Challenge Alerts** and **Streak Protection Alerts**.
- **Sound & Audio Controls (`ஒலி அமைப்புகள்`):** Toggle **Sound Effects**, **Auto-Pronounce Words**, and adjust **Speech Speed** (`0.25x`–`0.85x` slider).
- **Local Data Persistence (`உள்ளூர் தரவு`):** Live summary showing saved **Bookmarks**, **Learning History**, and **Learning Progress**, plus a **`Reset Learning Data`** button with confirmation dialog (preserves app settings).

| Data Domain | `shared_preferences` Keys |
|---|---|
| **Bookmarks** | `translia_bookmarked_words` |
| **Search & Learning History** | `translia_recent_english_searches`, `translia_recent_tamil_searches`, `translia_recent_searches_history`, `translia_learning_history_log` |
| **Progress & Streaks** | `translia_learned_words`, `translia_searches_today`, `translia_streak_days`, `translia_last_active_date`, `translia_daily_activity_map`, `translia_quizzes_completed`, `translia_quiz_correct_total`, `translia_quiz_questions_total`, `translia_best_quiz_ta_en`, `translia_best_quiz_en_ta`, `translia_daily_challenge_*` |
| **App Settings** | `translia_theme_mode`, `translia_app_language`, `translia_daily_reminders`, `translia_reminder_time`, `translia_quiz_alerts`, `translia_streak_alerts`, `translia_sound_effects`, `translia_auto_pronounce`, `translia_speech_rate` |

---

## Vocabulary Levels (Beginner, Intermediate & Advanced)

Bilingual proficiency tiers (`lib/models/vocabulary_level.dart`) surfaced in **`VocabularyLevelsSection`** (`lib/widgets/vocabulary_levels_section.dart`) on **`HomeScreen`**, filtered in **`DictionaryScreen`**, badged on **`WordDetailScreen`**, and browsed via **`LevelWordsScreen`** (`lib/screens/level_words_screen.dart`):

| Level | தமிழ் | Count | Sample Words |
|---|---|---|---|
| **Beginner** | `தொடக்க நிலை` | 12 | `Hello · வணக்கம்`, `Morning · காலை`, `Home · வீடு`, `Meal · உணவு`, `Water · தண்ணீர்`, `Book · புத்தகம்` |
| **Intermediate** | `இடைநிலை` | 12 | `Ticket · பயணச்சீட்டு`, `Station · நிலையம்`, `Meeting · கூட்டம்`, `Computer · கணினி`, `Internet · இணையம்`, `Message · செய்தி` |
| **Advanced** | `மேம்பட்ட நிலை` | 12 | `Serenity · அமைதி`, `Wisdom · அறிவு`, `Resilience · மனவுறுதி`, `Profit · இலாபம்`, `Eloquence · சொல்லாட்சி`, `Perseverance · விடாமுயற்சி` |

---

## Audio Pronunciation (English & Tamil)

Translia provides spoken pronunciation for both **English (`en-US`)** and **Tamil (`ta-IN`)** words powered by `flutter_tts`:

- **Service & Controller (`lib/services/pronunciation_service.dart`):**
  - `PronunciationLanguage` (`english` / `tamil`) with locale mapping (`en-US` / `ta-IN`).
  - `PronunciationEngine` abstraction with `FlutterTtsPronunciationEngine` for Android & Web (making unit/widget tests deterministic without platform channels).
  - `PronunciationController` (`ChangeNotifier`) managing **`idle`**, **`playing`**, and **`paused`** states, single active utterance switching, resume-from-pause replay (reliable across Android & Web), stop reset, and friendly inline error feedback when a voice isn't installed.
- **Reusable Controls (`lib/widgets/pronunciation_control.dart`):**
  - `PronunciationIconButton` — compact Play/Pause icon button with accessible tooltips (`Play / Pause / Resume <language> pronunciation`).
  - `PronunciationCard` — phonetic card displaying live `Playing...` / `Paused` status, **`Play` / `Pause` / `Resume`** tonal button, and **`Stop`** button.
- **Where It Appears:** **`WordDetailScreen`** (hero card inline buttons + dedicated English & Tamil pronunciation cards), **`PracticeScreen`** flashcards, **`EnglishToTamilSearchScreen`**, and **`TamilToEnglishSearchScreen`** result cards.
- **Android TTS Discovery:** `android/app/src/main/AndroidManifest.xml` declares `<action android:name="android.intent.action.TTS_SERVICE" />` inside `<queries>` for Android 11+ TTS engine visibility.

> **Device Voice Note:** Tamil (`ta-IN`) pronunciation depends on the device/browser having a Tamil TTS voice installed. If unavailable, Translia handles it gracefully and displays a dismissible audio notice instead of crashing.

---

## Project Structure

```text
.
├── Source-Code/                    # Flutter application root (run flutter commands here)
│   ├── android/                    # Android platform config (com.example.translia)
│   ├── assets/                     # Bundled app assets (registered in pubspec.yaml)
│   │   ├── fonts/                  # Optional offline font files (.ttf)
│   │   ├── icons/                  # App icons & SVG/PNG glyphs
│   │   └── images/                 # App images & illustrations
│   ├── lib/
│   │   ├── core/                   # Shared constants & core configuration
│   │   ├── models/                 # Data models
│   │   │   ├── achievement.dart    # Badges, tiers, XP & rank evaluation
│   │   │   ├── auth_user.dart      # AuthUser, AuthSession & AuthException
│   │   │   ├── daily_challenge.dart # Daily 3-word challenge selector & state
│   │   │   ├── dictionary_entry.dart # DictionaryEntry & LanguageDirection
│   │   │   ├── fill_blank_item.dart# Bilingual fill-in-the-blank sentences
│   │   │   ├── learning_history_entry.dart # Studied words, lookups & activities log
│   │   │   ├── learning_stats.dart # Daily goal & learning metrics model
│   │   │   ├── onboarding_item.dart# Bilingual onboarding slide model & content
│   │   │   ├── quiz_result.dart    # QuizAnswerRecord, QuizResult & feedback tiers
│   │   │   ├── recent_search.dart  # Persisted Tamil/English recent search item
│   │   │   ├── sentence_translation_item.dart # Tamil → English sentences & evaluator
│   │   │   ├── vocabulary_category.dart # 7 everyday bilingual topic definitions
│   │   │   └── vocabulary_level.dart # Beginner, Intermediate & Advanced levels
│   │   ├── providers/              # State management / providers
│   │   │   ├── auth_controller.dart# Session ChangeNotifier controller
│   │   │   ├── learning_controller.dart # Dashboard search, daily word & stats state
│   │   │   └── settings_controller.dart # Theme, language, notification & audio state
│   │   ├── routes/                 # App navigation & route definitions
│   │   ├── screens/                # Feature screens
│   │   │   ├── achievements_screen.dart # Streaks, XP rank, milestones & badges
│   │   │   ├── category_words_screen.dart # Words browser for a selected topic
│   │   │   ├── daily_challenge_screen.dart # Daily 3-word vocabulary challenge
│   │   │   ├── dictionary_screen.dart # Searchable catalog with category filters
│   │   │   ├── english_to_tamil_search_screen.dart # Dedicated English → Tamil search
│   │   │   ├── home_screen.dart    # Greeting, search, daily word & stats dashboard
│   │   │   ├── learning_history_screen.dart # Chronological history & revisit log
│   │   │   ├── level_words_screen.dart # Words browser for a proficiency level
│   │   │   ├── login_screen.dart   # Email/password login with auth feedback
│   │   │   ├── main_shell.dart     # 5-tab Material 3 bottom navigation shell
│   │   │   ├── onboarding_screen.dart # 3-slide bilingual onboarding flow
│   │   │   ├── practice_screen.dart# Flashcards, quiz, blanks, match & translate
│   │   │   ├── profile_screen.dart # Profile, preferences & logout/sign-in
│   │   │   ├── progress_dashboard_screen.dart # Mastery, accuracy & 7-day activity
│   │   │   ├── quiz_result_screen.dart # Quiz score, breakdown & answer review
│   │   │   ├── register_screen.dart# Registration with confirm-password validation
│   │   │   ├── saved_screen.dart   # Bookmarked words list & empty state
│   │   │   ├── settings_screen.dart# Theme, language, notifications & sound settings
│   │   │   ├── splash_screen.dart  # Animated branded splash screen
│   │   │   ├── tamil_to_english_search_screen.dart # Dedicated Tamil → English search
│   │   │   └── word_detail_screen.dart # Full bilingual word detail view
│   │   ├── services/               # Business logic, storage & external services
│   │   │   ├── auth_service.dart   # Local auth & SHA-256 session service
│   │   │   ├── preferences_service.dart # Local onboarding state persistence
│   │   │   └── pronunciation_service.dart # English & Tamil TTS play/pause service
│   │   ├── theme/                  # Design system tokens & ThemeData
│   │   │   ├── app_colors.dart     # Brand, neutral, semantic colors & gradients
│   │   │   ├── app_spacing.dart    # Spacing, gap, radius, and size tokens
│   │   │   ├── app_theme.dart      # Material 3 light & dark ThemeData
│   │   │   ├── app_typography.dart # English & Tamil typography scale
│   │   │   └── theme.dart          # Barrel export
│   │   ├── utils/                  # Utility & helper functions
│   │   │   └── validators.dart     # Name, email, password & confirm validators
│   │   ├── widgets/                # Reusable design system widgets
│   │   │   ├── bilingual_flashcard.dart # 3D Y-axis flip Tamil ↔ English flashcard
│   │   │   ├── daily_challenge_card.dart # Home teaser card for daily challenge
│   │   │   ├── english_tamil_quiz.dart # 4-option English → Tamil MCQ quiz
│   │   │   ├── fill_in_blanks_activity.dart # Bilingual sentence blank activity
│   │   │   ├── language_badge.dart # EN / TA pill badge
│   │   │   ├── onboarding_illustration.dart # Vector dictionary feature illustrations
│   │   │   ├── pronunciation_control.dart # Play/Pause/Stop pronunciation widgets
│   │   │   ├── recent_searches_section.dart # Unified Tamil/English recent history
│   │   │   ├── section_header.dart # Section title & subtitle header
│   │   │   ├── sentence_translation_activity.dart # Tamil → English sentence practice
│   │   │   ├── tamil_english_quiz.dart # 4-option Tamil → English MCQ quiz
│   │   │   ├── translia_button.dart# Reusable button variants & sizes
│   │   │   ├── translia_card.dart  # Reusable card variants
│   │   │   ├── translia_logo.dart  # Vector A ↔ அ brand logo emblem
│   │   │   ├── vocabulary_categories_section.dart # 7-topic bilingual category grid
│   │   │   ├── vocabulary_levels_section.dart # Beginner/Intermediate/Advanced cards
│   │   │   ├── word_detail_sheet.dart # Shared bilingual word detail modal
│   │   │   ├── word_matching_activity.dart # Tamil ↔ English pair matching game
│   │   │   └── widgets.dart        # Barrel export
│   │   ├── app.dart                # Root TransliaApp (splash, onboarding, login, theme)
│   │   └── main.dart               # Application entry point
│   ├── test/
│   │   ├── auth_service_test.dart  # Unit tests for AuthService & AuthController
│   │   ├── learning_controller_test.dart # Unit tests for dictionary & stats state
│   │   ├── pronunciation_controller_test.dart # Unit tests for TTS play/pause/stop
│   │   ├── responsiveness_test.dart # 360×780 overflow tests across all screens
│   │   ├── settings_controller_test.dart # Unit tests for persisted app settings
│   │   ├── validators_test.dart    # Unit tests for form validators
│   │   └── widget_test.dart        # Widget tests (splash, onboarding, auth, dashboard)
│   ├── web/                        # Web platform config & manifest
│   └── pubspec.yaml                # Dependencies & registered asset paths
├── apk/                            # Compiled release APK (`translia-1.0.0.apk`, 52.3 MB)
├── assets/
│   └── screenshots/                # Documentation screenshots for README & changelog
├── .agents/                        # Commit progression changelog builder skill
├── setup/                          # Setup scripts & repository workflow docs
├── CHANGELOG.md                    # Two-commit progression log & release history
└── README.md                       # Project overview & design system documentation
```

---

## Getting Started (How to Run)

### Prerequisites
- Flutter SDK (`3.50.4` stable or compatible)
- Android Studio / Android SDK & JDK (for Android builds)
- Chrome (for quick web preview)
- Git

### Run Locally
```bash
# 1. Clone the repository
git clone https://github.com/charuhasiniM28/WORLDRECORD.git
cd WORLDRECORD

# 2. Install Flutter dependencies
cd Source-Code
flutter pub get

# 3. Run on Chrome or a connected Android device/emulator
flutter run -d chrome --web-port=8080
flutter run
```

### Build Release APK
```bash
cd Source-Code
flutter build apk --release
```
Copy the generated APK from `Source-Code/build/app/outputs/flutter-apk/app-release.apk` into `apk/translia-1.0.0.apk`.

---

## Testing & Verification

| Check | Command | Result |
|---|---|---|
| Static Analysis | `flutter analyze` | PASS — `No issues found!` |
| Unit, Widget & Responsiveness Tests | `flutter test` | PASS — `All tests passed!` (74 tests, including `360×780` phone layout checks across every tab, Practice mode & secondary screen) |
| Release Build | `flutter build apk --release` | PASS — `apk/translia-1.0.0.apk` (`52.3 MB`, `54,833,846 bytes`, Material icons tree-shaken by 99.0%) |
| Screenshots | `assets/screenshots/` | `01-app-shell.png` present; additional feature screenshots optional |

### Release Review Notes (v1.0.0+1)

- **Audio Speech Speed Sync:** `AppSettingsController` now syncs the user's persisted `speechRate` slider (`0.25x`–`0.85x`) directly into `PronunciationController.defaultSpeechRate` across all pronunciation buttons.
- **Data Reset Fix:** `LearningController.resetAllLearningData()` persists empty bookmark/learned lists (`[]`) so starter defaults do not reappear on app restart after a user resets local data.
- **Narrow-Phone (`360×780`) Responsiveness Fixes:** Converted tight header/badge `Row`s to `Wrap` layouts in `CategoryWordsScreen`, `PracticeScreen`, `FillInBlanksActivity`, and `SentenceTranslationActivity` — verified zero overflow exceptions across all 5 tabs, 5 practice modes, and 11 secondary screens.
- **Release Signing:** Currently signed with Flutter's debug keystore in `android/app/build.gradle.kts` so `flutter build apk --release` installs cleanly for evaluation. Configure a production keystore before publishing to Google Play.
- **Upstream Plugin Warning:** `flutter_tts 4.2.5` emits a non-blocking Gradle notice about Built-in Kotlin migration in future Flutter versions; the release APK compiles cleanly.

---

## App Icon (Optional)

To set a custom Android app icon:
1. Add a square PNG image at `assets/icon.png` (recommended `1024×1024`).
2. Run inside `Source-Code/`:
   ```bash
   flutter pub get
   dart run flutter_launcher_icons
   ```
3. Rebuild the app/APK.

---

## Changelog

Every milestone is tracked using a two-commit progression workflow.  
View the full history in [CHANGELOG.md](CHANGELOG.md).
