import 'package:equatable/equatable.dart';
import 'package:pets/core/server/servise.dart';
import 'package:pets/managment/auth/helper_auth.dart';

/// Response bodies of `api/Chat/*` and the chat hub aren't documented (Swagger
/// only has `SendMessageDto`), so the common spellings are read.
String _str(Map json, List<String> keys) {
  for (final key in keys) {
    final value = json[key];
    if (value != null && value is! Map && '$value'.isNotEmpty) return '$value';
  }
  return '';
}

DateTime? _date(Map json, List<String> keys) {
  final raw = _str(json, keys);
  if (raw.isEmpty) return null;
  // ASP.NET sends UTC times without a zone ("2026-11-08T10:00:00"); treat
  // them as UTC so they're shown in the device's time.
  final hasZone = RegExp(r'(Z|[+-]\d{2}:?\d{2})$').hasMatch(raw);
  return DateTime.tryParse(hasZone ? raw : '${raw}Z')?.toLocal();
}

bool _bool(Map json, List<String> keys) =>
    keys.any((k) => json[k] == true || '${json[k]}'.toLowerCase() == 'true');

/// A chat with a provider, as listed in Messages. [id] is the conversation
/// id that history, sending and the hub's rooms are keyed by.
class ConversationModel extends Equatable {
  final String id;

  /// The clinic it's with, to find an existing chat from a clinic's profile.
  final String providerProfileId;
  final String name;
  final String avatar;
  final String lastMessage;
  final DateTime lastMessageAt;
  final int unreadCount;

  const ConversationModel({
    required this.id,
    this.providerProfileId = '',
    required this.name,
    required this.avatar,
    required this.lastMessage,
    required this.lastMessageAt,
    this.unreadCount = 0,
  });

  factory ConversationModel.fromJson(Map<String, dynamic> json) {
    // The last message may be a plain string or a message object.
    final last = json['lastMessage'];
    final lastMap = last is Map ? Map<String, dynamic>.from(last) : null;
    return ConversationModel(
      id: _str(json, ['conversationId', 'id']),
      // The inbox only sends `otherUserId`, which for clinic 6 matched its
      // providerProfileId (2026-11-09).
      providerProfileId: _str(json, [
        'providerProfileId',
        'providerId',
        'clinicId',
        'otherUserId',
      ]),
      name: _str(json, [
        'otherUserName',
        'fullName',
        'name',
        'userName',
        'clinicName',
        'displayName',
      ]),
      avatar:
          ApiService.fileUrl(
            _str(json, [
              'otherUserAvatar',
              'avatarUrl',
              'avatar',
              'profilePictureUrl',
              'profileImageUrl',
              'imageUrl',
              'logoUrl',
            ]),
          ) ??
          '',
      lastMessage:
          lastMap != null
              ? MessageModel.fromJson(lastMap).text
              : _str(json, [
                'lastMessage',
                'lastMessageText',
                'messageText',
                'text',
              ]),
      lastMessageAt:
          (lastMap != null ? MessageModel.fromJson(lastMap).sentAt : null) ??
          _date(json, [
            'lastMessageDateTime',
            'lastMessageAt',
            'lastMessageDate',
            'lastMessageTime',
            'sentAt',
            'createdAt',
            'updatedAt',
          ]) ??
          DateTime.now(),
      unreadCount:
          int.tryParse(
            _str(json, ['unreadCount', 'unreadMessagesCount', 'unread']),
          ) ??
          0,
    );
  }

  ConversationModel copyWith({
    String? lastMessage,
    DateTime? lastMessageAt,
    int? unreadCount,
  }) => ConversationModel(
    id: id,
    providerProfileId: providerProfileId,
    name: name,
    avatar: avatar,
    lastMessage: lastMessage ?? this.lastMessage,
    lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    unreadCount: unreadCount ?? this.unreadCount,
  );

