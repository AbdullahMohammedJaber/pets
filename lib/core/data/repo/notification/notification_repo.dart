import 'package:pets/core/data/datasource/notification/notification_data_source.dart';
import 'package:pets/core/data/response/common/paged_response.dart';
import 'package:pets/core/data/response/notification/notification_model.dart';
import 'package:pets/core/server/result.dart';

abstract class NotificationRepo {
  Future<ApiResult<PagedResponse<NotificationModel>>> getNotifications({
    required int page,
    required int pageSize,
  });

  Future<ApiResult<dynamic>> markAsRead(String id);

  Future<ApiResult<int>> getUnreadCount();
}

class NotificationRepoImpl implements NotificationRepo {
  final NotificationDataSource _dataSource;

  NotificationRepoImpl(this._dataSource);

  @override
  Future<ApiResult<PagedResponse<NotificationModel>>> getNotifications({
    required int page,
    required int pageSize,
  }) => _dataSource.getNotifications(page: page, pageSize: pageSize);

  @override
  Future<ApiResult<dynamic>> markAsRead(String id) =>
      _dataSource.markAsRead(id);

  @override
  Future<ApiResult<int>> getUnreadCount() => _dataSource.getUnreadCount();
}
