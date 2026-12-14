import 'package:pets/core/data/response/chat/chat_model.dart';
import 'package:pets/core/data/response/common/paged_response.dart';
import 'package:pets/core/server/dio_helper.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/server/servise.dart';

/// Conversations and their messages, keyed by conversation id. The first
/// message to a clinic starts the conversation; new messages arrive live
/// through the chat hub.
abstract class ChatDataSource {
  Future<ApiResult<List<ConversationModel>>> getConversations();

  /// Also marks the received messages as read on the server.
  Future<ApiResult<PagedResponse<MessageModel>>> getMessages(
    String conversationId, {
    required int page,
    required int pageSize,
  });

  Future<ApiResult<StartedConversation>> startConversation(
    String providerProfileId,
    String text, {
    String? attachmentUrl,
  });

  /// The sent message, or null when the server doesn't echo it back.
  Future<ApiResult<MessageModel?>> sendMessage(
    String conversationId,
    String text, {
    String? attachmentUrl,
  });
}

/// The API wants integer ids.
Object _intId(String id) => int.tryParse(id) ?? id;

class ChatDataSourceImpl implements ChatDataSource {
  final DioClient _client;

  ChatDataSourceImpl(this._client);

  @override
  Future<ApiResult<List<ConversationModel>>> getConversations() =>
      _client.request(
        path: ApiService.conversations,
        method: 'GET',
        queryParameters: {'PageNumber': 1, 'PageSize': 100},
        converter:
            (json) =>
                PagedResponse.fromJson(json, ConversationModel.fromJson).items,
        debugLogLabel: 'Chat/conversations',
      );

  @override
  Future<ApiResult<PagedResponse<MessageModel>>> getMessages(
    String conversationId, {
    required int page,
    required int pageSize,
  }) => _client.request(
    path: ApiService.path(ApiService.chatHistory, {'id': conversationId}),
    method: 'GET',
    queryParameters: {'PageNumber': page, 'PageSize': pageSize},
    converter: (json) => PagedResponse.fromJson(json, MessageModel.fromJson),
    debugLogLabel: 'Chat/history',
  );

  @override
  Future<ApiResult<StartedConversation>> startConversation(
    String providerProfileId,
    String text, {
    String? attachmentUrl,
  }) => _client.request(
    path: ApiService.startConversation,
    method: 'POST',
    data: {
      'providerProfileId': _intId(providerProfileId),
      'messageText': text,
      if (attachmentUrl != null) 'attachmentUrl': attachmentUrl,
    },
    converter:
        (json) =>
            StartedConversation.fromData(json is Map ? json['data'] : null),
    debugLogLabel: 'Chat/start',
  );

  @override
  Future<ApiResult<MessageModel?>> sendMessage(
    String conversationId,
    String text, {
    String? attachmentUrl,
  }) => _client.request(
    path: ApiService.sendMessage,
    method: 'POST',
    data: {
      'conversationId': _intId(conversationId),
      'messageText': text,
      if (attachmentUrl != null) 'attachmentUrl': attachmentUrl,
    },
    converter: (json) {
      final data = json is Map ? json['data'] : null;
      if (data is! Map) return null;
      final message = MessageModel.fromJson(Map<String, dynamic>.from(data));
      return message.id.isEmpty ? null : message;
    },
    debugLogLabel: 'Chat/send',
  );
}
