import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/teacher_strings.dart';
import '../../data/models/teacher_models.dart';

/// Semantic tonal pairs used across the teacher workspace.
class TeacherTones {
  TeacherTones._();

  static const Color successBg = Color(0xFFECFDF3);
  static const Color successFg = Color(0xFF027A48);
  static const Color dangerBg = Color(0xFFFEF3F2);
  static const Color dangerFg = Color(0xFFB42318);
  static const Color warningBg = Color(0xFFFFFAEB);
  static const Color warningFg = Color(0xFFB54708);
  static const Color neutralBg = Color(0xFFF2F4F7);
  static const Color neutralFg = Color(0xFF475467);
  static const Color infoBg = Color(0xFFEFF8FF);
  static const Color infoFg = Color(0xFF175CD3);
  static const Color inProgressBg = Color(0xFFF0FDFA);
  static const Color inProgressFg = AppColors.primary;
}

/// Shared compact text styles (Cairo) for the teacher workspace.
class TeacherText {
  TeacherText._();

  static const TextStyle section = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 14,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    height: 1.35,
  );

  static const TextStyle cardTitle = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 13.5,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
    height: 1.4,
  );

  static const TextStyle body = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    color: AppColors.body,
    height: 1.55,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 11,
    fontWeight: FontWeight.w500,
    color: AppColors.muted,
    height: 1.5,
  );

  static const TextStyle small = TextStyle(
    fontFamily: 'Cairo',
    fontSize: 10.5,
    fontWeight: FontWeight.w500,
    color: AppColors.muted,
    height: 1.45,
  );
}

/// Compact decoration shared by teacher forms and search inputs.
InputDecoration teacherInputDecoration({
  required String hint,
  IconData? prefixIcon,
  Widget? suffixIcon,
  String? labelText,
  bool dense = true,
}) {
  return InputDecoration(
    hintText: hint,
    labelText: labelText,
    prefixIcon: prefixIcon == null
        ? null
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Icon(prefixIcon, size: 18, color: AppColors.muted),
          ),
    prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 36),
    suffixIcon: suffixIcon,
    suffixIconConstraints: const BoxConstraints(minWidth: 38, minHeight: 36),
    filled: true,
    fillColor: AppColors.surface,
    isDense: dense,
    contentPadding: EdgeInsets.symmetric(
      horizontal: 12,
      vertical: dense ? 11 : 13,
    ),
    hintStyle: TextStyle(
      fontFamily: 'Cairo',
      fontSize: 12,
      fontWeight: FontWeight.w400,
      color: AppColors.muted.withValues(alpha: 0.78),
    ),
    labelStyle: const TextStyle(
      fontFamily: 'Cairo',
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: AppColors.muted,
    ),
    floatingLabelStyle: const TextStyle(
      fontFamily: 'Cairo',
      fontSize: 11.5,
      fontWeight: FontWeight.w600,
      color: AppColors.primary,
    ),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.border),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.borderSoft),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.borderSoft),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.danger),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
    ),
    errorStyle: const TextStyle(
      fontFamily: 'Cairo',
      fontSize: 10.5,
      fontWeight: FontWeight.w500,
      color: AppColors.danger,
    ),
    errorMaxLines: 2,
  );
}

/// Compact white card used for list rows and grouped content.
class TeacherCard extends StatelessWidget {
  const TeacherCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(12),
    this.onTap,
    this.radius = 16,
    this.borderColor = AppColors.borderSoft,
    this.backgroundColor = AppColors.surface,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final double radius;
  final Color borderColor;
  final Color backgroundColor;

  @override
  Widget build(BuildContext context) {
    final Widget content = Padding(padding: padding, child: child);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: onTap == null
          ? content
          : Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(radius),
              clipBehavior: Clip.antiAlias,
              child: InkWell(onTap: onTap, child: content),
            ),
    );
  }
}

