import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/auth_strings.dart';

const TextStyle _fieldTextStyle = TextStyle(
  fontFamily: 'Cairo',
  fontSize: 14,
  fontWeight: FontWeight.w600,
  color: AppColors.ink,
);

InputDecoration _fieldDecoration({
  required String hint,
  required IconData prefixIcon,
  required bool onDark,
  Widget? suffixIcon,
}) {
  final OutlineInputBorder base = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide.none,
  );
  final OutlineInputBorder enabled = onDark
      ? base
      : OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        );
  final OutlineInputBorder focused = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(
      color: onDark ? Colors.white : AppColors.primary,
      width: 1.6,
    ),
  );
  final OutlineInputBorder errorBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: BorderSide(
      color: onDark ? const Color(0xFFFFB4AB) : AppColors.danger,
      width: 1.4,
    ),
  );

  return InputDecoration(
    hintText: hint,
    prefixIcon: Icon(prefixIcon, size: 19, color: AppColors.muted),
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: onDark ? Colors.white : AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
    hintStyle: TextStyle(
      fontFamily: 'Cairo',
      fontSize: 12.5,
      fontWeight: FontWeight.w400,
      color: AppColors.muted.withValues(alpha: 0.72),
    ),
    border: base,
    enabledBorder: enabled,
    focusedBorder: focused,
    errorBorder: errorBorder,
    focusedErrorBorder: errorBorder,
    errorStyle: TextStyle(
      fontFamily: 'Cairo',
      fontSize: 11,
      fontWeight: FontWeight.w600,
      color: onDark ? const Color(0xFFFFDAD6) : AppColors.danger,
    ),
    errorMaxLines: 2,
  );
}

/// Label rendered above the field, like the reference login layout.
class _FieldLabel extends StatelessWidget {
  const _FieldLabel({required this.text, required this.onDark});

  final String text;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        textAlign: TextAlign.start,
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: onDark ? Colors.white.withValues(alpha: 0.92) : AppColors.body,
        ),
      ),
    );
  }
}

/// Branded text field used by the login form and forgot-password sheet.
///
/// On the emerald login background (`onDark: true`) the field is a clean white
/// rounded input with a white label above it, matching the reference style.
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.validator,
    this.onFieldSubmitted,
    this.textDirection,
    this.textAlign = TextAlign.start,
    this.enabled = true,
    this.onDark = true,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;
  final TextDirection? textDirection;
  final TextAlign textAlign;
  final bool enabled;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _FieldLabel(text: label, onDark: onDark),
        TextFormField(
          controller: controller,
          enabled: enabled,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          autofillHints: autofillHints,
          validator: validator,
          onFieldSubmitted: onFieldSubmitted,
          textDirection: textDirection,
          textAlign: textAlign,
          style: _fieldTextStyle,
          cursorColor: AppColors.primary,
          autocorrect: false,
          enableSuggestions: false,
          decoration: _fieldDecoration(
            hint: hint,
            prefixIcon: prefixIcon,
            onDark: onDark,
          ),
        ),
      ],
    );
  }
}

/// Password field with an isolated [ValueNotifier] visibility toggle.
class AuthPasswordField extends StatefulWidget {
  const AuthPasswordField({
    super.key,
    required this.controller,
    this.validator,
    this.onFieldSubmitted,
    this.textInputAction,
    this.onDark = true,
  });

  final TextEditingController controller;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onFieldSubmitted;
  final TextInputAction? textInputAction;
  final bool onDark;

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  late final ValueNotifier<bool> _obscure;

  @override
  void initState() {
    super.initState();
    _obscure = ValueNotifier<bool>(true);
  }

  @override
  void dispose() {
    _obscure.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _obscure,
      builder: (BuildContext context, bool obscure, Widget? _) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _FieldLabel(text: AuthStrings.passwordLabel, onDark: widget.onDark),
            TextFormField(
              controller: widget.controller,
              obscureText: obscure,
              validator: widget.validator,
              onFieldSubmitted: widget.onFieldSubmitted,
              textInputAction: widget.textInputAction,
              autofillHints: const <String>[AutofillHints.password],
              style: _fieldTextStyle,
              cursorColor: AppColors.primary,
              autocorrect: false,
              enableSuggestions: false,
              decoration: _fieldDecoration(
                hint: AuthStrings.passwordHint,
                prefixIcon: Icons.lock_outline_rounded,
                onDark: widget.onDark,
                suffixIcon: IconButton(
                  tooltip: obscure
                      ? AuthStrings.showPassword
                      : AuthStrings.hidePassword,
                  onPressed: () => _obscure.value = !_obscure.value,
                  icon: Icon(
                    obscure
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 19,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
