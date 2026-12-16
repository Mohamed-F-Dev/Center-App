import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../data/repositories/splash_repository.dart';
import 'splash_state.dart';

/// Owns splash initialization and exposes a small, immutable state.
class SplashCubit extends Cubit<SplashState> {
  SplashCubit(this._repository) : super(const SplashState());

  final SplashRepository _repository;
  bool _isStarting = false;

  Future<void> initialize({bool retry = false}) async {
    if (_isStarting) return;
    _isStarting = true;

    emit(
      SplashState(
        status: SplashStatus.loading,
        message: retry ? AppStrings.splashRetrying : AppStrings.splashPreparing,
      ),
    );

    final Stopwatch stopwatch = Stopwatch()..start();

    try {
      final result = await _repository.prepare();
      await _waitForMinimumDuration(stopwatch.elapsed);

      if (isClosed) return;
      emit(
        SplashState(
          status: SplashStatus.ready,
          message: AppStrings.splashReady,
          destination: result.destination,
          isOnline: result.isOnline,
          isFirstLaunch: result.isFirstLaunch,
        ),
      );
    } catch (error) {
      if (isClosed) return;
      final Failure failure = AppErrorMapper.map(error);
      emit(SplashState(status: SplashStatus.failed, message: failure.message));
    } finally {
      _isStarting = false;
    }
  }

  Future<void> _waitForMinimumDuration(Duration elapsed) async {
    final Duration remaining = AppConstants.splashMinimumDuration - elapsed;
    if (remaining > Duration.zero) {
      await Future<void>.delayed(remaining);
    }
  }
}