String teacherInitials(String name) {
  final List<String> parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((String part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return '؟';
  if (parts.length == 1) {
    final String single = parts.first;
    return single.length >= 2 ? single.substring(0, 2) : single;
  }
  return '${parts.first.substring(0, 1)}${parts.last.substring(0, 1)}';
}

/// Compact circular avatar with initials fallback and optional local bytes.
class TeacherAvatar extends StatelessWidget {
  const TeacherAvatar({
    super.key,
    required this.name,
    this.photoUrl = '',
    this.size = 38,
    this.bytes,
    this.backgroundColor = AppColors.primarySoft,
    this.foregroundColor = AppColors.primaryDark,
  });

  final String name;
  final String photoUrl;
  final double size;
  final Uint8List? bytes;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final Widget fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: backgroundColor, shape: BoxShape.circle),
      child: Text(
        teacherInitials(name),
        style: TextStyle(
          fontFamily: 'Cairo',
          fontSize: size * 0.34,
          fontWeight: FontWeight.w800,
          color: foregroundColor,
          height: 1,
        ),
      ),
    );

    final Uint8List? localBytes = bytes;
    if (localBytes != null && localBytes.isNotEmpty) {
      return ClipOval(
        child: Image.memory(
          localBytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          gaplessPlayback: true,
          errorBuilder: (BuildContext context, Object error, StackTrace? _) =>
              fallback,
        ),
      );
    }
    if (photoUrl.trim().isEmpty) return fallback;

    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: photoUrl.trim(),
        width: size,
        height: size,
        fit: BoxFit.cover,
        memCacheWidth: (size * 3).round(),
        memCacheHeight: (size * 3).round(),
        placeholder: (BuildContext context, String _) => fallback,
        errorWidget: (BuildContext context, String _, Object _) => fallback,
      ),
    );
  }
}

/// Small rounded status badge.
class TeacherBadge extends StatelessWidget {
  const TeacherBadge({
    super.key,
    required this.label,
    required this.foreground,
    required this.background,
    this.icon,
    this.dot = false,
  });

  final String label;
  final Color foreground;
  final Color background;
  final IconData? icon;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (dot) ...<Widget>[
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                color: foreground,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
          ],
          if (icon != null) ...<Widget>[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: foreground,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class LessonStatusChip extends StatelessWidget {
  const LessonStatusChip({super.key, required this.status, this.dot = true});

  final TeacherLessonStatus status;
  final bool dot;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg) = switch (status) {
      TeacherLessonStatus.scheduled => (
        TeacherTones.infoFg,
        TeacherTones.infoBg,
      ),
      TeacherLessonStatus.inProgress => (
        TeacherTones.inProgressFg,
        TeacherTones.inProgressBg,
      ),
      TeacherLessonStatus.completed => (
        TeacherTones.successFg,
        TeacherTones.successBg,
      ),
      TeacherLessonStatus.cancelled => (
        TeacherTones.dangerFg,
        TeacherTones.dangerBg,
      ),
      TeacherLessonStatus.holiday => (
        TeacherTones.warningFg,
        TeacherTones.warningBg,
      ),
    };
    return TeacherBadge(
      label: status.labelAr,
      foreground: fg,
      background: bg,
      dot: dot,
    );
  }
}

class AttendanceStatusChip extends StatelessWidget {
  const AttendanceStatusChip({super.key, required this.status});

  final TeacherAttendanceStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg) = switch (status) {
      TeacherAttendanceStatus.present => (
        TeacherTones.successFg,
        TeacherTones.successBg,
      ),
      TeacherAttendanceStatus.absent => (
        TeacherTones.dangerFg,
        TeacherTones.dangerBg,
      ),
      TeacherAttendanceStatus.late => (
        TeacherTones.warningFg,
        TeacherTones.warningBg,
      ),
      TeacherAttendanceStatus.notRecorded => (
        TeacherTones.neutralFg,
        TeacherTones.neutralBg,
      ),
    };
    return TeacherBadge(
      label: status.labelAr,
      foreground: fg,
      background: bg,
      dot: true,
    );
  }
}

