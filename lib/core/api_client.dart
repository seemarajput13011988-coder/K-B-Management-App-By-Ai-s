import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});
  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Talks to the existing K&B Cloud Functions API. Firestore remains server-only;
/// all authorization continues to be enforced by verified Firebase ID tokens.
class KbApiClient {
  KbApiClient({
    FirebaseAuth? auth,
    http.Client? client,
    this.baseUrl = 'https://asia-south1-kandb-net-sevice.cloudfunctions.net/api',
  })  : _auth = auth ?? FirebaseAuth.instance,
        _client = client ?? http.Client();

  final FirebaseAuth _auth;
  final http.Client _client;
  final String baseUrl;

  Future<Map<String, dynamic>> get(String path) => _send('GET', path);
  Future<Map<String, dynamic>> post(
    String path, [
    Map<String, Object?>? body,
  ]) =>
      _send('POST', path, body);
  Future<Map<String, dynamic>> put(
    String path, [
    Map<String, Object?>? body,
  ]) =>
      _send('PUT', path, body);
  Future<Map<String, dynamic>> delete(String path) =>
      _send('DELETE', path);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, [
    Map<String, Object?>? body,
  ]) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw const ApiException('Please sign in again to continue.');
    }
    final token = await user.getIdToken();
    final uri = Uri.parse(baseUrl).resolve(path);
    final headers = <String, String>{
      'Authorization': 'Bearer $token',
      'Accept': 'application/json',
      if (body != null) 'Content-Type': 'application/json',
      'Cache-Control': 'no-store',
    };

    late http.Response response;
    switch (method) {
      case 'GET':
        response = await _client.get(uri, headers: headers);
      case 'POST':
        response = await _client.post(
          uri,
          headers: headers,
          body: jsonEncode(body ?? <String, Object?>{}),
        );
      case 'PUT':
        response = await _client.put(
          uri,
          headers: headers,
          body: jsonEncode(body ?? <String, Object?>{}),
        );
      case 'DELETE':
        response = await _client.delete(uri, headers: headers);
      default:
        throw ArgumentError.value(method, 'method');
    }

    Map<String, dynamic> data = <String, dynamic>{};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) data = decoded;
    } on FormatException {
      // A non-JSON response is reported below as an HTTP/API error.
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final message = data['error'];
      throw ApiException(
        message is String && message.trim().isNotEmpty
            ? message
            : 'K&B server returned HTTP ${response.statusCode}.',
        statusCode: response.statusCode,
      );
    }
    return data;
  }

  void close() => _client.close();
}
