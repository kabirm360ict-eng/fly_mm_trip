import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../errors/exceptions.dart';
import 'sse_event_model.dart';

/// A client for subscribing to Server-Sent Events (SSE).
class SSEClient {
  static HttpClient? _client;

  static Stream<SSEModel> subscribeToSSE({
    required String url,
    required Map<String, String> header,
    StreamController<SSEModel>? oldStreamController,
    Map<String, dynamic>? body,
  }) {
    StreamController<SSEModel> streamController = StreamController();
    if (oldStreamController != null) {
      streamController = oldStreamController;
    }
    var lineRegex = RegExp(r'^([^:]*)(?::)?(?: )?(.*)?$');
    var currentSSEModel = SSEModel(data: '', id: '', event: '', error: '');
    if (kDebugMode) {
      print("--SUBSCRIBING TO SSE---");
    }

    Future<void> connect() async {
      try {
        _client = HttpClient();
        _client!.connectionTimeout = const Duration(seconds: 30);

        final uri = Uri.parse(url);
        final request = await _client!.getUrl(uri);

        request.persistentConnection = true;
        request.followRedirects = true;

        header.forEach((key, value) {
          request.headers.set(key, value);
        });

        final response = await request.close();

        response
            .transform(const Utf8Decoder())
            .transform(const LineSplitter())
            .listen(
              (dataLine) {
                if (dataLine.isEmpty) {
                  streamController.add(currentSSEModel);
                  currentSSEModel = SSEModel(
                    data: '',
                    id: '',
                    event: '',
                    error: '',
                  );
                  return;
                }

                Match match = lineRegex.firstMatch(dataLine)!;
                var field = match.group(1);
                if (field!.isEmpty) {
                  return;
                }
                var value = '';
                if (field == 'data') {
                  value = dataLine.substring(5);
                } else {
                  value = match.group(2) ?? '';
                }
                switch (field) {
                  case 'event':
                    currentSSEModel.event = value;
                    break;
                  case 'data':
                    currentSSEModel.data =
                        '${currentSSEModel.data ?? ''}$value\n';
                    break;
                  case 'id':
                    currentSSEModel.id = value;
                    break;
                  case 'error':
                    currentSSEModel.error = value;
                    break;
                  case 'retry':
                    currentSSEModel.error = "Try again";
                    break;
                  default:
                    if (kDebugMode) {
                      print('---ERROR1---');
                      print("dataLine: $dataLine");
                    }
                    currentSSEModel.error = "Something went wrong";
                    streamController.add(currentSSEModel);
                }
              },
              onError: (e, s) {
                if (kDebugMode) {
                  print('---ERROR2---');
                  print("e: $e");
                }
                final myError = handleException(e, s);
                currentSSEModel.error = myError.message;
                streamController.add(currentSSEModel);
              },
            );
      } catch (e, ss) {
        if (kDebugMode) {
          print('---ERROR4---');
          print("e: $e");
        }
        final myError = handleException(e, ss);
        currentSSEModel.error = myError.message;
        streamController.add(currentSSEModel);
      }
    }

    connect();

    return streamController.stream;
  }

  /// Unsubscribe from the SSE.
  static void unsubscribeFromSSE() {
    _client?.close(force: true);
  }
}
