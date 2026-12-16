import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

import 'exceptions.dart';
import 'failures.dart';

/// Converts every technical error into a typed [Failure] with natural Arabic.
class AppErrorMapper {
  AppErrorMapper._();

  static Failure map(Object error) {
    if (error is Failure) return error;

    if (error is FirebaseAuthException) {
      return AuthFailure(_authMessage(error.code), code: error.code);
    }

    if (error is FirebaseException) {
      return _firebaseFailure(error);
    }

    if (error is TimeoutException) {
      return const NetworkFailure(
        'انتهت مهلة الاتصال بالخادم. تحقق من الشبكة وحاول مرة أخرى.',
      );
    }

    if (error is FormatException) {
      return const ServerFailure(
        'تعذر قراءة البيانات المستلمة. حاول تحديث الصفحة.',
      );
    }

    if (error is AppException) {
      return _fromException(error);
    }

    return const UnexpectedFailure('حدث خطأ غير متوقع. حاول مرة أخرى.');
  }

  static String messageOf(Object error) => map(error).message;

  static Failure _fromException(AppException exception) {
    return switch (exception) {
      NetworkException() => NetworkFailure(
        exception.message,
        code: exception.code,
      ),
      CacheException() => CacheFailure(exception.message, code: exception.code),
      ServerException() => ServerFailure(
        exception.message,
        code: exception.code,
      ),
      AuthException() => AuthFailure(exception.message, code: exception.code),
      PermissionException() => PermissionFailure(
        exception.message,
        code: exception.code,
      ),
      UnknownException() => UnexpectedFailure(
        exception.message,
        code: exception.code,
      ),
    };
  }

  static Failure _firebaseFailure(FirebaseException error) {
    final String message = switch (error.code) {
      'unavailable' => 'الخدمة غير متاحة الآن. حاول مرة أخرى بعد قليل.',
      'permission-denied' => 'ليس لديك صلاحية للوصول إلى هذه البيانات.',
      'unauthenticated' => 'انتهت جلسة الدخول. يرجى تسجيل الدخول من جديد.',
      'not-found' => 'العنصر المطلوب غير موجود.',
      'already-exists' => 'هذا العنصر مسجل بالفعل.',
      'resource-exhausted' => 'تم تجاوز الحد المسموح. حاول لاحقاً.',
      'deadline-exceeded' =>
        'استغرق الطلب وقتاً أطول من المتوقع. حاول مرة أخرى.',
      'cancelled' => 'تم إلغاء الطلب قبل اكتماله.',
      'aborted' => 'تعذر إكمال الطلب بسبب تعارض في البيانات.',
      'failed-precondition' => 'لا يمكن تنفيذ العملية في الوقت الحالي.',
      'out-of-range' => 'القيمة المطلوبة خارج النطاق المسموح.',
      'unimplemented' => 'هذه الخدمة غير متاحة بعد.',
      'internal' => 'حدث خطأ داخلي في الخادم. حاول لاحقاً.',
      'data-loss' => 'حدث فقدان في البيانات. تواصل مع الدعم الفني.',
      _ => 'تعذر إكمال العملية. تحقق من الاتصال وحاول مرة أخرى.',
    };

    return ServerFailure(message, code: error.code);
  }

  static String _authMessage(String code) {
    return switch (code) {
      'invalid-email' => 'صيغة البريد الإلكتروني غير صحيحة.',
      'user-disabled' =>
        'تم تعطيل هذا الحساب. تواصل مع إدارة السنتر لإعادة تفعيله.',
      'user-not-found' || 'wrong-password' || 'invalid-credential' =>
        'بيانات الدخول غير صحيحة. تأكد من البريد وكلمة المرور.',
      'email-already-in-use' => 'هذا البريد الإلكتروني مستخدم بالفعل.',
      'weak-password' => 'كلمة المرور ضعيفة. استخدم 6 أحرف على الأقل.',
      'too-many-requests' =>
        'تمت محاولات كثيرة. يرجى الانتظار قليلاً ثم المحاولة مجدداً.',
      'network-request-failed' =>
        'تعذر الاتصال بالخادم. تحقق من اتصالك بالإنترنت.',
      'operation-not-allowed' => 'تسجيل الدخول بهذه الطريقة غير مفعّل حالياً.',
      'requires-recent-login' => 'يرجى إعادة تسجيل الدخول لإتمام هذه العملية.',
      'account-exists-with-different-credential' =>
        'يوجد حساب بهذا البريد بطريقة دخول مختلفة.',
      'popup-closed-by-user' || 'cancelled-popup-request' =>
        'تم إغلاق نافذة تسجيل الدخول قبل إكمال العملية.',
      'user-mismatch' => 'الحساب المستخدم لا يطابق الحساب المطلوب.',
      'invalid-verification-code' => 'كود التحقق غير صحيح.',
      'invalid-verification-id' => 'انتهت صلاحية التحقق. اطلب كوداً جديداً.',
      'session-expired' => 'انتهت الجلسة. يرجى تسجيل الدخول من جديد.',
      _ => 'تعذر إتمام عملية الدخول. حاول مرة أخرى.',
    };
  }
}
