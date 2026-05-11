import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../core/constants/api.dart';
import 'storage_service.dart';

/// WebSocket Service — real-time chat + notification
/// ใช้งาน: WsService.instance.connect() หลัง login
///          WsService.instance.messageStream เพื่อรับ events

class WsService {
  WsService._();
  static final WsService instance = WsService._();

  WebSocketChannel? _channel;
  Timer? _pingTimer;
  Timer? _reconnectTimer;
  int    _reconnectDelay = 3; // seconds

  // Stream controllers
  final _chatController  = StreamController<Map<String, dynamic>>.broadcast();
  final _notifController = StreamController<Map<String, dynamic>>.broadcast();

  Stream<Map<String, dynamic>> get chatStream  => _chatController.stream;
  Stream<Map<String, dynamic>> get notifStream => _notifController.stream;

  bool get isConnected =>
      _channel != null &&
      _channel!.closeCode == null;

  // ── Connect ─────────────────────────────────────────────────────
  Future<void> connect() async {
    final token = await StorageService.getAccessToken();
    if (token == null) return;

    try {
      _channel = WebSocketChannel.connect(
        Uri.parse('${Api.wsUrl}?token=$token'),
      );

      _channel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone:  _onDone,
        cancelOnError: false,
      );

      _startPing();
      _reconnectDelay = 3; // reset on success
    } catch (e) {
      _scheduleReconnect();
    }
  }

  // ── Disconnect ───────────────────────────────────────────────────
  void disconnect() {
    _pingTimer?.cancel();
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _channel = null;
  }

  // ── Message Handler ──────────────────────────────────────────────
  void _onMessage(dynamic raw) {
    try {
      final msg = jsonDecode(raw as String) as Map<String, dynamic>;
      final type = msg['type'] as String?;

      switch (type) {
        case 'chat_message':
          _chatController.add(msg);
          break;
        case 'notification':
          _notifController.add(msg);
          break;
        case 'connected':
        case 'pong':
          break; // heartbeat ปกติ
        default:
          break;
      }
    } catch (_) {}
  }

  void _onError(Object err) {
    _scheduleReconnect();
  }

  void _onDone() {
    // close code 4001 = token invalid → ไม่ reconnect
    final code = _channel?.closeCode;
    if (code == 4001) {
      disconnect();
      return;
    }
    _scheduleReconnect();
  }

  // ── Ping / Reconnect ─────────────────────────────────────────────
  void _startPing() {
    _pingTimer?.cancel();
    _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (isConnected) {
        _channel!.sink.add(jsonEncode({'type': 'ping'}));
      }
    });
  }

  void _scheduleReconnect() {
    _pingTimer?.cancel();
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(seconds: _reconnectDelay), () async {
      _reconnectDelay = (_reconnectDelay * 2).clamp(3, 60); // exponential backoff
      await connect();
    });
  }

  void dispose() {
    disconnect();
    _chatController.close();
    _notifController.close();
  }
}
