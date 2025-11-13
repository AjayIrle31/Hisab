class AppConstants {
  // App Information
  static const String appName = 'Hisaab';
  static const String appSubtitle = 'Daily Ledger & Tracker';
  static const String appVersion = '1.0.0';

  // Hive Box Names
  static const String sheetsBox = 'sheets_box';
  static const String userBox = 'user_box';
  static const String settingsBox = 'settings_box';

  // Firestore Collections
  static const String usersCollection = 'users';
  static const String sheetsCollection = 'sheets';
  static const String entriesCollection = 'entries';

  // Firebase Storage Paths
  static const String receiptImagesPath = 'receipt_images';

  // Preferences Keys
  static const String languageKey = 'language';
  static const String themeKey = 'theme';
  static const String firstTimeKey = 'first_time';

  // Default Values
  static const String defaultLanguage = 'en';
  static const String dateColumnName = 'Date';

  // Sync Settings
  static const Duration syncInterval = Duration(minutes: 5);
  static const int maxRetryAttempts = 3;

  // Image Settings
  static const int imageQuality = 80;
  static const double maxImageWidth = 1920;
  static const double maxImageHeight = 1920;

  // Table Settings
  static const int minColumns = 2;
  static const int maxColumns = 10;
  static const int defaultColumns = 4;

  // Supported Languages
  static const List<String> supportedLanguages = [
    'en', // English
    'hi', // Hindi
    'mr', // Marathi
    'ta', // Tamil
    'te', // Telugu
    'bn', // Bengali
  ];

  static const Map<String, String> languageNames = {
    'en': 'English',
    'hi': 'हिन्दी',
    'mr': 'मराठी',
    'ta': 'தமிழ்',
    'te': 'తెలుగు',
    'bn': 'বাংলা',
  };

  // PDF Settings
  static const String pdfAuthor = 'Hisaab App';
  static const String pdfCreator = 'Hisaab Daily Ledger';

  // Phone Verification
  static const int otpLength = 6;
  static const Duration otpTimeout = Duration(seconds: 60);
  static const Duration autoRetrievalTimeout = Duration(seconds: 60);
}
