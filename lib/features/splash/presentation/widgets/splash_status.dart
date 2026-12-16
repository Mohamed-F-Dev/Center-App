import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/splash_cubit.dart';
import '../cubit/splash_state.dart';
import 'splash_error_card.dart';

/// The reference splash is intentionally clean (only the centered emblem).
/// During normal loading this renders nothing; if startup fails, the Arabic
/// retry card appears in the center.
class SplashStatusView extends StatelessWidget {
  const SplashStatusView({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: BlocBuilder<SplashCubit, SplashState>(
        buildWhen: (SplashState previous, SplashState current) =>
            previous.status != current.status ||
            previous.message != current.message,
        builder: (BuildContext context, SplashState state) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: state.hasFailed
                ? const SplashErrorCard(key: ValueKey<String>('error'))
                : const SizedBox.shrink(key: ValueKey<String>('idle')),
          );
        },
      ),
    );
  }
}