class StudentStatusChip extends StatelessWidget {
  const StudentStatusChip({super.key, required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final (Color fg, Color bg) = switch (status) {
      'active' => (TeacherTones.successFg, TeacherTones.successBg),
      'pending' => (TeacherTones.warningFg, TeacherTones.warningBg),
      _ => (TeacherTones.neutralFg, TeacherTones.neutralBg),
    };
    final String label = switch (status) {
      'active' => TeacherStrings.studentStatusActive,
      'pending' => TeacherStrings.studentStatusPending,
      _ => TeacherStrings.studentStatusInactive,
    };
    return TeacherBadge(
      label: label,
      foreground: fg,
      background: bg,
      dot: true,
    );
  }
}

/// Section heading with optional subtitle and trailing widget.
class TeacherSectionHeader extends StatelessWidget {
  const TeacherSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.padding = EdgeInsets.zero,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(title, style: TeacherText.section),
                if (subtitle != null) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TeacherText.caption,
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...<Widget>[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Compact metric tile used in 2-column grids and summary rows.
class TeacherStatTile extends StatelessWidget {
  const TeacherStatTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.hint,
    this.foreground = AppColors.primary,
    this.background = AppColors.primarySoft,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? hint;
  final Color foreground;
  final Color background;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TeacherCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      radius: 14,
      child: Row(
        children: <Widget>[
          Container(
            width: 31,
            height: 31,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 16, color: foreground),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.muted,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 1),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: <Widget>[
                    Text(
                      value,
                      style: const TextStyle(
                        fontFamily: 'Cairo',
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                        height: 1.25,
                      ),
                    ),
                    if (hint != null && hint!.isNotEmpty) ...<Widget>[
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          hint!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                            color: AppColors.muted,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact selectable filter chip.
class TeacherChip extends StatelessWidget {
  const TeacherChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected ? Colors.white : AppColors.body;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.primary : AppColors.surface,
        shape: StadiumBorder(
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.borderSoft,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 14, color: foreground),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: foreground,
                    height: 1.3,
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

/// Compact rounded search field with a built-in clear button.
class TeacherSearchField extends StatelessWidget {
  const TeacherSearchField({
    super.key,
    required this.controller,
    required this.hint,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: const TextStyle(
          fontFamily: 'Cairo',
          fontSize: 12.5,
          fontWeight: FontWeight.w500,
          color: AppColors.ink,
        ),
        cursorColor: AppColors.primary,
        decoration: teacherInputDecoration(
          hint: hint,
          prefixIcon: Icons.search_rounded,
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (BuildContext context, TextEditingValue value, Widget? _) {
              if (value.text.isEmpty) return const SizedBox.shrink();
              return IconButton(
                tooltip: 'مسح البحث',
                padding: EdgeInsets.zero,
                iconSize: 17,
                color: AppColors.muted,
                onPressed: () {
                  controller.clear();
                  onChanged?.call('');
                },
                icon: const Icon(Icons.close_rounded),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Compact circular icon button with an optional unread badge.
class TeacherIconButton extends StatelessWidget {
  const TeacherIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.badgeCount = 0,
    this.foreground = AppColors.ink,
    this.background = AppColors.surface,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String tooltip;
  final int badgeCount;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Material(
            color: background,
            shape: const CircleBorder(
              side: BorderSide(color: AppColors.borderSoft),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: SizedBox(
                width: 38,
                height: 38,
                child: Icon(icon, size: 19, color: foreground),
              ),
            ),
          ),
          if (badgeCount > 0)
            PositionedDirectional(
              top: -3,
              start: -3,
              child: Container(
                constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.danger,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: AppColors.surface, width: 1.5),
                ),
                child: Text(
                  badgeCount > 99 ? '99+' : '$badgeCount',
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                    height: 1.2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Friendly compact empty state.
class TeacherEmptyState extends StatelessWidget {
  const TeacherEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24, color: AppColors.primary),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TeacherText.section.copyWith(fontSize: 13.5),
            ),
            const SizedBox(height: 4),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TeacherText.caption.copyWith(height: 1.65),
            ),
            if (actionLabel != null && onAction != null) ...<Widget>[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: onAction,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  shape: const StadiumBorder(),
                  side: const BorderSide(color: AppColors.border),
                ),
                child: Text(
                  actionLabel!,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Full-screen error / blocked / unauthorized panel.
class TeacherAccessPanel extends StatelessWidget {
  const TeacherAccessPanel({
    super.key,
    required this.title,
    required this.message,
    required this.onLogout,
    this.onRetry,
    this.retrying = false,
    this.icon = Icons.lock_outline_rounded,
  });

  final String title;
  final String message;
  final VoidCallback onLogout;
  final VoidCallback? onRetry;
  final bool retrying;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(22),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: TeacherCard(
            padding: const EdgeInsets.fromLTRB(20, 26, 20, 20),
            radius: 22,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: TeacherTones.dangerBg,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(icon, size: 25, color: TeacherTones.dangerFg),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TeacherText.body.copyWith(
                    color: AppColors.muted,
                    height: 1.75,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    if (onRetry != null) ...<Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: retrying ? null : onRetry,
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 42),
                            shape: const StadiumBorder(),
                            textStyle: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          icon: retrying
                              ? const SizedBox(
                                  width: 14,
                                  height: 14,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.refresh_rounded, size: 17),
                          label: const Text(TeacherStrings.retry),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onLogout,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 42),
                          shape: const StadiumBorder(),
                          side: const BorderSide(color: AppColors.border),
                          textStyle: const TextStyle(
                            fontFamily: 'Cairo',
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        icon: const Icon(Icons.logout_rounded, size: 16),
                        label: const Text(TeacherStrings.logout),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact loading indicator centered in a tab.
class TeacherLoadingView extends StatelessWidget {
  const TeacherLoadingView({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SizedBox(
            width: 26,
            height: 26,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
          if (label != null) ...<Widget>[
            const SizedBox(height: 10),
            Text(label!, style: TeacherText.caption),
          ],
        ],
      ),
    );
  }
}
