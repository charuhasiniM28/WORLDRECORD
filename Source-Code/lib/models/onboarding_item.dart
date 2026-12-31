/// Types of vector dictionary illustrations shown on onboarding slides.
enum OnboardingIllustrationType {
  lookup,
  pronunciation,
  bookmarks,
}

/// Data describing a single bilingual onboarding slide for Translia.
class OnboardingItem {
  const OnboardingItem({
    required this.badgeEn,
    required this.badgeTa,
    required this.titleEn,
    required this.titleTa,
    required this.descriptionEn,
    required this.descriptionTa,
    required this.illustration,
  });

  final String badgeEn;
  final String badgeTa;
  final String titleEn;
  final String titleTa;
  final String descriptionEn;
  final String descriptionTa;
  final OnboardingIllustrationType illustration;

  static const List<OnboardingItem> pages = <OnboardingItem>[
    OnboardingItem(
      badgeEn: 'Dictionary',
      badgeTa: 'அகராதி',
      titleEn: 'Instant Tamil–English Lookup',
      titleTa: 'விரைவான தமிழ்–ஆங்கிலத் தேடல்',
      descriptionEn:
          'Search words in English or Tamil to get clear meanings, parts of speech, and natural translations in seconds.',
      descriptionTa:
          'ஆங்கிலம் அல்லது தமிழ் சொற்களுக்கான தெளிவான பொருள் மற்றும் மொழிபெயர்ப்பை நொடிகளில் பெறுங்கள்.',
      illustration: OnboardingIllustrationType.lookup,
    ),
    OnboardingItem(
      badgeEn: 'Pronunciation',
      badgeTa: 'உச்சரிப்பு',
      titleEn: 'Examples & Pronunciation',
      titleTa: 'உச்சரிப்பு & எடுத்துக்காட்டுகள்',
      descriptionEn:
          'Learn how every word sounds with phonetic hints and practical bilingual example sentences for everyday use.',
      descriptionTa:
          'ஒவ்வொரு சொல்லின் உச்சரிப்பையும் அன்றாட எடுத்துக்காட்டு வாக்கியங்களுடன் எளிதாகக் கற்றுக்கொள்ளுங்கள்.',
      illustration: OnboardingIllustrationType.pronunciation,
    ),
    OnboardingItem(
      badgeEn: 'Offline Ready',
      badgeTa: 'ஆஃப்லைன்',
      titleEn: 'Bookmarks & Offline Access',
      titleTa: 'சேமிப்பு & ஆஃப்லைன் அணுகல்',
      descriptionEn:
          'Save favorite words, revisit recent searches, and explore your personal Tamil–English dictionary anytime without internet.',
      descriptionTa:
          'பிடித்த சொற்களைச் சேமித்து, இணையம் இல்லாமலும் எப்போதும் உங்கள் அகராதியைப் பயன்படுத்துங்கள்.',
      illustration: OnboardingIllustrationType.bookmarks,
    ),
  ];
}
