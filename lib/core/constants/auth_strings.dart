/// Arabic UI copy for the mobile authentication feature (teacher + parent/student).
class AuthStrings {
  AuthStrings._();

  // Brand / login screen
  static const String appName = 'دفتر';
  static const String appTagline = 'منصة إدارة السنترات التعليمية';
  static const String loginTitle = 'تسجيل الدخول';
  static const String loginSubtitle =
      'اختر نوع الحساب ثم أدخل بياناتك للوصول إلى مساحة العمل.';
  static const String accountTypeLabel = 'نوع الحساب';
  static const String teacherRole = 'المدرس';
  static const String studentRole = 'ولي الأمر / الطالب';
  static const String teacherRoleHint =
      'سجّل الدخول ببريدك الإلكتروني وكلمة المرور الخاصة بحساب المدرس.';
  static const String studentRoleHint =
      'استخدم بريد الدخول الذي حصلت عليه من السنتر، وكلمة المرور هي رقم ولي الأمر.';
  static const String emailLabel = 'البريد الإلكتروني';
  static const String studentEmailLabel = 'بريد الدخول';
  static const String emailHint = 'example@domain.com';
  static const String studentEmailHint = 'st-xxxx@academy.com';
  static const String passwordLabel = 'كلمة المرور';
  static const String passwordHint = 'أدخل كلمة المرور';
  static const String showPassword = 'إظهار كلمة المرور';
  static const String hidePassword = 'إخفاء كلمة المرور';
  static const String loginAction = 'تسجيل الدخول';
  static const String signingIn = 'جارٍ تسجيل الدخول...';
  static const String loginSuccess = 'تم تسجيل الدخول بنجاح';
  static const String forgotPassword = 'نسيت كلمة المرور؟';
  static const String noAccountTitle = 'ليس لديك حساب؟';
  static const String noAccountNote =
      'تُنشأ حسابات المدرسين والطلاب بواسطة إدارة السنتر.';

  // Forgot password sheet
  static const String resetTitle = 'استعادة كلمة المرور';
  static const String resetDescription =
      'أدخل بريدك الإلكتروني وسنرسل لك رابطاً لإعادة تعيين كلمة المرور.';
  static const String sendResetLink = 'إرسال رابط الاستعادة';
  static const String sendingReset = 'جارٍ الإرسال...';
  static const String resetSent =
      'تم إرسال رابط إعادة تعيين كلمة المرور. تحقق من بريدك الإلكتروني.';
  static const String close = 'إغلاق';

  // Validation
  static const String emailRequired = 'البريد الإلكتروني مطلوب';
  static const String passwordRequired = 'كلمة المرور مطلوبة';

  // Errors
  static const String profileMissing =
      'تعذر التحقق من صلاحيات الحساب. تواصل مع إدارة السنتر.';
  static const String accountDisabled =
      'هذا الحساب غير مفعّل. تواصل مع إدارة السنتر.';
  static const String roleNotAllowed =
      'هذا الحساب غير مصرح له بالدخول إلى تطبيق السنتر.';
  static const String teacherPortalOnly =
      'هذا الحساب ليس حساب مدرس معتمداً. اختر «ولي الأمر / الطالب» إذا كان لديك حساب طالب.';
  static const String studentPortalOnly =
      'هذا الحساب ليس حساب طالب أو ولي أمر. اختر «المدرس» إذا كنت مدرساً.';
  static const String authUnavailable =
      'تعذر الاتصال بخدمة تسجيل الدخول. تحقق من الاتصال وحاول مرة أخرى.';

  // Role home placeholders
  static const String teacherHomeTitle = 'مساحة المدرس';
  static const String studentHomeTitle = 'بوابة ولي الأمر والطالب';
  static const String teacherWelcome = 'مرحباً بك في مساحة المدرس';
  static const String studentWelcome = 'مرحباً بك في بوابة ولي الأمر والطالب';
  static const String homeSubtitle =
      'تم تسجيل الدخول بنجاح. سيتم إضافة بقية أقسام التطبيق تباعاً.';
  static const String profileTitle = 'بيانات الحساب';
  static const String nameLabel = 'الاسم';
  static const String roleLabel = 'نوع الحساب';
  static const String academyLabel = 'السنتر';
  static const String emailValueLabel = 'البريد الإلكتروني';
  static const String logout = 'تسجيل الخروج';
  static const String loggingOut = 'جارٍ تسجيل الخروج...';
  static const String notAvailable = 'غير متاح';
}
