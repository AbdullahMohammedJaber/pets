import 'dart:async';

import 'package:pets/core/data/response/chat/chat_model.dart';
import 'package:pets/core/domain/usecase/app_use_cases.dart';
import 'package:pets/core/server/realtime/realtime.dart';
import 'package:pets/core/server/result.dart';
import 'package:pets/core/state/data_state.dart';
import 'package:pets/core/user_case_state/user_case_state.dart';

/// The Messages list, newest first, kept current by the chat hub.
class ConversationsCubit extends DataCubit<List<ConversationModel>> {
  final ChatUseCase _useCase;
  final _subs = <StreamSubscription>[];

  ConversationsCubit({ChatUseCase? useCase, Realtime? realtime})
    : _useCase = useCase ?? UserCaseState().chatUseCase {
    final live = realtime ?? Realtime.instance;
    _subs
      ..add(live.messages.listen(_onMessage))
      // Catches up on what arrived while disconnected.
      ..add(
        live.chatConnected.listen((_) {
          if (state.data != null && !state.isLoading) load();
        }),
      );
  }

  @override
  Future<ApiResult<List<ConversationModel>>> fetch() async {
    final result = await _useCase.getConversations();
    return result.map(
      (list) =>
          List.of(list)
            ..sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt)),
    );
  }

  void _onMessage(MessageModel message) {
    final list = state.data;
    if (list == null) return;
    final index =
        message.conversationId.isEmpty
            ? -1
            : list.indexWhere((c) => c.id == message.conversationId);
    if (index < 0) {
      // A new conversation (or one we can't tell): the server has the rest.
      if (!state.isLoading) load();
      return;
    }
    final c = list[index];
    final counts = !message.isMine && ChatCubit.openChatId != c.id;
    final updated = c.copyWith(
      lastMessage: message.text,
      lastMessageAt: message.sentAt,
      unreadCount: counts ? c.unreadCount + 1 : c.unreadCount,
    );
    setData([updated, ...list.where((x) => x.id != c.id)]);
  }

  /// Clears [id]'s badge when its chat is opened.
  void markRead(String id) {
    final list = state.data;
    if (list == null || !list.any((c) => c.id == id && c.unreadCount > 0)) {
      return;
    }
    setData([
      for (final c in list) c.id == id ? c.copyWith(unreadCount: 0) : c,
    ]);
  }

  @override
  Future<void> close() {
    for (final s in _subs) {
      s.cancel();
    }
    return super.close();
  }
}

/// Messages of one conversation, oldest first. Sent messages show right
/// away (`pending-...`) and are swapped for the server's copy, whether it
/// comes back from REST or through the hub first.
///
/// Opened from a clinic's profile it may have no conversation yet: an
/// existing one with that clinic is looked up, else the first message starts
/// one (`Chat/conversations/start`). While open it's in the conversation's
/// hub room.
class ChatCubit extends DataCubit<List<MessageModel>> {
  static const pageSize = 30;

  /// The conversation on screen, so the Messages list doesn't count its
  /// messages as unread.
  static String? openChatId;

  /// The clinic, when opened from its profile.
  final String? providerProfileId;
  final ChatUseCase _useCase;
  final Realtime _live;
  final _subs = <StreamSubscription>[];
  String? _conversationId;
  int _page = 1;
  bool _hasMore = false;
  bool _loadingOlder = false;
  Timer? _readTimer;

  ChatCubit({
    String? conversationId,
    this.providerProfileId,
    ChatUseCase? useCase,
    Realtime? realtime,
  }) : assert(conversationId != null || providerProfileId != null),
       _useCase = useCase ?? UserCaseState().chatUseCase,
       _live = realtime ?? Realtime.instance {
    _enter(conversationId);
    _subs
      ..add(_live.messages.listen(_onMessage))
      ..add(
        _live.messagesRead
            .where((id) => id == _conversationId)
            .listen((_) => _markMineRead()),
      )
      ..add(
        _live.chatConnected.listen((_) {
          if (state.data != null && !state.isLoading) _catchUp();
        }),
      );
  }

  bool get hasMore => _hasMore;

  /// Sets the conversation once known and joins its room.
  void _enter(String? id) {
    if (id == null || id.isEmpty || id == _conversationId) return;
    _conversationId = id;
    openChatId = id;
    _live.joinConversation(id);
  }

  @override
  Future<ApiResult<List<MessageModel>>> fetch() async {
    if (_conversationId == null) {
      final found = await _findConversation();
      if (!found.isSuccess) return found.map((_) => const <MessageModel>[]);
      _enter(found.data);
      // No chat with this clinic yet: the first message starts it.
      if (_conversationId == null) {
        return ApiResult.success(const <MessageModel>[]);
      }
    }
    // Opening the history also marks the received messages read.
    final result = await _useCase.getMessages(
      _conversationId!,
      page: 1,
      pageSize: pageSize,
    );
    if (!result.isSuccess) return result.map((p) => p.items);
    _page = 1;
    _hasMore = result.data!.hasMore;
    return result.map((p) => _merge(const [], p.items));
  }

