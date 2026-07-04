import 'dart:convert';

import 'package:http/http.dart' as http;

class ProgressSyncConfig {
  static final endpoint = Uri.parse(
    'https://bear.daliqx.com/progress/kana-course',
  );

  static const apiKey = '1YxMjs5FxwhcnJvI2cqTzgecdpCTgOhUciCNvs8U1ks';
}

class ProgressSyncException implements Exception {
  final String message;

  const ProgressSyncException(this.message);

  @override
  String toString() => message;
}

class RemoteProgressSnapshot {
  final bool exists;
  final Map<String, dynamic>? payload;
  final DateTime? updatedAt;

  const RemoteProgressSnapshot({
    required this.exists,
    required this.payload,
    required this.updatedAt,
  });

  factory RemoteProgressSnapshot.fromJson(Map<String, dynamic> json) {
    final payload = json['payload'];
    final updatedAt = json['updatedAt'];
    return RemoteProgressSnapshot(
      exists: json['exists'] as bool? ?? false,
      payload: payload is Map<String, dynamic> ? payload : null,
      updatedAt: updatedAt is String ? DateTime.tryParse(updatedAt) : null,
    );
  }
}

abstract class ProgressSyncClient {
  Future<RemoteProgressSnapshot> fetch();
  Future<RemoteProgressSnapshot> replace(Map<String, dynamic> payload);
}

class HttpProgressSyncClient implements ProgressSyncClient {
  final http.Client _client;
  final Uri _endpoint;
  final String _apiKey;

  HttpProgressSyncClient(
    this._client, {
    Uri? endpoint,
    String apiKey = ProgressSyncConfig.apiKey,
  }) : _endpoint = endpoint ?? ProgressSyncConfig.endpoint,
       _apiKey = apiKey;

  @override
  Future<RemoteProgressSnapshot> fetch() async {
    final response = await _client.get(_endpoint, headers: _headers);
    return _parseResponse(response);
  }

  @override
  Future<RemoteProgressSnapshot> replace(Map<String, dynamic> payload) async {
    final response = await _client.put(
      _endpoint,
      headers: _headers,
      body: jsonEncode(payload),
    );
    return _parseResponse(response);
  }

  Map<String, String> get _headers => {
    'content-type': 'application/json',
    'x-progress-key': _apiKey,
  };

  RemoteProgressSnapshot _parseResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ProgressSyncException('同步服务返回 ${response.statusCode}');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      throw const ProgressSyncException('同步服务返回格式无效');
    }

    return RemoteProgressSnapshot.fromJson(decoded);
  }
}
