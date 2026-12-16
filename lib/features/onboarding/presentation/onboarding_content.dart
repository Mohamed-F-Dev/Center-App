import '../../../../core/constants/app_constants.dart';

/// Arabic content and illustration for each onboarding page.
class OnboardingContent {
  const OnboardingContent({
    required this.title,
    required this.subtitle,
    required this.imageAsset,
  });

  final String title;
  final String subtitle;
  final String imageAsset;

  static const List<OnboardingContent> pages = <OnboardingContent>[
    OnboardingContent(
      title: 'مرحباً بك في دفتر',
      subtitle: 'مساحة واحدة لإدارة الطلاب والمجموعات والحصص بسهولة.',
      imageAsset: AppConstants.onboardingStudentsAsset,
    ),
    OnboardingContent(
      title: 'حضور ومتابعة بلا مجهود',
      subtitle: 'سجّل الحضور وتابع أداء الطلاب والمدرسين لحظة بلحظة.',
      imageAsset: AppConstants.onboardingScheduleAsset,
    ),
    OnboardingContent(
      title: 'مدفوعات وتقارير واضحة',
      subtitle: 'تابع التحصيل الشهري واعرف أرقام سنترك من نظرة واحدة.',
      imageAsset: AppConstants.onboardingManagementAsset,
    ),
  ];
}
