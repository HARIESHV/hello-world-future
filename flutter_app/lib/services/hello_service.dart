import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Connects the Flutter client to the Express `/api/hello` endpoint.
class HelloService {
  static const String androidEmulatorUrl = 'http://10.0.2.2:5001';

  /// Override for physical devices with:
  /// `--dart-define=API_BASE_URL=http://<your-computer-ip>:5001`
  static String get baseUrl {
    if (kIsWeb) return '';
    return const String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: androidEmulatorUrl,
    );
  }

  static Future<String> fetchGreeting() async {
    final uri = Uri.parse('$baseUrl/api/hello');
    final response = await http.get(uri).timeout(const Duration(seconds: 5));
    if (response.statusCode != 200) {
      throw Exception('API returned ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return data['message'] as String? ?? 'Hello World!';
  }
}
