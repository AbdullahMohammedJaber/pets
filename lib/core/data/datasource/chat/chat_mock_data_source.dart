import 'package:pets/core/data/datasource/chat/chat_data_source.dart';
import 'package:pets/core/data/datasource/mock/mock_store.dart';
import 'package:pets/core/data/response/chat/chat_model.dart';
import 'package:pets/core/data/response/common/paged_response.dart';
import 'package:pets/core/server/result.dart';

class ChatMockDataSource implements ChatDataSource {
  final _store = MockStore.instance;

  @override
  Future<ApiResult<List<ConversationModel>>> getConversations() =>
      MockStore.ok(List.of(_store.conversations));

  @override
  Future<ApiResult<PagedResponse<MessageModel>>> getMessages(
    String conversationId, {
    required int page,
    required int pageSize,
  }) => MockStore.ok(
    PagedResponse(
      items: page == 1 ? List.of(_store.messagesOf(conversationId)) : const [],
      pageNumber: page,
      totalPages: 1,
    ),
  );

  @override
  Future<ApiResult<StartedConversation>> startConversation(
    String providerProfileId,
    String text, {
    String? attachmentUrl,
  }) {
    final provider = _store.providers.firstWhere(
      (p) => p.id == providerProfileId,
    );
    final id = 'c${_store.nextId()}';
    final message = _message(id, text);
    _store.messages[id] = [message];
    _store.conversations.add(
      ConversationModel(
        id: id,
        providerProfileId: providerProfileId,
        name: provider.name,
        avatar: provider.image,
        lastMessage: text,
        lastMessageAt: message.sentAt,
      ),
    );
    return MockStore.ok(StartedConversation(conversationId: id, message: message));
  }

  @override
  Future<ApiResult<MessageModel?>> sendMessage(
    String conversationId,
    String text, {
    String? attachmentUrl,
  }) {
    final message = _message(conversationId, text);
    _store.messagesOf(conversationId).add(message);
    return MockStore.ok(message);
  }

  MessageModel _message(String conversationId, String text) => MessageModel(
    id: _store.nextId(),
    conversationId: conversationId,
    text: text,
    isMine: true,
    sentAt: DateTime.now(),
  );
}
