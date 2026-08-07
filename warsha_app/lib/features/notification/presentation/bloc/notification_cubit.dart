import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/state/domain_refresh_notifier.dart';
import 'package:warsha_app/features/notification/data/models/notification_model.dart';
import 'package:warsha_app/features/notification/data/repositories/notification_repository.dart';

abstract class NotificationState extends Equatable {
  const NotificationState();
  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationLoaded extends NotificationState {
  final List<NotificationModel> notifications;
  int get unreadCount => notifications.where((n) => !n.isRead).length;
  const NotificationLoaded(this.notifications);
  @override
  List<Object?> get props => [notifications];
}

class NotificationError extends NotificationState {
  final String message;
  const NotificationError(this.message);
  @override
  List<Object?> get props => [message];
}

class NotificationCubit extends Cubit<NotificationState> {
  final NotificationRepository _notificationRepository;
  final DomainRefreshNotifier _refreshNotifier;

  NotificationCubit({
    required NotificationRepository notificationRepository,
    required DomainRefreshNotifier refreshNotifier,
  }) : _notificationRepository = notificationRepository,
       _refreshNotifier = refreshNotifier,
       super(NotificationInitial());

  Future<void> loadNotifications() async {
    emit(NotificationLoading());
    final result = await _notificationRepository.getNotifications();
    result.fold(
      (failure) => emit(NotificationError(failure.message)),
      (notifications) => emit(NotificationLoaded(notifications)),
    );
  }

  Future<void> markRead(String id) async {
    final result = await _notificationRepository.markRead(id);
    await result.fold(
      (failure) async => emit(NotificationError(failure.message)),
      (_) async {
        _refreshNotifier.notify(RefreshDomain.notifications);
        await loadNotifications();
      },
    );
  }

  Future<void> markAllRead() async {
    final result = await _notificationRepository.markAllRead();
    await result.fold(
      (failure) async => emit(NotificationError(failure.message)),
      (_) async {
        _refreshNotifier.notify(RefreshDomain.notifications);
        await loadNotifications();
      },
    );
  }
}
