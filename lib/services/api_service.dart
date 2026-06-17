// services/api_service.dart
// HTTP client yang hit Python Flask backend.
// Ganti BASE_URL dengan URL ngrok kamu saat testing.

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/scan_result.dart';

class ApiService {
  // ── Ganti dengan URL ngrok kamu ──────────────────────────
  // Contoh: 'https://abc123.ngrok.io'
  // Local network: 'http://192.168.1.x:5000'
  static String baseUrl = 'http://10.0.2.2:5000'; // default emulator Android

  static const Duration _timeout = Duration(seconds: 90);

  // ── Health check ─────────────────────────────────────────
  static Future<bool> checkHealth() async {
    try {
      final resp = await http
          .get(Uri.parse('$baseUrl/api/health'))
          .timeout(_timeout);
      return resp.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ── Run scan ─────────────────────────────────────────────
  static Future<ScanResult> runScan(String url) async {
    final uri = Uri.parse('$baseUrl/api/scan');

    final resp = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'url': url, 'authorized': true}),
        )
        .timeout(_timeout);

    final body = jsonDecode(resp.body) as Map<String, dynamic>;

    if (resp.statusCode != 200) {
      throw Exception(body['error'] ?? 'Server error ${resp.statusCode}');
    }

    if (body.containsKey('error')) {
      throw Exception(body['error']);
    }

    return ScanResult.fromJson(body);
  }

  // ── Get audit log dari backend ────────────────────────────
  static Future<List<Map<String, dynamic>>> getAuditLog() async {
    final resp = await http
        .get(Uri.parse('$baseUrl/api/audit'))
        .timeout(_timeout);
    final list = jsonDecode(resp.body) as List;
    return list.cast<Map<String, dynamic>>();
  }
}
