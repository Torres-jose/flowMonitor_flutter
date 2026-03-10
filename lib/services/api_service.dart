// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/flow_meter.dart';
import 'config_service.dart';

class ApiService {
  ApiService._();

  static String get baseUrl => ConfigService().serverUrl;
  
  static Future<List<FlowMeter>> fetchRealtime() async {
    try {
      final timeout = Duration(milliseconds: ConfigService().offlineTimeoutMs);
      final response = await http
          .get(Uri.parse('$baseUrl/api/realtime'))
          .timeout(timeout);

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        final data = decoded['data'] as Map<String, dynamic>;
        return data.values
            .map((json) => FlowMeter.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Error HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error de conexión: $e');
    }
  }
}