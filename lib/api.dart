// lib/api.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class Api {
  // Update with your backend IP/domain
  static const String BASE_URL = "http://192.168.1.193:8080";

  static Map<String, String> _jsonHeaders({String? token}) {
    final headers = {"Content-Type": "application/json"};
    if (token != null && token.isNotEmpty) {
      headers["Authorization"] = "Bearer $token";
    }
    return headers;
  }

  static Future<http.Response> sendOtp(String email) {
    final uri = Uri.parse("$BASE_URL/auth/send-otp");
    return http
        .post(uri,
        headers: _jsonHeaders(),
        body: jsonEncode({"email": email}))
        .timeout(const Duration(seconds: 10));
  }

  /// Expects: { "token": "...", "name": "...", "email": "..." }
  static Future<http.Response> verifyOtp(String email, String otp) {
    final uri = Uri.parse("$BASE_URL/auth/verify-otp");
    return http
        .post(uri,
        headers: _jsonHeaders(),
        body: jsonEncode({"email": email, "otp": otp}))
        .timeout(const Duration(seconds: 10));
  }

  static Future<http.Response> getProfile(String token) {
    final uri = Uri.parse("$BASE_URL/auth/profile");
    return http
        .get(uri, headers: _jsonHeaders(token: token))
        .timeout(const Duration(seconds: 10));
  }

  /// Optional — Sync settings to backend
  static Future<http.Response> updateSettings({
    required String token,
    required bool darkTheme,
    required String keyboardColor,
  }) {
    final uri = Uri.parse("$BASE_URL/settings/update");
    return http
        .post(uri,
        headers: _jsonHeaders(token: token),
        body: jsonEncode({
          "darkTheme": darkTheme,
          "keyboardColor": keyboardColor,
        }))
        .timeout(const Duration(seconds: 10));
  }
}
