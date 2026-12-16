/// Arabic-only UI copy shared across the app.
///
/// Copy follows the wording already used in the Daftar website so the product
/// keeps one consistent voice.
class AppStrings {
  AppStrings._();

  // Splash
  static const String splashPreparing = 'جارٍ تجهيز مساحة العمل...';
  static const String splashReady = 'أهلاً بك في دفتر';
  static const String splashRetrying = 'جارٍ إعادة المحاولة...';
  static const String splashErrorTitle = 'تعذر بدء التشغيل';
  static const String splashAudience = 'المدرسون • الطلاب وأولياء الأمور';

  // Onboarding
  static const String onboardingSkip = 'تخطي';
  static const String onboardingNext = 'التالي';
  static const String onboardingStart = 'ابدأ الآن';

  // Actions
  static const String retry = 'إعادة المحاولة';
  static const String backToStart = 'العودة إلى البداية';
  static const String restartSplash = 'إعادة تشغيل شاشة البداية';

  // General
  static const String versionLabel = 'الإصدار';
  static const String copyright = '© 2026 دفتر — جميع الحقوق محفوظة';
  static const String unknownRouteTitle = 'الصفحة غير موجودة';
  static const String unknownRouteMessage =
      'تعذر الوصول إلى الصفحة المطلوبة. تأكد من الرابط أو ابدأ من جديد.';
  static const String offlineMessage = 'لا يوجد اتصال بالإنترنت حالياً';
  static const String onlineMessage = 'متصل بالإنترنت';

  // Home placeholder
  static const String homeBadge = 'الرئيسية';
  static const String homeWelcome = 'مرحباً بك في دفتر';
  static const String homeSubtitle =
      'تم تجهيز التطبيق بنجاح. باقي أقسام السنتر ستُضاف تباعاً.';
}
