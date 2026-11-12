import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'app_config.dart';

class NetworkService {
  /// =========================
  /// TOKEN
  /// =========================
  static String? getHeaderToken() {
    final prefs = AppConfig().preferences;

    if (prefs != null) {
      final token = prefs.getString(AppConfig().BEARER_TOKEN);

      debugPrint("TOKEN : $token");

      if (token != null && token.isNotEmpty) {
        return "Bearer $token";
      }
    }

    return null;
  }

  /// GET request with optional token
  static Future<dynamic> get(String url, {bool useToken = true}) async {
    try {
      debugPrint("GET TOKEN: ${getHeaderToken()}");
      debugPrint("GET URL: $url");

      final token = getHeaderToken();
      final headers = {
        'Content-Type': 'application/json',
        if (useToken && token != null) 'Authorization': token,
      };

      final response = await http.get(Uri.parse(url), headers: headers);

      debugPrint("GET Response: ${response.body}");

      if (response.statusCode == 200) {
        debugPrint("GET Status: ${response.statusCode}");
        return jsonDecode(response.body);
      } else {
        throw Exception('GET request failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception("GET error: $e");
    }
  }

  /// POST request with optional token

  static Future<dynamic> post(String url, Map<String, dynamic> body,
      {bool useToken = true}) async {
    final client = http.Client();

    try {
      final token = getHeaderToken();

      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (useToken && token != null) 'Authorization': token,
      };

      debugPrint('POST URL: $url');
      debugPrint('POST BODY: $body');
      debugPrint('POST STARTED: ${DateTime.now()}');

      final request = http.Request('POST', Uri.parse(url))
        ..headers.addAll(headers)
        ..body = jsonEncode(body);

      final streamedResponse =
          await client.send(request).timeout(const Duration(seconds: 20));

      final response = await http.Response.fromStream(streamedResponse)
          .timeout(const Duration(seconds: 20));

      debugPrint('POST STATUS: ${response.statusCode}');
      debugPrint('POST RESPONSE: ${response.body}');
      debugPrint('POST FINISHED: ${DateTime.now()}');

      if (streamedResponse.isRedirect) {
        throw Exception(
          'POST redirected: ${response.statusCode}',
        );
      }

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return decoded;
      }

      throw Exception(
        'POST failed with status ${response.statusCode}: '
        '${response.body}',
      );
    } catch (e, stackTrace) {
      debugPrint('POST ERROR: $e');
      debugPrint('POST STACKTRACE: $stackTrace');
      rethrow;
    } finally {
      client.close();
    }
  }
}

// class NetworkService {
//   static Future<dynamic> get(String url) async {
//     try {
//       final response = await http.get(Uri.parse(url));
//       debugPrint("GET $url");
//       debugPrint("Status: ${response.statusCode}");
//       debugPrint("Response: ${response.body}");
//       if (response.statusCode == 200) {
//         return jsonDecode(response.body);
//       } else {
//         throw Exception('GET request failed: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception("GET error: $e");
//     }
//   }
//
//   static Future<dynamic> post(String url, Map<String, dynamic> body) async {
//     try {
//       debugPrint("POST $url");
//       debugPrint("Body: $body");
//       final response = await http.post(
//         Uri.parse(url),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode(body),
//       );
//
//       debugPrint("Status: ${response.statusCode}");
//       debugPrint("Response: ${response.body}");
//
//       if (response.statusCode == 200) {
//         return jsonDecode(response.body);
//       } else {
//         throw Exception('POST request failed: ${response.statusCode}');
//       }
//     } catch (e) {
//       throw Exception("POST error: $e");
//     }
//   }
// }
