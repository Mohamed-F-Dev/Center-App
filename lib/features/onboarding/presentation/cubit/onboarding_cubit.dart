import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../data/repositories/onboarding_repository.dart';
import 'onboarding_state.dart';

/// Tracks the onboarding page index and persists completion.
class OnboardingCubit extends Cubit<OnboardingState> {
  OnboardingCubit(this._repository) : super(const OnboardingState());

  final OnboardingRepository _repository;

  void pageChanged(int index) {
    if (index == state.index || state.isCompleted || state.isCompleting) {
      return;
    }
    emit(state.copyWith(index: index, clearError: true));
  }

  Future<void> complete() async {
    if (state.isCompleting || state.isCompleted) return;

    emit(state.copyWith(status: OnboardingStatus.completing, clearError: true));

    try {
      await _repository.markIntroSeen();
      if (isClosed) return;
      emit(state.copyWith(status: OnboardingStatus.completed));
    } catch (error) {
      if (isClosed) return;
      final Failure failure = AppErrorMapper.map(error);
      emit(
        state.copyWith(
          status: OnboardingStatus.active,
          errorMessage: failure.message,
        ),
      );
    }
  }
}
