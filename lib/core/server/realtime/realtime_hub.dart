import 'dart:async';
import 'dart:developer';

import 'package:flutter/widgets.dart';
import 'package:pets/managment/auth/helper_auth.dart';
import 'package:signalr_netcore/signalr_client.dart';

/// One SignalR hub of the backend, kept connected while [connect]ed: the
/// client's own reconnect covers short drops, and a connection it gives up on
/// (or one lost while the app was in the background) is restarted.
///
/// Handlers are registered once with [on], before or after connecting.
class RealtimeHub {
  final String url;
  final String name;

  RealtimeHub(this.url, {required this.name});

  HubConnection? _hub;
  final _handlers = <String, MethodInvocationFunc>{};

  /// Whether the hub should be connected (between [connect] and
  /// [disconnect]).
  bool _wanted = false;
  Timer? _retry;
  int _attempt = 0;
  AppLifecycleListener? _lifecycle;

  /// Starts and stops run one after another, so a quick
  /// disconnect → connect (e.g. a language restart) can't interleave.
  Future<void> _queue = Future.value();

  bool get isConnected =>
      _hub?.state == HubConnectionState.Connected;

  /// Fires after every (re)connection, e.g. to rejoin groups or catch up on
  /// what was missed while offline.
  VoidCallback? onConnected;

  void on(String event, void Function(List<Object?> args) handler) {
    void wrapped(List<Object?>? args) {
      log('[$name] $event ← $args');
      try {
        handler(args ?? const []);
      } catch (e, s) {
        log('[$name] $event handler failed: $e', stackTrace: s);
      }
    }

    _handlers[event] = wrapped;
    _hub?.on(event, wrapped);
  }

  Future<void> connect() {
    _wanted = true;
    _lifecycle ??= AppLifecycleListener(onResume: _ensureConnected);
    return _enqueue(_start);
  }

  Future<void> disconnect() {
    _wanted = false;
    _retry?.cancel();
    _lifecycle?.dispose();
    _lifecycle = null;
    return _enqueue(_stop);
  }

  /// Calls a hub method; false when not connected or the server refused.
  Future<bool> invoke(String method, [List<Object> args = const []]) async {
    if (!isConnected) return false;
    try {
      await _hub!.invoke(method, args: args);
      return true;
    } catch (e) {
      log('[$name] invoke $method failed: $e');
      return false;
    }
  }

  Future<void> _enqueue(Future<void> Function() op) =>
      _queue = _queue.then((_) => op()).catchError((_) {});

  void _ensureConnected() {
    if (_wanted && !isConnected) _enqueue(_start);
  }

  Future<void> _start() async {
    if (!_wanted || isConnected) return;
    final token = HelperAuth.accessToken;
    if (token == null || token.isEmpty) return;

    final hub = _hub ??= _build();
    if (hub.state != HubConnectionState.Disconnected) return;
    try {
      await hub.start();
      _attempt = 0;
      log('[$name] connected');
      onConnected?.call();
    } catch (e) {
      log('[$name] connect failed: $e');
      _scheduleRetry();
    }
  }

  Future<void> _stop() async {
    final hub = _hub;
    _hub = null;
    if (hub == null) return;
    try {
      await hub.stop();
    } catch (_) {}
    log('[$name] disconnected');
  }

  HubConnection _build() {
    final hub =
        HubConnectionBuilder()
            .withUrl(
              url,
              options: HttpConnectionOptions(
                // Read on every (re)connect, so a new login's token is used.
                accessTokenFactory: () async => HelperAuth.accessToken ?? '',
                requestTimeout: 15000,
              ),
            )
            .withAutomaticReconnect(retryDelays: [0, 2000, 5000, 10000, 30000])
            .build();
    hub.serverTimeoutInMilliseconds = 60000;
    hub.keepAliveIntervalInMilliseconds = 15000;
    _handlers.forEach(hub.on);
    hub.onreconnected(({connectionId}) {
      log('[$name] reconnected');
      onConnected?.call();
    });
    // Called once the automatic reconnect gives up too.
    hub.onclose(({error}) {
      log('[$name] closed: $error');
      if (_wanted) _scheduleRetry();
    });
    return hub;
  }

  void _scheduleRetry() {
    if (!_wanted) return;
    _retry?.cancel();
    final seconds = (5 * (1 << _attempt.clamp(0, 4))).clamp(5, 60);
    _attempt++;
    _retry = Timer(Duration(seconds: seconds), _ensureConnected);
  }
}
