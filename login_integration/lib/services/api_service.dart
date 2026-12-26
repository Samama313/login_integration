import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/constants.dart';

class ApiService {
  static const String baseUrl = 'http://$ipAddress:3000/api';

  static Future<Map<String, dynamic>> send(String method, String path,
      [Map<String, dynamic>? body]) async {
    try {
      final request = http.Request(method, Uri.parse('$baseUrl/$path'));
      request.headers['Content-Type'] = 'application/json';
      if (body != null) request.body = jsonEncode(body);

      final stream = await request.send().timeout(const Duration(seconds: 10));
      final response = await http.Response.fromStream(stream);
      return jsonDecode(response.body);
    } catch (e) {
      return {'success': false, 'message': 'can\'t connect to server'};
    }
  }
}