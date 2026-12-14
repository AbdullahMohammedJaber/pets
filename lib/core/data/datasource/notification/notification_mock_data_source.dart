import 'package:pets/core/data/datasource/mock/mock_store.dart';
import 'package:pets/core/data/datasource/notification/notification_data_source.dart';
import 'package:pets/core/data/response/common/paged_response.dart';
import 'package:pets/core/data/response/notification/notification_model.dart';
import 'package:pets/core/server/result.dart';

class NotificationMockDataSource implements NotificationDataSource {
  final _store = MockStore.instance;

  @override
  Future<ApiResult<PagedResponse<NotificationModel>>> getNotifications({
    required int page,
    required int pageSize,
  }) {
    final all = _store.notifications;
    return MockStore.ok(
      PagedResponse(
        items: all.skip((page - 1) * pageSize).take(pageSize).toList(),
        totalCount: all.length,
        pageNumber: page,
        pageSize: pageSize,
        totalPages: (all.length / pageSize).ceil(),
      ),
    );
  }

  @override
  Future<ApiResult<dynamic>> markAsRead(String id) {
    final list = _store.notifications;
    final i = list.indexWhere((n) => n.id == id);
    if (i != -1) list[i] = list[i].copyWith(isRead: true);
    return MockStore.ok<dynamic>(true);
  }

  @override
  Future<ApiResult<int>> getUnreadCount() =>
      MockStore.ok(_store.notifications.where((n) => !n.isRead).length);
}
