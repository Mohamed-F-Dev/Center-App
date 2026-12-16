import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:get_storage/get_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'core/constants/storage_keys.dart';
import 'core/utils/app_preferences.dart';
import 'core/utils/connectivity_service.dart';
import 'core/utils/local_cache.dart';
import 'features/auth/data/datasources/firebase_auth_data_source.dart';
import 'features/auth/data/repositories/auth_repository.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/onboarding/data/repositories/onboarding_repository.dart';
import 'features/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'features/splash/data/repositories/splash_repository.dart';
import 'features/splash/presentation/cubit/splash_cubit.dart';
import 'features/student/data/datasources/firebase_student_data_source.dart';
import 'features/student/data/repositories/student_repository.dart';
import 'features/student/presentation/cubit/student_workspace_cubit.dart';
import 'features/teacher/data/datasources/firebase_teacher_data_source.dart';
import 'features/teacher/data/repositories/teacher_repository.dart';
import 'features/teacher/presentation/cubit/teacher_attendance_cubit.dart';
import 'features/teacher/presentation/cubit/teacher_notifications_cubit.dart';
import 'features/teacher/presentation/cubit/teacher_student_details_cubit.dart';
import 'features/teacher/presentation/cubit/teacher_workspace_cubit.dart';

/// Global service locator.
final GetIt sl = GetIt.instance;

/// Wires storage, services, repositories, and cubits exactly once.
Future<void> initDependencies() async {
  if (sl.isRegistered<GetStorage>()) return;

  await GetStorage.init();
  await Hive.initFlutter();
  final Box<dynamic> cacheBox = await Hive.openBox<dynamic>(
    StorageKeys.cacheBox,
  );

  // Storage
  sl.registerLazySingleton<GetStorage>(() => GetStorage());
  sl.registerLazySingleton<LocalCache>(() => LocalCache(cacheBox));
  sl.registerLazySingleton<AppPreferences>(
    () => AppPreferences(sl<GetStorage>()),
  );

  // Core services
  sl.registerLazySingleton<Connectivity>(() => Connectivity());
  sl.registerLazySingleton<ConnectivityService>(
    () => ConnectivityService(sl<Connectivity>()),
  );

  // Auth feature
  sl.registerLazySingleton<FirebaseAuthDataSource>(
    () => FirebaseAuthDataSource(),
  );
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepository(sl<FirebaseAuthDataSource>()),
  );
  sl.registerFactory<AuthCubit>(
    () => AuthCubit(sl<AuthRepository>(), sl<AppPreferences>()),
  );

  // Splash feature
  sl.registerLazySingleton<SplashRepository>(
    () => SplashRepository(
      sl<ConnectivityService>(),
      sl<AppPreferences>(),
      sl<LocalCache>(),
      sl<AuthRepository>(),
    ),
  );
  sl.registerFactory<SplashCubit>(() => SplashCubit(sl<SplashRepository>()));

  // Onboarding feature
  sl.registerLazySingleton<OnboardingRepository>(
    () => OnboardingRepository(sl<AppPreferences>()),
  );
  sl.registerFactory<OnboardingCubit>(
    () => OnboardingCubit(sl<OnboardingRepository>()),
  );

  // Teacher workspace feature
  sl.registerLazySingleton<FirebaseTeacherDataSource>(
    () => FirebaseTeacherDataSource(),
  );
  sl.registerLazySingleton<TeacherRepository>(
    () => TeacherRepository(sl<FirebaseTeacherDataSource>()),
  );
  sl.registerFactory<TeacherWorkspaceCubit>(
    () => TeacherWorkspaceCubit(sl<TeacherRepository>()),
  );
  sl.registerFactory<TeacherAttendanceCubit>(
    () => TeacherAttendanceCubit(sl<TeacherRepository>()),
  );
  sl.registerFactory<TeacherStudentDetailsCubit>(
    () => TeacherStudentDetailsCubit(sl<TeacherRepository>()),
  );
  sl.registerFactory<TeacherNotificationsCubit>(
    () => TeacherNotificationsCubit(sl<TeacherRepository>()),
  );

  // Parent / student portal feature
  sl.registerLazySingleton<FirebaseStudentDataSource>(
    () => FirebaseStudentDataSource(),
  );
  sl.registerLazySingleton<StudentRepository>(
    () => StudentRepository(sl<FirebaseStudentDataSource>()),
  );
  sl.registerFactory<StudentWorkspaceCubit>(
    () => StudentWorkspaceCubit(sl<StudentRepository>()),
  );
}
