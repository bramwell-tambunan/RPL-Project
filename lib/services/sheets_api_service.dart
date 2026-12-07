import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// HTTP client lintas platform (Android & Web/Edge) untuk berkomunikasi
/// dengan Google Apps Script Web App.
class SheetsApiService {
  static const String baseUrl =
      'https://script.google.com/macros/s/AKfycby4Nfd1zbfSG3x4u_h6wtSbye5lney9SSFL3RnM1i3wGwE_BRlvTSv3FW2GXQepy4a5/exec';

  static const Duration _timeout = Duration(seconds: 45);

  static Future<Map<String, dynamic>> get(
    String action, {
    Map<String, String>? queryParams,
  }) async {
    final uri = Uri.parse(baseUrl).replace(
      queryParameters: {
        'action': action,
        ...?queryParams,
      },
    );

    try {
      debugPrint('[SheetsAPI] GET $uri');
      final response = await http.get(uri).timeout(_timeout);
      debugPrint('[SheetsAPI] GET status=${response.statusCode}');
      return _parseJsonResponse(response);
    } on TimeoutException {
      throw Exception('Koneksi ke server spreadsheet melebihi batas waktu.');
    } on http.ClientException catch (e) {
      throw Exception('Gagal terhubung ke server: ${e.message}');
    }
  }

  static Future<Map<String, dynamic>> post(
    String action,
    Map<String, dynamic> data,
  ) async {
    final uri = Uri.parse(baseUrl);
    final payload = jsonEncode({
      'action': action,
      'data': data,
    });

    try {
      debugPrint('[SheetsAPI] POST $action -> $uri');
      // Gunakan text/plain agar browser (Edge/Chrome) tidak mengirim
      // preflight OPTIONS yang tidak didukung Google Apps Script.
      final response = await http
          .post(
            uri,
            headers: const {
              'Content-Type': 'text/plain; charset=utf-8',
            },
            body: payload,
          )
          .timeout(_timeout);
      debugPrint('[SheetsAPI] POST status=${response.statusCode}');

      // Pada Android/IO, Apps Script membalas POST dengan 302 redirect.
      if (response.statusCode >= 300 && response.statusCode < 400) {
        final location = response.headers['location'];
        if (location != null && location.isNotEmpty) {
          final redirected =
              await http.get(Uri.parse(location)).timeout(_timeout);
          return _parseJsonResponse(redirected);
        }
      }

      return _parseJsonResponse(response);
    } on TimeoutException {
      throw Exception('Koneksi ke server spreadsheet melebihi batas waktu.');
    } on http.ClientException catch (e) {
      throw Exception('Gagal terhubung ke server: ${e.message}');
    }
  }

  static Map<String, dynamic> _parseJsonResponse(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(
        'Server mengembalikan status ${response.statusCode}.',
      );
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw Exception(
        'Respon Apps Script bukan JSON valid. Pastikan Deployment disetel "Who has access: Anyone".',
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Format respon server tidak sesuai.');
    }

    if (decoded['status'] == 'error') {
      throw Exception(
        decoded['message']?.toString() ?? 'Terjadi kesalahan pada spreadsheet.',
      );
    }

    return decoded;
  }
}