  @override
  List<Object?> get props => [
    id,
    providerProfileId,
    name,
    avatar,
    lastMessage,
    lastMessageAt,
    unreadCount,
  ];
}

class MessageModel extends Equatable {
  /// Server id, or `pending-...` while a sent message is on its way.
  final String id;

  /// The conversation it belongs to; empty if the payload doesn't say.
  final String conversationId;
  final String senderId;
  final String receiverId;
  final String text;
  final String? attachmentUrl;

  /// Sent by the signed-in user (shown on the end side, in the brand color).
  final bool isMine;
  final DateTime sentAt;
  final bool isRead;

  const MessageModel({
    required this.id,
    required this.text,
    required this.isMine,
    required this.sentAt,
    this.conversationId = '',
    this.senderId = '',
    this.receiverId = '',
    this.attachmentUrl,
    this.isRead = false,
  });

  bool get isPending => id.startsWith('pending-');

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    final senderId = _str(json, ['senderId', 'fromUserId', 'senderUserId']);
    final me = HelperAuth.currentUser?.userId ?? '';
    final isMine =
        json['isMine'] is bool
            ? json['isMine'] as bool
            : json['isSentByMe'] is bool
            ? json['isSentByMe'] as bool
            : senderId.isNotEmpty && senderId == me;
    final attachment = ApiService.fileUrl(
      _str(json, ['attachmentUrl', 'attachment', 'fileUrl']),
    );
    return MessageModel(
      id: _str(json, ['messageId', 'id']),
      conversationId: _str(json, ['conversationId', 'chatId']),
      senderId: senderId,
      receiverId: _str(json, ['receiverId', 'toUserId', 'receiverUserId']),
      text: _str(json, ['messageText', 'text', 'content', 'message', 'body']),
      attachmentUrl: attachment,
      isMine: isMine,
      sentAt:
          _date(json, [
            'sentAt',
            'createdAt',
            'sentDate',
            'timestamp',
            'date',
          ]) ??
          DateTime.now(),
      isRead: _bool(json, ['isRead', 'read', 'isSeen', 'seen']),
    );
  }

  MessageModel copyWith({bool? isRead}) => MessageModel(
    id: id,
    conversationId: conversationId,
    senderId: senderId,
    receiverId: receiverId,
    text: text,
    attachmentUrl: attachmentUrl,
    isMine: isMine,
    sentAt: sentAt,
    isRead: isRead ?? this.isRead,
  );

  @override
  List<Object?> get props => [
    id,
    conversationId,
    text,
    isMine,
    sentAt,
    isRead,
    attachmentUrl,
  ];
}

/// What `POST api/Chat/conversations/start` answers: the new conversation's
/// id (empty if not sent) and the first message when it's echoed back. The
/// shape isn't documented, so `data` may be the id, a conversation or a
/// message.
class StartedConversation {
  final String conversationId;
  final MessageModel? message;

  const StartedConversation({required this.conversationId, this.message});

  factory StartedConversation.fromData(dynamic data) {
    if (data is! Map) {
      return StartedConversation(
        conversationId: data == null || data is List ? '' : '$data',
      );
    }
    final json = Map<String, dynamic>.from(data);
    final nested = json['conversation'];
    final rawMessage = json['message'] ?? json['firstMessage'];
    final messageMap =
        rawMessage is Map
            ? Map<String, dynamic>.from(rawMessage)
            // The data itself is the message.
            : json.containsKey('messageText')
            ? json
            : null;
    final message =
        messageMap != null ? MessageModel.fromJson(messageMap) : null;
    var id = _str(json, ['conversationId']);
    if (id.isEmpty && nested is Map) {
      id = _str(Map<String, dynamic>.from(nested), ['conversationId', 'id']);
    }
    if (id.isEmpty && messageMap == null) id = _str(json, ['id']);
    if (id.isEmpty) id = message?.conversationId ?? '';
    return StartedConversation(
      conversationId: id,
      message: message == null || message.id.isEmpty ? null : message,
    );
  }
}
