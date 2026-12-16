import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/auth_strings.dart';
import '../../data/models/auth_user.dart';

/// Two-option account type switcher stored in a [ValueNotifier] so only this
/// small section rebuilds when the role changes. Styled as a translucent pill
/// on the emerald login backdrop with a white selected option.
class AuthRoleSelector extends StatelessWidget {
  const AuthRoleSelector({super.key, required this.role});

  final ValueNotifier<AuthRole> role;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          AuthStrings.accountTypeLabel,
          textAlign: TextAlign.start,
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: Colors.white.withValues(alpha: 0.92),
          ),
        ),
        const SizedBox(height: 8),
        ValueListenableBuilder<AuthRole>(
          valueListenable: role,
          builder: (BuildContext context, AuthRole selectedRole, Widget? _) {
            return Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(99),
                border: Border.all(color: Colors.white.withValues(alpha: 0.16)),
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: _RoleOption(
                      role: AuthRole.teacher,
                      icon: Icons.school_outlined,
                      selected: selectedRole == AuthRole.teacher,
                      onTap: () => role.value = AuthRole.teacher,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _RoleOption(
                      role: AuthRole.student,
                      icon: Icons.family_restroom_outlined,
                      selected: selectedRole == AuthRole.student,
                      onTap: () => role.value = AuthRole.student,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _RoleOption extends StatelessWidget {
  const _RoleOption({
    required this.role,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final AuthRole role;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected
        ? AppColors.splashGreenDark
        : Colors.white.withValues(alpha: 0.78);

    return Semantics(
      button: true,
      selected: selected,
      label: role.labelAr,
      child: Material(
        color: selected ? Colors.white : Colors.transparent,
        borderRadius: BorderRadius.circular(99),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(99),
          child: Container(
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(99),
              boxShadow: selected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.16),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(icon, size: 17, color: foreground),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    role.labelAr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      color: foreground,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
