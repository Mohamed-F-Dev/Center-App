import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/teacher_strings.dart';
import '../../../../core/utils/teacher_formatters.dart';
import '../../data/models/teacher_models.dart';
import '../cubit/teacher_notifications_cubit.dart';
import '../widgets/teacher_ui.dart';

/// Compact notifications inbox for admin messages sent to this teacher.
class TeacherNotificationsPage extends StatelessWidget {
  const TeacherNotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<TeacherNotificationsCubit, TeacherNotificationsState>(
      listenWhen: (
        TeacherNotificationsState previous,
        TeacherNotificationsState current,
      ) => current.actionError != null,
      listener: (BuildContext context, TeacherNotificationsState state) {
        final String message = state.actionError!;
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
        context.read<TeacherNotificationsCubit>().clearActionError();
      },
      builder: (BuildContext context, TeacherNotificationsState state) {
        final int unread = state.unreadCount;
        return Scaffold(
          backgroundColor: AppColors.scaffold,
          appBar: AppBar(
            backgroundColor: AppColors.scaffold,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            titleSpacing: 0,
            title: Row(
              children: <Widget>[
                const Text(
                  TeacherStrings.notificationsTitle,
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                if (unread > 0) ...<Widget>[
                  const SizedBox(width: 7),
                  TeacherBadge(
                    label: '$unread',
                    foreground: Colors.white,
                    background: AppColors.primary,
                  ),
                ],
              ],
            ),
            actions: <Widget>[
              if (unread > 0)
                TextButton(
                  onPressed: () =>
                      context.read<TeacherNotificationsCubit>().markAllRead(),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: const Size(0, 36),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    textStyle: const TextStyle(
                      fontFamily: 'Cairo',
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  child: const Text(TeacherStrings.markAllRead),
                ),
              const SizedBox(width: 4),
            ],
          ),
          body: _buildBody(context, state),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, TeacherNotificationsState state) {
    if (state.isLoading && state.items.isEmpty) {
      return const TeacherLoadingView(label: TeacherStrings.loading);
    }
    if (state.status == TeacherNotificationsStatus.error &&
        state.items.isEmpty) {
      return TeacherEmptyState(
        icon: Icons.notifications_off_outlined,
        title: TeacherStrings.notificationsError,
        message: state.errorMessage ?? TeacherStrings.genericError,
        actionLabel: TeacherStrings.retry,
        onAction: () => context.read<TeacherNotificationsCubit>().retry(),
      );
    }
    if (state.items.isEmpty) {
      return const TeacherEmptyState(
        icon: Icons.notifications_none_rounded,
        title: TeacherStrings.notificationsEmpty,
        message: TeacherStrings.notificationsEmptyMessage,
      );
    }

    final TeacherNotificationsCubit cubit = context
        .read<TeacherNotificationsCubit>();
    return RefreshIndicator(
      onRefresh: cubit.retry,
      color: AppColors.primary,
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 22),
        itemCount: state.items.length,
        separatorBuilder: (BuildContext context, int index) =>
            const SizedBox(height: 8),
        itemBuilder: (BuildContext context, int index) {
          final TeacherNotification notification = state.items[index];
          return _NotificationCard(
            key: ValueKey<String>(notification.id),
            notification: notification,
            onTap: () => cubit.markRead(notification),
            onDelete: () async {
              final ScaffoldMessengerState messenger = ScaffoldMessenger.of(
                context,
              );
              final bool removed = await cubit.delete(notification);
              if (removed) {
                messenger
                  ..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text(TeacherStrings.notificationRemoved),
                    ),
                  );
              }
            },
          );
        },
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    super.key,
    required this.notification,
    required this.onTap,
    required this.onDelete,
  });

  final TeacherNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final bool unread = !notification.isRead;
    final (IconData icon, Color fg, Color bg) = switch (notification.type) {
      'system' => (
        Icons.settings_suggest_outlined,
        TeacherTones.infoFg,
        TeacherTones.infoBg,
      ),
      'teacher' => (
        Icons.campaign_outlined,
        AppColors.primaryDark,
        AppColors.primarySoft,
      ),
      _ => (
        Icons.notifications_none_rounded,
        TeacherTones.warningFg,
        TeacherTones.warningBg,
      ),
    };
    final String time = TeacherFormatters.notificationTime(
      notification.createdAt,
    );

    return TeacherCard(
      onTap: unread ? onTap : null,
      padding: const EdgeInsets.fromLTRB(11, 10, 8, 10),
      borderColor: unread
          ? AppColors.primary.withValues(alpha: 0.28)
          : AppColors.borderSoft,
      backgroundColor: unread
          ? Color.alphaBlend(
              AppColors.primary.withValues(alpha: 0.045),
              AppColors.surface,
            )
          : AppColors.surface,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 17, color: fg),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    if (unread) ...<Widget>[
                      Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Expanded(
                      child: Text(
                        notification.title.trim().isEmpty
                            ? notification.typeLabelAr
                            : notification.title.trim(),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Cairo',
                          fontSize: 12.5,
                          fontWeight: unread
                              ? FontWeight.w800
                              : FontWeight.w700,
                          color: AppColors.ink,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
                if (notification.message.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(
                    notification.message.trim(),
                    maxLines: 4,
                    overflow: TextOverflow.ellipsis,
                    style: TeacherText.body.copyWith(
                      fontSize: 11.5,
                      color: AppColors.body,
                      height: 1.65,
                    ),
                  ),
                ],
                const SizedBox(height: 5),
                Text(
                  <String>[
                    notification.senderName.trim().isEmpty
                        ? TeacherStrings.senderAdmin
                        : notification.senderName.trim(),
                    if (time.isNotEmpty) time,
                  ].join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TeacherText.small,
                ),
              ],
            ),
          ),
          const SizedBox(width: 2),
          IconButton(
            tooltip: TeacherStrings.notificationDelete,
            onPressed: onDelete,
            icon: const Icon(Icons.delete_outline_rounded, size: 17),
            color: AppColors.muted,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ],
      ),
    );
  }
}
