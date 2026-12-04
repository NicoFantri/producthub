import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import '../errors/app_exception.dart' as app_errors;

class ApiClient {
  ApiClient({
    http.Client? client,
    this.timeout = ApiConstants.requestTimeout,
  }) : _client = client ?? http.Client();

  final http.Client _client;
  final Duration timeout;

  static const Map<String, String> _defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<dynamic> get(Uri uri) {
    return _sendRequest(() => _client.get(uri, headers: _defaultHeaders));
  }

  Future<dynamic> post(Uri uri, {required Map<String, dynamic> body}) {
    return _sendRequest(
      () => _client.post(
        uri,
        headers: _defaultHeaders,
        body: jsonEncode(body),
      ),
    );
  }

  Future<dynamic> put(Uri uri, {required Map<String, dynamic> body}) {
    return _sendRequest(
      () => _client.put(
        uri,
        headers: _defaultHeaders,
        body: jsonEncode(body),
      ),
    );
  }

  Future<dynamic> delete(Uri uri) {
    return _sendRequest(() => _client.delete(uri, headers: _defaultHeaders));
  }

  Future<dynamic> _sendRequest(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(timeout);
      return _handleResponse(response);
    } on SocketException {
      throw const app_errors.NetworkException();
    } on TimeoutException {
      throw const app_errors.TimeoutException();
    } on http.ClientException {
      throw const app_errors.NetworkException();
    } on FormatException {
      throw const app_errors.ParseException();
    }
  }

  dynamic _handleResponse(http.Response response) {
    final statusCode = response.statusCode;
    final dynamic decoded = _tryDecodeBody(response.body);

    if (statusCode >= 200 && statusCode < 300) {
      if (decoded == null && response.body.trim().isNotEmpty) {
        throw const app_errors.ParseException();
      }
      return decoded;
    }

    final serverMessage = _extractErrorMessage(decoded);

    if (statusCode == 404) {
      throw app_errors.NotFoundException(
        serverMessage ?? 'The requested resource was not found.',
      );
    }

    if (statusCode >= 500) {
      throw app_errors.ServerException(
        serverMessage ?? 'Server error ($statusCode). Please try again later.',
        statusCode: statusCode,
      );
    }

    throw app_errors.ServerException(
      serverMessage ?? 'Request failed with status code $statusCode.',
      statusCode: statusCode,
    );
  }

  dynamic _tryDecodeBody(String body) {
    if (body.trim().isEmpty) return null;
    return jsonDecode(body);
  }

  String? _extractErrorMessage(dynamic decoded) {
    if (decoded is Map<String, dynamic>) {
      final message = decoded['message'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }

  void dispose() {
    _client.close();
  }
}
