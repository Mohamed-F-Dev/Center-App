import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/auth_strings.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/routing/route_arguments.dart';
import '../../../../core/utils/app_preferences.dart';
import '../../../../core/utils/app_validators.dart';
import '../../../../injection_container.dart';
import '../../../splash/presentation/widgets/splash_background.dart';
import '../../data/models/auth_user.dart';
import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../widgets/auth_error_banner.dart';
import '../widgets/auth_fields.dart';
import '../widgets/auth_role_selector.dart';
import '../widgets/forgot_password_sheet.dart';

/// Mobile login screen for teachers and parents/students.
///
/// Follows the supplied reference login layout (centered title, labelled white
/// inputs, pill action, forgot-password link and a quiet footer) on the emerald
/// backdrop shared with the splash and onboarding screens.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>(
      create: (BuildContext context) => sl<AuthCubit>(),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final ValueNotifier<AuthRole> _role;

  @override
  void initState() {
    super.initState();
    final AppPreferences preferences = sl<AppPreferences>();
    _emailController = TextEditingController(text: preferences.savedLoginEmail);
    _passwordController = TextEditingController();
    _role = ValueNotifier<AuthRole>(
      AuthRole.fromStored(preferences.savedLoginRole) ?? AuthRole.teacher,
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _role.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthCubit>().signIn(
      role: _role.value,
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return AuthStrings.passwordRequired;
    return null;
  }

  void _openForgotPassword() {
    FocusScope.of(context).unfocus();
    showForgotPasswordSheet(context, initialEmail: _emailController.text);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (AuthState previous, AuthState current) =>
          current.isAuthenticated && !previous.isAuthenticated,
      listener: (BuildContext context, AuthState state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(content: Text(AuthStrings.loginSuccess)),
          );
        if (state.user?.role == AuthRole.teacher) {
          Navigator.of(context).pushReplacementNamed(AppRoutes.teacherHome);
          return;
        }
        Navigator.of(context).pushReplacementNamed(
          AppRoutes.home,
          arguments: const HomeRouteArguments(),
        );
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: AppColors.splashGreen,
          systemNavigationBarDividerColor: Colors.transparent,
          systemNavigationBarIconBrightness: Brightness.light,
        ),
        child: Scaffold(
          backgroundColor: AppColors.splashGreen,
          body: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              const SplashBackground(),
              SafeArea(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => FocusScope.of(context).unfocus(),
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints constraints) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight - 36,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 420),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  const Text(
                                    AuthStrings.loginTitle,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 28,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    AuthStrings.loginSubtitle,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.white.withValues(
                                        alpha: 0.72,
                                      ),
                                      height: 1.7,
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  AuthRoleSelector(role: _role),
                                  const SizedBox(height: 10),
                                  ValueListenableBuilder<AuthRole>(
                                    valueListenable: _role,
                                    builder:
                                        (
                                          BuildContext context,
                                          AuthRole selected,
                                          Widget? _,
                                        ) {
                                          return AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 180,
                                            ),
                                            child: Text(
                                              selected == AuthRole.student
                                                  ? AuthStrings.studentRoleHint
                                                  : AuthStrings.teacherRoleHint,
                                              key: ValueKey<AuthRole>(selected),
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 11.5,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.white.withValues(
                                                  alpha: 0.66,
                                                ),
                                                height: 1.6,
                                              ),
                                            ),
                                          );
                                        },
                                  ),
                                  const SizedBox(height: 20),
                                  Form(
                                    key: _formKey,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: <Widget>[
                                        ValueListenableBuilder<AuthRole>(
                                          valueListenable: _role,
                                          builder:
                                              (
                                                BuildContext context,
                                                AuthRole selected,
                                                Widget? _,
                                              ) {
                                                final bool isStudent =
                                                    selected ==
                                                    AuthRole.student;
                                                return AuthTextField(
                                                  controller: _emailController,
                                                  label: isStudent
                                                      ? AuthStrings
                                                            .studentEmailLabel
                                                      : AuthStrings.emailLabel,
                                                  hint: isStudent
                                                      ? AuthStrings
                                                            .studentEmailHint
                                                      : AuthStrings.emailHint,
                                                  prefixIcon: Icons
                                                      .mail_outline_rounded,
                                                  keyboardType: TextInputType
                                                      .emailAddress,
                                                  textDirection:
                                                      TextDirection.ltr,
                                                  textAlign: TextAlign.left,
                                                  textInputAction:
                                                      TextInputAction.next,
                                                  autofillHints: const <String>[
                                                    AutofillHints.email,
                                                  ],
                                                  validator:
                                                      AppValidators.email,
                                                );
                                              },
                                        ),
                                        const SizedBox(height: 16),
                                        AuthPasswordField(
                                          controller: _passwordController,
                                          validator: _validatePassword,
                                          textInputAction: TextInputAction.done,
                                          onFieldSubmitted: (_) => _submit(),
                                        ),
                                        const SizedBox(height: 4),
                                        Align(
                                          alignment:
                                              AlignmentDirectional.centerEnd,
                                          child: TextButton(
                                            onPressed: _openForgotPassword,
                                            style: TextButton.styleFrom(
                                              foregroundColor: Colors.white
                                                  .withValues(alpha: 0.86),
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                    vertical: 6,
                                                  ),
                                              minimumSize: Size.zero,
                                              tapTargetSize:
                                                  MaterialTapTargetSize
                                                      .shrinkWrap,
                                            ),
                                            child: const Text(
                                              AuthStrings.forgotPassword,
                                              style: TextStyle(
                                                fontFamily: 'Cairo',
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                                decoration:
                                                    TextDecoration.underline,
                                                decorationColor: Colors.white54,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        BlocSelector<
                                          AuthCubit,
                                          AuthState,
                                          String?
                                        >(
                                          selector: (AuthState state) =>
                                              state.errorMessage,
                                          builder:
                                              (
                                                BuildContext context,
                                                String? message,
                                              ) {
                                                return AnimatedSwitcher(
                                                  duration: const Duration(
                                                    milliseconds: 220,
                                                  ),
                                                  child: message == null
                                                      ? const SizedBox.shrink(
                                                          key: ValueKey<String>(
                                                            'none',
                                                          ),
                                                        )
                                                      : Padding(
                                                          padding:
                                                              const EdgeInsets.only(
                                                                bottom: 12,
                                                              ),
                                                          child:
                                                              AuthErrorBanner(
                                                                key:
                                                                    ValueKey<
                                                                      String
                                                                    >(message),
                                                                message:
                                                                    message,
                                                              ),
                                                        ),
                                                );
                                              },
                                        ),
                                        BlocSelector<
                                          AuthCubit,
                                          AuthState,
                                          bool
                                        >(
                                          selector: (AuthState state) =>
                                              state.isSigningIn,
                                          builder:
                                              (
                                                BuildContext context,
                                                bool signingIn,
                                              ) {
                                                return SizedBox(
                                                  height: 52,
                                                  child: FilledButton.icon(
                                                    onPressed: signingIn
                                                        ? null
                                                        : _submit,
                                                    icon: signingIn
                                                        ? const SizedBox(
                                                            width: 18,
                                                            height: 18,
                                                            child:
                                                                CircularProgressIndicator(
                                                                  strokeWidth:
                                                                      2,
                                                                  color: Colors
                                                                      .white,
                                                                ),
                                                          )
                                                        : const Icon(
                                                            Icons.login_rounded,
                                                            size: 19,
                                                          ),
                                                    label: Text(
                                                      signingIn
                                                          ? AuthStrings
                                                                .signingIn
                                                          : AuthStrings
                                                                .loginAction,
                                                    ),
                                                    style: FilledButton.styleFrom(
                                                      backgroundColor: AppColors
                                                          .splashGreenDeep,
                                                      foregroundColor:
                                                          Colors.white,
                                                      disabledBackgroundColor:
                                                          AppColors
                                                              .splashGreenDeep
                                                              .withValues(
                                                                alpha: 0.7,
                                                              ),
                                                      disabledForegroundColor:
                                                          Colors.white
                                                              .withValues(
                                                                alpha: 0.8,
                                                              ),
                                                      elevation: 0,
                                                      side: BorderSide(
                                                        color: Colors.white
                                                            .withValues(
                                                              alpha: 0.18,
                                                            ),
                                                      ),
                                                      shape:
                                                          const StadiumBorder(),
                                                      textStyle:
                                                          const TextStyle(
                                                            fontFamily: 'Cairo',
                                                            fontSize: 15,
                                                            fontWeight:
                                                                FontWeight.w700,
                                                          ),
                                                    ),
                                                  ),
                                                );
                                              },
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Divider(
                                          height: 1,
                                          color: Colors.white.withValues(
                                            alpha: 0.22,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        AuthStrings.noAccountTitle,
                                        style: TextStyle(
                                          fontFamily: 'Cairo',
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white.withValues(
                                            alpha: 0.86,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Divider(
                                          height: 1,
                                          color: Colors.white.withValues(
                                            alpha: 0.22,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    AuthStrings.noAccountNote,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.white.withValues(
                                        alpha: 0.62,
                                      ),
                                      height: 1.7,
                                    ),
                                  ),
                                  const SizedBox(height: 20),
                                  Text(
                                    AppStrings.copyright,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w400,
                                      color: Colors.white.withValues(
                                        alpha: 0.42,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
