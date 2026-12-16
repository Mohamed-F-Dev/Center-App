import 'package:equatable/equatable.dart';

import '../../../../core/constants/app_strings.dart';

enum SplashStatus { initial, loading, ready, failed }

class SplashState extends Equatable {
  const SplashState({
    this.status = SplashStatus.initial,
    this.message = AppStrings.splashPreparing,
    this.destination,
    this.isOnline = true,
    this.isFirstLaunch = false,
  });

  final SplashStatus status;
  final String message;
  final String? destination;
  final bool isOnline;
  final bool isFirstLaunch;

  bool get isReady => status == SplashStatus.ready;

  bool get hasFailed => status == SplashStatus.failed;

  SplashState copyWith({
    SplashStatus? status,
    String? message,
    String? destination,
    bool? isOnline,
    bool? isFirstLaunch,
  }) {
    return SplashState(
      status: status ?? this.status,
      message: message ?? this.message,
      destination: destination ?? this.destination,
      isOnline: isOnline ?? this.isOnline,
      isFirstLaunch: isFirstLaunch ?? this.isFirstLaunch,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    message,
    destination,
    isOnline,
    isFirstLaunch,
  ];
}
