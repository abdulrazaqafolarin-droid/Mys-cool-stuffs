import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'app_config.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Minimal GET client for the recovered MySchool contract.
///
/// Every request adds `device_type=mobile`; callers may add `source=mobile`.
/// The server wraps most responses in `{status, message, data}`. Some legacy
/// endpoints return a bare integer or array, so [getData] returns `dynamic`.
class ApiClient {
  ApiClient({
    http.Client? client,
    this.baseUrl = AppConfig.baseUrl,
    this.timeout = AppConfig.requestTimeout,
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final Duration timeout;
  final http.Client _client;

  Future<Map<String, dynamic>> getObject(
    String path, [
    Map<String, String>? query,
  ]) async {
    final data = await getData(path, query);
    if (data is Map<String, dynamic>) return data;
    if (data is Map) return Map<String, dynamic>.from(data);
    throw ApiException('Expected an object from $path');
  }

  Future<List<dynamic>> getList(
    String path, [
    Map<String, String>? query,
  ]) async {
    final data = await getData(path, query);
    if (data is List) return data;
    throw ApiException('Expected a list from $path');
  }

  Future<dynamic> getData(
    String path, [
    Map<String, String>? query,
  ]) async {
    final params = <String, String>{
      'device_type': AppConfig.deviceType,
      ...?query,
    };
    final uri = Uri.parse(baseUrl).replace(path: path, queryParameters: params);

    late http.Response response;
    try {
      response = await _client.get(uri).timeout(timeout);
    } on TimeoutException {
      throw ApiException('The server took too long to respond.');
    } catch (e) {
      throw ApiException('Network error: $e');
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        'Server returned ${response.statusCode}.',
        statusCode: response.statusCode,
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw ApiException('The server returned an invalid response.');
    }

    if (decoded is Map) {
      final map = Map<String, dynamic>.from(decoded);
      final status = map['status']?.toString();
      if (status != null && status != '1' && status != 'true') {
        throw ApiException(
          (map['message'] ?? 'Request failed').toString(),
          statusCode: response.statusCode,
        );
      }
      return map.containsKey('data') ? map['data'] : map;
    }
    return decoded;
  }
}
