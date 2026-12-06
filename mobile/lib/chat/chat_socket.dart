import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/io.dart';

import '../core/api.dart';
import '../core/api/generated/api.dart';

// >------------------------------------------------------------------- Constants
const _firstRetry = Duration(seconds: 1);
const _maxRetry = Duration(seconds: 30);
// Without pings a connection dropped by the network looks open forever and receives nothing.
const _ping = Duration(seconds: 15);

/// New messages to or from the signed-in user, pushed by the backend.
/// A null event means the socket came back after a drop: messages may have been missed, refetch.
final chatSocketProvider = Provider<Stream<MessageOut?>>((ref) {
  final token = ref.watch(tokenProvider);
  final baseUrl = ref.watch(baseUrlProvider);
  final events = StreamController<MessageOut?>.broadcast();
  if (token == null) return events.stream;
  var closed = false;
  IOWebSocketChannel? channel;
  ref.onDispose(() {
    closed = true;
    channel?.sink.close();
    events.close();
  });
  void emit(MessageOut? message) => closed ? null : events.add(message);

  Future<void> run() async {
    var delay = _firstRetry;
    var dropped = false;
    while (!closed) {
      try {
        channel = IOWebSocketChannel.connect(socketUri(baseUrl, token), pingInterval: _ping);
        await channel!.ready;
        debugPrint('chat socket: connected');
        if (dropped) emit(null);
        delay = _firstRetry;
        await for (final data in channel!.stream) {
          emit(MessageOut.fromJson(jsonDecode(data as String) as Map<String, Object?>));
        }
        debugPrint('chat socket: closed (${channel!.closeCode} ${channel!.closeReason})');
      } catch (e) {
        debugPrint('chat socket: $e');
      }
      dropped = true;
      if (closed) return;
      await Future<void>.delayed(delay);
      delay = delay * 2 > _maxRetry ? _maxRetry : delay * 2;
    }
  }

  run();
  return events.stream;
});

/// ws(s)://host/chats/ws?token=… for the configured API.
Uri socketUri(String baseUrl, String token) {
  final base = Uri.parse(baseUrl);
  return base.replace(scheme: base.scheme == 'https' ? 'wss' : 'ws', path: '/chats/ws', queryParameters: {'token': token});
}
