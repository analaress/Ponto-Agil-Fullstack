import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:interface_test/core/config/api_config.dart';
import 'package:interface_test/core/extensions/string_extensions.dart';
import 'package:interface_test/core/network/api_exception.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<T> get<T>(String path, {Map<String, String>? query}) {
    return _send<T>('GET', path, query: query);
  }

  Future<T> post<T>(String path, {Map<String, dynamic>? body}) {
    return _send<T>('POST', path, body: body);
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final base = Uri.parse(apiBaseUrl);
    return base.replace(
      path: '${base.path}${path.startsWith('/') ? path : '/$path'}',
      queryParameters: query,
    );
  }

  Future<T> _send<T>(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
  }) async {
    final request = http.Request(method, _uri(path, query));
    request.headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }

    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);
    final responseBody =
        response.body.isBlank ? null : jsonDecode(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _extractErrorMessage(responseBody) ??
            'Erro ${response.statusCode} ao chamar $path.',
      );
    }

    return responseBody as T;
  }

  String? _extractErrorMessage(Object? body) {
    if (body is Map<String, dynamic>) {
      final message = body['message'] ?? body['error'];
      if (message is String && message.isNotEmpty) return message;
    }
    return null;
  }
}
