import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../config/app_config.dart';
import 'sentry_api_client.dart';

class LiveUpdatesClient {
  LiveUpdatesClient(this._apiClient);

  final SentryApiClient _apiClient;
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  final StreamController<String> _topicController =
      StreamController<String>.broadcast();
  bool _isConnected = false;

  Stream<String> get topics => _topicController.stream;
  bool get isConnected => _isConnected;

  Future<void> connect() async {
    if (!AppConfig.useApi) return;
    if (_isConnected) return;

    try {
      final ticketData = await _apiClient.post<Map<String, dynamic>>(
        '/api/v1/me/live-ticket',
        (d) => Map<String, dynamic>.from(d! as Map),
      );
      final ticket = ticketData['ticket'] as String?;
      final protocol = ticketData['protocol'] as String? ?? 'sentry.live.v1';
      final path = ticketData['path'] as String? ?? '/api/v1/ws/updates';
      if (ticket == null || ticket.isEmpty) return;

      final uri = Uri.parse('${AppConfig.wsBaseUrlFor(_apiClient.baseUrl)}$path');
      _channel = WebSocketChannel.connect(
        uri,
        protocols: [protocol, 'ticket.$ticket'],
      );
      _isConnected = true;

      _sub = _channel!.stream.listen(
        (raw) {
          if (raw is! String) return;
          try {
            final decoded = jsonDecode(raw);
            if (decoded is! Map<String, dynamic>) return;
            final type = decoded['type'] as String?;
            if (type == 'ping') {
              _channel?.sink.add(jsonEncode(const {'type': 'pong'}));
            } else if (type == 'event') {
              final topic = decoded['topic'] as String?;
              if (topic != null && !_topicController.isClosed) {
                _topicController.add(topic);
              }
            }
          } catch (_) {
            // Ignore malformed socket frames
          }
        },
        onError: (_) {
          _cleanupSocket();
        },
        onDone: () {
          _cleanupSocket();
        },
      );
    } catch (_) {
      // Gracefully fall back to polling when WebSocket or ticket fails
      _cleanupSocket();
    }
  }

  void _cleanupSocket() {
    _isConnected = false;
    _sub?.cancel();
    _sub = null;
    _channel = null;
  }

  Future<void> disconnect() async {
    _isConnected = false;
    await _sub?.cancel();
    _sub = null;
    await _channel?.sink.close();
    _channel = null;
  }

  Future<void> dispose() async {
    await disconnect();
    await _topicController.close();
  }
}
