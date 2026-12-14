import 'dart:async';

import 'package:pets/core/data/response/notification/notification_model.dart';
import 'package:pets/core/server/realtime/realtime.dart';
import 'package:pets/core/domain/usecase/app_use_cases.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/core/user_case_state/user_case_state.dart';

/// The notifications list, a page at a time: [load] fetches the first page,
/// [loadMore] appends the next one.
class NotificationsCubit extends DataCubit<List<NotificationModel>> {
  static const pageSize = 15;

  final NotificationUseCase _useCase;
  int _page = 1;
  bool _hasMore = false;
  bool _loadingMore = false;

  StreamSubscription<NotificationModel>? _live;

  NotificationsCubit({NotificationUseCase? useCase, Realtime? realtime})
    : _useCase = useCase ?? UserCaseState().notificationUseCase {
    // Notifications from the hub go on top of the loaded list.
    _live = (realtime ?? Realtime.instance).notifications.listen((n) {
      final list = state.data;
      if (list != null && !list.any((x) => x.id == n.id)) setData([n, ...list]);
    });
  }

  @override
  Future<void> close() {
    _live?.cancel();
    return super.close();
  }

  bool get hasMore => _hasMore;

  @override
  Future<ApiResult<List<NotificationModel>>> fetch() async {
    final result = await _useCase.getNotifications(page: 1, pageSize: pageSize);
    if (result.isSuccess) {
      _page = 1;
      _hasMore = result.data!.hasMore;
    }
    return result.map((paged) => paged.items);
  }

  Future<void> loadMore() async {
    if (!_hasMore || _loadingMore || state.isLoading) return;
    _loadingMore = true;
    final result = await _useCase.getNotifications(
      page: _page + 1,
      pageSize: pageSize,
    );
    _loadingMore = false;
    if (isClosed || !result.isSuccess) return;
    _page++;
    _hasMore = result.data!.hasMore;
    setData([...?state.data, ...result.data!.items]);
  }

  /// Shows [notification] as read right away; the request runs behind it.
  /// Returns whether it was unread, so the badge can be updated.
  bool markAsRead(NotificationModel notification) {
    if (notification.isRead) return false;
    setData([
      for (final n in state.data ?? const <NotificationModel>[])
        n.id == notification.id ? n.copyWith(isRead: true) : n,
    ]);
    _useCase.markAsRead(notification.id);
    return true;
  }
}

/// Unread notifications, shown as the badge on the home page's bell. Shared
/// app-wide so reading a notification updates it.
class UnreadNotificationsCubit extends DataCubit<int> {
  final NotificationUseCase _useCase;

  UnreadNotificationsCubit({NotificationUseCase? useCase})
    : _useCase = useCase ?? UserCaseState().notificationUseCase;

  @override
  Future<ApiResult<int>> fetch() => _useCase.getUnreadCount();

  void decrement() {
    final count = state.data ?? 0;
    if (count > 0) setData(count - 1);
  }
}
