import 'package:flutter/foundation.dart';
import 'flutter_client_sse.dart';
import 'sse_event_model.dart';

class SSEService {
  Stream<SSEModel>? _client;

  Stream<SSEModel>? listenToSSE({
    required String url,
    Map<String, String>? headers,
  }) {
    if (kDebugMode) {
      print("🔗 Connecting to SSE: $url");
    }
    try {
      final headerMap = {
        "Accept": "text/event-stream",
        "Cache-Control": "no-cache",
        "Connection": "keep-alive",
        "X-Accel-Buffering": "no",
        "User-Agent":
            "Mozilla/5.0 (iPhone; CPU iPhone OS 16_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/16.6 Mobile/15E148 Safari/604.1",
        ...?headers,
      };
      _client = SSEClient.subscribeToSSE(url: url, header: headerMap);

      return _client?.map((sseModel) {
        return sseModel;
      });
    } catch (e, k) {
      if (kDebugMode) {
        print("Exception: $e \n Exception Line: $k");
      }
      return null;
    }
  }

  static void closeConnection() {
    SSEClient.unsubscribeFromSSE();
  }
}
