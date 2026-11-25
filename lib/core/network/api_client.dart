import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env_config.dart';

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Map<String, String> _buildHeaders({String? token}) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  Uri _buildUri(String endpoint, [Map<String, dynamic>? queryParams]) {
    final uri = Uri.parse('${EnvConfig.apiUrl}$endpoint');
    return queryParams != null
        ? uri.replace(queryParameters: queryParams)
        : uri;
  }

  Future<http.Response> get(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    String? token,
  }) {
    return _client.get(
      _buildUri(endpoint, queryParams),
      headers: _buildHeaders(token: token),
    );
  }

  Future<http.Response> post(String endpoint, {Object? body, String? token}) {
    return _client.post(
      _buildUri(endpoint),
      headers: _buildHeaders(token: token),
      body: body != null ? jsonEncode(body) : null,
    );
  }

  Future<http.Response> put(String endpoint, {Object? body, String? token}) {
    return _client.put(
      _buildUri(endpoint),
      headers: _buildHeaders(token: token),
      body: body != null ? jsonEncode(body) : null,
    );
  }

  Future<http.Response> patch(String endpoint, {Object? body, String? token}) {
    return _client.patch(
      _buildUri(endpoint),
      headers: _buildHeaders(token: token),
      body: body != null ? jsonEncode(body) : null,
    );
  }

  Future<http.Response> delete(String endpoint, {String? token}) {
    return _client.delete(
      _buildUri(endpoint),
      headers: _buildHeaders(token: token),
    );
  }
}
