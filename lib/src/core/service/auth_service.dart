import 'dart:convert';
import 'package:http/http.dart' as http;

import '../api/api_config.dart';

class AuthResult {
  final String token;
  final int custId;

  AuthResult({required this.token, required this.custId});
}

class AuthService {
  static Future<AuthResult> login({
    required String username,
    required String password,
  }) async {
    if (ApiConfig.demoMode) {
      return AuthResult(token: 'demo-token', custId: 1);
    }

    final res = await http.post(
      Uri.parse(ApiConfig.login),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Login failed (${res.statusCode})');
    }

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    final token = (data['token'] ?? '') as String;
    final custIdDynamic = data['custID'] ?? data['custId'] ?? data['id'];

    final custId = custIdDynamic is int
        ? custIdDynamic
        : int.tryParse('$custIdDynamic') ?? 0;

    if (token.isEmpty || custId == 0) {
      throw Exception('Invalid login response');
    }

    return AuthResult(token: token, custId: custId);
  }

  static Future<void> register({
    required String username,
    required String password,
    required String email,
  }) async {
    if (ApiConfig.demoMode) return;

    final res = await http.post(
      Uri.parse(ApiConfig.register),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(
          {'username': username, 'password': password, 'email': email}),
    );

    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw Exception('Register failed (${res.statusCode})');
    }
  }
}
