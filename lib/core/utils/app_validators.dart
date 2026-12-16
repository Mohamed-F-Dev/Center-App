/// Arabic validators shared by forms across features.
class AppValidators {
  AppValidators._();

  static const String requiredMessage = 'هذا الحقل مطلوب';
  static const String emailMessage = 'يرجى إدخال بريد إلكتروني صحيح';
  static const String phoneMessage = 'يرجى إدخال رقم هاتف صحيح';

  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) return requiredMessage;
    return null;
  }

  static String? email(String? value) {
    final String? emptyCheck = required(value);
    if (emptyCheck != null) return emptyCheck;

    final RegExp pattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
    return pattern.hasMatch(value!.trim()) ? null : emailMessage;
  }

  static String? phone(String? value) {
    final String? emptyCheck = required(value);
    if (emptyCheck != null) return emptyCheck;

    final String digits = value!.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 8 && digits.length <= 15 ? null : phoneMessage;
  }
}
