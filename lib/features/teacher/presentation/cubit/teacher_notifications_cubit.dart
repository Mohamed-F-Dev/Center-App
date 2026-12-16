import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/error_mapper.dart';
import '../../data/models/teacher_models.dart';
import '../../data/repositories/teacher_repository.dart';

enum TeacherNotificationsStatus { idle, loading, ready, error }

class TeacherNotificationsState extends Equatable {
  const TeacherNotificationsState({
    this.status = TeacherNotificationsStatus.idle,
    this.items = const <TeacherNotification>[],
    this.errorMessage,
    this.actionError,
  });

  final TeacherNotificationsStatus status;
  final List<TeacherNotification> items;
  final String? errorMessage;
  final String? actionError;

  int get unreadCount => items
      .where((TeacherNotification notification) => !notification.isRead)
      .length;

  bool get isLoading =>
      status == TeacherNotificationsStatus.loading ||
      status == TeacherNotificationsStatus.idle;

  TeacherNotificationsState copyWith({
    TeacherNotificationsStatus? status,
    List<TeacherNotification>? items,
    String? errorMessage,
    String? actionError,
    bool clearError = false,
    bool clearActionError = false,
  }) {
    return TeacherNotificationsState(
      status: status ?? this.status,
      items: items ?? this.items,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      actionError: clearActionError ? null : (actionError ?? this.actionError),
    );
  }

  @override
  List<Object?> get props => <Object?>[
    status,
    items,
    errorMessage,
    actionError,
  ];
}

/// Streams notifications sent by the academy admin to this teacher.
class TeacherNotificationsCubit extends Cubit<TeacherNotificationsState> {
  TeacherNotificationsCubit(this._repository)
    : super(const TeacherNotificationsState());

  final TeacherRepository _repository;
  StreamSubscription<List<TeacherNotification>>? _subscription;
  String _academyId = '';
  String _teacherUid = '';

  void watch({required String academyId, required String teacherUid}) {
    _academyId = academyId;
    _teacherUid = teacherUid;
    _subscription?.cancel();
    emit(
      TeacherNotificationsState(
        status: TeacherNotificationsStatus.loading,
        items: state.items,
      ),
    );
    _subscription = _repository
        .watchTeacherNotifications(academyId: academyId, teacherUid: teacherUid)
        .listen(
          (List<TeacherNotification> rows) {
            if (isClosed) return;
            emit(
              TeacherNotificationsState(
                status: TeacherNotificationsStatus.ready,
                items: rows,
              ),
            );
          },
          onError: (Object error) {
            if (isClosed) return;
            emit(
              TeacherNotificationsState(
                status: TeacherNotificationsStatus.error,
                items: state.items,
                errorMessage: AppErrorMapper.messageOf(error),
              ),
            );
          },
        );
  }

  Future<void> retry() async {
    watch(academyId: _academyId, teacherUid: _teacherUid);
  }

  Future<void> markRead(TeacherNotification notification) async {
    if (notification.isRead) return;
    final List<TeacherNotification> previous = state.items;
    emit(
      state.copyWith(
        items: _replace(notification.copyWith(isRead: true)),
        clearActionError: true,
      ),
    );
    try {
      await _repository.markNotificationRead(
        academyId: _academyId,
        notificationId: notification.id,
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          items: previous,
          actionError: AppErrorMapper.messageOf(error),
        ),
      );
    }
  }

  Future<void> markAllRead() async {
    final List<String> unreadIds = state.items
        .where((TeacherNotification notification) => !notification.isRead)
        .map((TeacherNotification notification) => notification.id)
        .toList();
    if (unreadIds.isEmpty) return;
    final List<TeacherNotification> previous = state.items;
    emit(
      state.copyWith(
        items: state.items
            .map(
              (TeacherNotification notification) =>
                  notification.copyWith(isRead: true),
            )
            .toList(),
        clearActionError: true,
      ),
    );
    try {
      await _repository.markNotificationsRead(
        academyId: _academyId,
        notificationIds: unreadIds,
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          items: previous,
          actionError: AppErrorMapper.messageOf(error),
        ),
      );
    }
  }

  Future<bool> delete(TeacherNotification notification) async {
    final List<TeacherNotification> previous = state.items;
    emit(
      state.copyWith(
        items: state.items
            .where((TeacherNotification item) => item.id != notification.id)
            .toList(),
        clearActionError: true,
      ),
    );
    try {
      await _repository.deleteNotification(
        academyId: _academyId,
        notificationId: notification.id,
      );
      return true;
    } catch (error) {
      if (isClosed) return false;
      emit(
        state.copyWith(
          items: previous,
          actionError: AppErrorMapper.messageOf(error),
        ),
      );
      return false;
    }
  }

  void clearActionError() {
    if (state.actionError == null) return;
    emit(state.copyWith(clearActionError: true));
  }

  List<TeacherNotification> _replace(TeacherNotification updated) {
    return state.items
        .map(
          (TeacherNotification notification) =>
              notification.id == updated.id ? updated : notification,
        )
        .toList();
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