  /// The id of an earlier conversation with [providerProfileId] ('' when
  /// none).
  Future<ApiResult<String>> _findConversation() async {
    final result = await _useCase.getConversations();
    return result.map(
      (list) =>
          list
              .where((c) => c.providerProfileId == providerProfileId)
              .firstOrNull
              ?.id ??
          '',
    );
  }

  /// The next page of history, when scrolled to the top.
  Future<void> loadOlder() async {
    final id = _conversationId;
    if (id == null || !_hasMore || _loadingOlder || state.isLoading) return;
    _loadingOlder = true;
    final result = await _useCase.getMessages(
      id,
      page: _page + 1,
      pageSize: pageSize,
    );
    _loadingOlder = false;
    if (isClosed || !result.isSuccess) return;
    _page++;
    _hasMore = result.data!.hasMore;
    setData(_merge(state.data ?? const [], result.data!.items));
  }

  /// Sends [text]; false when it couldn't be delivered (it's removed again).
  Future<bool> send(String text) async {
    final pending = MessageModel(
      id: 'pending-${DateTime.now().microsecondsSinceEpoch}',
      conversationId: _conversationId ?? '',
      text: text,
      isMine: true,
      sentAt: DateTime.now(),
    );
    setData([...?state.data, pending]);
    final MessageModel? sent;
    final bool ok;
    final id = _conversationId;
    if (id != null) {
      final result = await _useCase.sendMessage(id, text);
      ok = result.isSuccess;
      sent = result.data;
    } else {
      final result = await _useCase.startConversation(
        providerProfileId!,
        text,
      );
      ok = result.isSuccess;
      sent = result.data?.message;
      if (ok && !isClosed) {
        final started = result.data?.conversationId ?? '';
        if (started.isNotEmpty) {
          _enter(started);
        } else {
          // The id wasn't in the answer: the inbox has it now.
          final found = await _findConversation();
          if (!isClosed) _enter(found.data);
        }
      }
    }
    if (isClosed) return ok;
    final list = state.data ?? const <MessageModel>[];
    if (!ok) {
      setData([...list.where((m) => m.id != pending.id)]);
      return false;
    }
    if (sent != null) {
      setData(_merge(list.where((m) => m.id != pending.id), [sent]));
    } else {
      // Delivered, but the server didn't return it: keep it until the hub's
      // copy (or the next reload) replaces it.
      setData([
        for (final m in list)
          m.id == pending.id
              ? MessageModel(
                id: 'local-${pending.id}',
                conversationId: _conversationId ?? '',
                text: m.text,
                isMine: true,
                sentAt: m.sentAt,
              )
              : m,
      ]);
    }
    return true;
  }

  bool _isOurs(MessageModel message) {
    final id = _conversationId;
    if (id == null) return false;
    // A payload without the id can only be told apart by its room.
    return message.conversationId.isEmpty || message.conversationId == id;
  }

  void _onMessage(MessageModel message) {
    final list = state.data;
    if (list == null || !_isOurs(message)) return;
    if (message.isMine) {
      // Our own message coming back: replace its local copy.
      final local = list.indexWhere(
        (m) =>
            (m.isPending || m.id.startsWith('local-')) &&
            m.text == message.text,
      );
      if (local >= 0) {
        final rest = [...list]..removeAt(local);
        setData(_merge(rest, [message]));
        return;
      }
    }
    setData(_merge(list, [message]));
    if (!message.isMine) _scheduleRead();
  }

  /// Received while open: reading the history again is what marks it read
  /// (there's no read endpoint). Batched for bursts of messages.
  void _scheduleRead() {
    _readTimer?.cancel();
    _readTimer = Timer(const Duration(seconds: 1), _catchUp);
  }

  /// Reloads the newest page (after a reconnect, or to mark messages read),
  /// keeping what's loaded.
  Future<void> _catchUp() async {
    final id = _conversationId;
    if (id == null || isClosed) return;
    final result = await _useCase.getMessages(id, page: 1, pageSize: pageSize);
    if (isClosed || !result.isSuccess) return;
    setData(_merge(state.data ?? const [], result.data!.items));
  }

  void _markMineRead() {
    final list = state.data;
    if (list == null) return;
    setData([
      for (final m in list)
        m.isMine && !m.isPending ? m.copyWith(isRead: true) : m,
    ]);
  }

  /// [current] plus [incoming], without duplicates (the newer copy wins),
  /// oldest first. A server copy also replaces a local one of the same text.
  static List<MessageModel> _merge(
    Iterable<MessageModel> current,
    Iterable<MessageModel> incoming,
  ) {
    final fresh = [
      for (final m in incoming)
        if (m.id.isNotEmpty) m,
    ];
    final byId = <String, MessageModel>{
      for (final m in current)
        if (!m.id.startsWith('local-') ||
            !fresh.any((f) => f.isMine && f.text == m.text))
          m.id: m,
      for (final m in fresh) m.id: m,
    };
    return byId.values.toList()..sort((a, b) => a.sentAt.compareTo(b.sentAt));
  }

  @override
  Future<void> close() {
    _readTimer?.cancel();
    final id = _conversationId;
    if (id != null) {
      _live.leaveConversation(id);
      if (openChatId == id) openChatId = null;
    }
    for (final s in _subs) {
      s.cancel();
    }
    return super.close();
  }
}
