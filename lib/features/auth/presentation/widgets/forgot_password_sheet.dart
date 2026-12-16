import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/auth_strings.dart';
import '../../../../core/utils/app_validators.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import 'auth_error_banner.dart';
import 'auth_fields.dart';

/// Opens the bottom sheet used to request a Firebase password-reset email.
Future<void> showForgotPasswordSheet(
  BuildContext context, {
  required String initialEmail,
}) {
  final AuthCubit cubit = context.read<AuthCubit>()..clearResetFeedback();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (BuildContext _) => BlocProvider<AuthCubit>.value(
      value: cubit,
      child: ForgotPasswordSheet(initialEmail: initialEmail),
    ),
  );
}

class ForgotPasswordSheet extends StatefulWidget {
  const ForgotPasswordSheet({super.key, required this.initialEmail});

  final String initialEmail;

  @override
  State<ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends State<ForgotPasswordSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.initialEmail.trim());
  }

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().sendPasswordReset(_emailController.text);
  }

  @override
  Widget build(BuildContext context) {
    final double keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: Material(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        clipBehavior: Clip.antiAlias,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(22, 12, 22, 22),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: <Widget>[
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.lock_reset_rounded,
                          size: 21,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          AuthStrings.resetTitle,
                          style: TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: AuthStrings.close,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, size: 20),
                        color: AppColors.muted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    AuthStrings.resetDescription,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12.5,
                      color: AppColors.muted,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 16),
                  AuthTextField(
                    controller: _emailController,
                    label: AuthStrings.emailLabel,
                    hint: AuthStrings.emailHint,
                    prefixIcon: Icons.mail_outline_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.left,
                    textInputAction: TextInputAction.done,
                    autofillHints: const <String>[AutofillHints.email],
                    validator: AppValidators.email,
                    onFieldSubmitted: (_) => _submit(),
                    onDark: false,
                  ),
                  const SizedBox(height: 14),
                  BlocBuilder<AuthCubit, AuthState>(
                    buildWhen: (AuthState previous, AuthState current) =>
                        previous.resetMessage != current.resetMessage ||
                        previous.resetError != current.resetError,
                    builder: (BuildContext context, AuthState state) {
                      final Widget feedback;
                      if (state.resetMessage != null) {
                        feedback = AuthSuccessBanner(
                          key: ValueKey<String>(state.resetMessage!),
                          message: state.resetMessage!,
                        );
                      } else if (state.resetError != null) {
                        feedback = AuthErrorBanner(
                          key: ValueKey<String>(state.resetError!),
                          message: state.resetError!,
                        );
                      } else {
                        feedback = const SizedBox.shrink(
                          key: ValueKey<String>('none'),
                        );
                      }
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 220),
                        child: feedback,
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  BlocSelector<AuthCubit, AuthState, bool>(
                    selector: (AuthState state) => state.resetSending,
                    builder: (BuildContext context, bool sending) {
                      return Row(
                        children: <Widget>[
                          Expanded(
                            child: OutlinedButton(
                              onPressed: sending
                                  ? null
                                  : () => Navigator.of(context).pop(),
                              child: const Text(AuthStrings.close),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 2,
                            child: FilledButton.icon(
                              onPressed: sending ? null : _submit,
                              icon: sending
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.send_rounded, size: 17),
                              label: Text(
                                sending
                                    ? AuthStrings.sendingReset
                                    : AuthStrings.sendResetLink,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
