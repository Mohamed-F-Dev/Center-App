import 'package:equatable/equatable.dart';

enum OnboardingStatus { active, completing, completed }

class OnboardingState extends Equatable {
  const OnboardingState({
    this.index = 0,
    this.status = OnboardingStatus.active,
    this.errorMessage,
  });

  final int index;
  final OnboardingStatus status;
  final String? errorMessage;

  bool get isCompleting => status == OnboardingStatus.completing;

  bool get isCompleted => status == OnboardingStatus.completed;

  OnboardingState copyWith({
    int? index,
    OnboardingStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) {
    return OnboardingState(
      index: index ?? this.index,
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => <Object?>[index, status, errorMessage];
}
