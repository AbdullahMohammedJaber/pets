import 'dart:async';

import 'package:pets/core/data/response/chat/chat_model.dart';
import 'package:pets/core/data/response/notification/notification_model.dart';
import 'package:pets/core/server/realtime/realtime_hub.dart';
import 'package:pets/core/server/servise.dart';
import 'package:pets/managment/auth/helper_auth.dart';

/// The backend's SignalR hubs, connected while the user is signed in (see
/// `MainShell`). Screens listen to the streams below.
///
/// Messages are sent through REST (`POST api/Chat`); the chat hub only
/// delivers them. An open chat joins its conversation's room
/// ([joinConversation]) and leaves it when closed. Payloads aren't
/// documented, so the first map argument is parsed with the same tolerant
/// models as the REST responses.
class Realtime {
  Realtime._() {
    chatHub
      ..on('ReceiveMessage', (args) {
        final map = _firstMap(args);
        if (map != null) _messages.add(MessageModel.fromJson(map));
      })
      ..on('MessagesRead', (args) {
        final id = _conversationId(args);
        if (id != null) _reads.add(id);
      })
      ..onConnected = () {
        // A new connection isn't in any room yet.
        for (final id in _joined) {
          _invokeRoom('JoinConversation', id);
        }
        _chatConnected.add(null);
      };

    notificationsHub.on('ReceiveNotification', (args) {
      final map = _firstMap(args);
      if (map != null) {
        _notifications.add(NotificationModel.fromJson(map));
      } else if (args.isNotEmpty) {
        // Plain `(title, body)` arguments.
        _notifications.add(
          NotificationModel(
            id: 'live-${DateTime.now().microsecondsSinceEpoch}',
            title: '${args.first ?? ''}',
            body: args.length > 1 ? '${args[1] ?? ''}' : '',
            createdAt: DateTime.now(),
          ),
        );
      }
    });
  }

  static final Realtime instance = Realtime._();

  final chatHub = RealtimeHub(ApiService.chatHub, name: 'ChatHub');
  final notificationsHub = RealtimeHub(
    ApiService.notificationsHub,
    name: 'NotificationsHub',
  );

  final _messages = StreamController<MessageModel>.broadcast();
  final _reads = StreamController<String>.broadcast();
  final _notifications = StreamController<NotificationModel>.broadcast();
  final _chatConnected = StreamController<void>.broadcast();

  /// New messages, sent or received by the signed-in user.
  Stream<MessageModel> get messages => _messages.stream;

  /// Id of the conversation whose messages the other side read.
  Stream<String> get messagesRead => _reads.stream;

  /// Conversations whose rooms we're in, rejoined after a reconnect.
  final _joined = <String>{};

  /// Enters [conversationId]'s room, for when its chat is opened.
  void joinConversation(String conversationId) {
    if (useMockChat || conversationId.isEmpty) return;
    if (_joined.add(conversationId)) {
      _invokeRoom('JoinConversation', conversationId);
    }
  }

  /// Leaves [conversationId]'s room, for when its chat is closed.
  void leaveConversation(String conversationId) {
    if (_joined.remove(conversationId)) {
      _invokeRoom('LeaveConversation', conversationId);
    }
  }

  /// Joining needs a connection; a closed one rejoins in `onConnected`.
  void _invokeRoom(String method, String id) =>
      chatHub.invoke(method, [int.tryParse(id) ?? id]);

  Stream<NotificationModel> get notifications => _notifications.stream;

  /// Each (re)connection of the chat hub: messages sent while offline only
  /// show up after a reload.
  Stream<void> get chatConnected => _chatConnected.stream;

  Future<void> connect() async {
    if (useMockChat || !HelperAuth.isLoggedIn) return;
    await Future.wait([chatHub.connect(), notificationsHub.connect()]);
  }

  Future<void> disconnect() =>
      Future.wait([chatHub.disconnect(), notificationsHub.disconnect()]);

  static Map<String, dynamic>? _firstMap(List<Object?> args) {
    for (final arg in args) {
      if (arg is Map) return Map<String, dynamic>.from(arg);
    }
    return null;
  }

  /// The conversation that was read: `conversationId` of a map, else the
  /// first plain argument. Null when we're the reader (not a receipt for us).
  static String? _conversationId(List<Object?> args) {
    final me = HelperAuth.currentUser?.userId;
    final map = _firstMap(args);
    final reader = map?['readerId'] ?? map?['readByUserId'];
    if (reader != null && '$reader' == me) return null;
    final value =
        map?['conversationId'] ??
        map?['chatId'] ??
        args.firstWhere((a) => a != null && a is! Map, orElse: () => null);
    final id = value == null ? '' : '$value';
    return id.isEmpty ? null : id;
  }
}
