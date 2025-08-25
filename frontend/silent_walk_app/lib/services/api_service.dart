import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static Future<Map<String, dynamic>> post(String url, Map<String, dynamic> body, {String? token}) async {
    final resp = await http.post(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    final text = resp.body.isNotEmpty ? resp.body : '{}';
    return jsonDecode(text) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> get(String url, {String? token}) async {
    final resp = await http.get(Uri.parse(url), headers: {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    });
    final text = resp.body.isNotEmpty ? resp.body : '{}';
    return jsonDecode(text) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> patch(String url, Map<String, dynamic> body, {String? token}) async {
    final resp = await http.patch(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        if (token != null) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode(body),
    );
    final text = resp.body.isNotEmpty ? resp.body : '{}';
    return jsonDecode(text) as Map<String, dynamic>;
  }
}
