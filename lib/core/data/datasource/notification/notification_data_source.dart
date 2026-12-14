import 'package:pets/core/data/response/common/paged_response.dart';
import 'package:pets/core/data/response/notification/notification_model.dart';
import 'package:pets/core/server/dio_helper.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/server/servise.dart';

abstract class NotificationDataSource {
  Future<ApiResult<PagedResponse<NotificationModel>>> getNotifications({
    required int page,
    required int pageSize,
  });

  Future<ApiResult<dynamic>> markAsRead(String id);

  Future<ApiResult<int>> getUnreadCount();
}

class NotificationDataSourceImpl implements NotificationDataSource {
  final DioClient _client;

  NotificationDataSourceImpl(this._client);

  @override
  Future<ApiResult<PagedResponse<NotificationModel>>> getNotifications({
    required int page,
    required int pageSize,
  }) => _client.request(
    path: ApiService.notifications,
    method: 'GET',
    queryParameters: {'PageNumber': page, 'PageSize': pageSize},
    converter:
        (json) => PagedResponse.fromJson(json, NotificationModel.fromJson),
    debugLogLabel: 'notifications',
  );

  @override
  Future<ApiResult<dynamic>> markAsRead(String id) => _client.request(
    path: ApiService.path(ApiService.readNotification, {'id': id}),
    method: 'PUT',
    // A body-less request is rejected by the server (411 Length Required).
    data: const <String, dynamic>{},
    debugLogLabel: 'notifications/read',
  );

  /// `data` is the count itself, or an object holding it.
  @override
  Future<ApiResult<int>> getUnreadCount() => _client.request(
    path: ApiService.unreadNotifications,
    method: 'GET',
    converter: (json) {
      var data = json is Map ? json['data'] : json;
      if (data is Map) {
        data = data['unreadCount'] ?? data['count'] ?? data.values.firstOrNull;
      }
      return data is int ? data : int.tryParse('${data ?? ''}') ?? 0;
    },
    debugLogLabel: 'notifications/unread-count',
  );
}
