import 'package:pets/core/data/datasource/chat/chat_data_source.dart';
import 'package:pets/core/data/response/chat/chat_model.dart';
import 'package:pets/core/data/response/common/paged_response.dart';
import 'package:pets/core/server/result.dart';

abstract class ChatRepo {
  Future<ApiResult<List<ConversationModel>>> getConversations();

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

  Future<ApiResult<MessageModel?>> sendMessage(
    String conversationId,
    String text, {
    String? attachmentUrl,
  });
}

class ChatRepoImpl implements ChatRepo {
  final ChatDataSource _dataSource;

  ChatRepoImpl(this._dataSource);

  @override
  Future<ApiResult<List<ConversationModel>>> getConversations() =>
      _dataSource.getConversations();

  @override
  Future<ApiResult<PagedResponse<MessageModel>>> getMessages(
    String conversationId, {
    required int page,
    required int pageSize,
  }) =>
      _dataSource.getMessages(conversationId, page: page, pageSize: pageSize);

  @override
  Future<ApiResult<StartedConversation>> startConversation(
    String providerProfileId,
    String text, {
    String? attachmentUrl,
  }) => _dataSource.startConversation(
    providerProfileId,
    text,
    attachmentUrl: attachmentUrl,
  );

  @override
  Future<ApiResult<MessageModel?>> sendMessage(
    String conversationId,
    String text, {
    String? attachmentUrl,
  }) => _dataSource.sendMessage(
    conversationId,
    text,
    attachmentUrl: attachmentUrl,
  );
}
