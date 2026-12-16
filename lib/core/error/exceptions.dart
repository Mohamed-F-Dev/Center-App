/// Typed exceptions raised by data sources and services.
///
/// Every exception already carries a clear Arabic message so the presentation
/// layer never has to translate technical errors itself.
sealed class AppException implements Exception {
  const AppException({required this.message, this.code});

  final String message;
  final String? code;

  @override
  String toString() => '$runtimeType(${code ?? 'no-code'}): $message';
}

final class NetworkException extends AppException {
  const NetworkException({
    super.message = 'تعذر الاتصال بالشبكة. تحقق من اتصالك بالإنترنت.',
    super.code,
  });
}

final class CacheException extends AppException {
  const CacheException({
    super.message = 'تعذر قراءة البيانات المحفوظة على الجهاز.',
    super.code,
  });
}

final class ServerException extends AppException {
  const ServerException({
    super.message = 'تعذر إكمال الطلب حالياً. حاول مرة أخرى بعد قليل.',
    super.code,
  });
}

final class AuthException extends AppException {
  const AuthException({
    super.message = 'تعذر إتمام عملية الدخول. تأكد من بياناتك وحاول مرة أخرى.',
    super.code,
  });
}

final class PermissionException extends AppException {
  const PermissionException({
    super.message = 'ليس لديك صلاحية لتنفيذ هذه العملية.',
    super.code,
  });
}

final class UnknownException extends AppException {
  const UnknownException({
    super.message = 'حدث خطأ غير متوقع. حاول مرة أخرى.',
    super.code,
  });
}
