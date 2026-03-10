import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flow_monitor_app/services/config_service.dart';
import '../models/flow_meter.dart';
import '../models/consumo_diario.dart';
import '../models/consumo_mensual.dart';
import '../models/historico_punto.dart';

class AnalisisService {
  static String get baseUrl => ConfigService().serverUrl;



static Future<List<FlowMeter>> getMeters() async {
  try {
    final url = '$baseUrl/api/meters';  // ← Cambiado: quitamos /flow/
    print('GET Meters: $url');
    
    final response = await http.get(
      Uri.parse(url),
    ).timeout(const Duration(seconds: 5));

    print('Status: ${response.statusCode}');
    print('Body: ${response.body}');

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final List<dynamic> data = json['data'];
      print('✅ Encontrados ${data.length} medidores');
      
      return data.map((m) => FlowMeter(
        serialNumber: m['SerialNumber'] ?? 'Desconocido',
        flowRate: 0,
        totalFlow: 0,
        temperature: 0,
        registerDate: DateTime.now(),
        sitio: m['Sitio'] ?? 'N/A',
      )).toList();
    }
    print('Error: Status ${response.statusCode}');
    return [];
  } catch (e) {
    print('Excepción: $e');
    return [];
  }
}

  // Obtener consumo diario de un medidor
  static Future<List<ConsumoDiario>> getDailyConsumption(String serial) async {
    try {
      final response = await http.get(
         Uri.parse('$baseUrl/api/daily?serial=$serial'),  // ← Cambiado
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final List<dynamic> data = json['data'];
        return data.map((c) => ConsumoDiario.fromJson(c)).toList();
      }
      return [];
    } catch (e) {
      print('Error getDailyConsumption: $e');
      return [];
    }
  }

  // Obtener consumo mensual
  static Future<List<ConsumoMensual>> getMonthlyConsumption(String serial) async {
    try {
      final response = await http.get(
         Uri.parse('$baseUrl/api/monthly?serial=$serial'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final List<dynamic> data = json['data'];
        return data.map((c) => ConsumoMensual.fromJson(c)).toList();
      }
      return [];
    } catch (e) {
      print('Error getMonthlyConsumption: $e');
      return [];
    }
  }

  // Obtener historial entre fechas
  static Future<List<HistoricoPunto>> getHistory(
    String serial, 
    DateTime from, 
    DateTime to
  ) async {
    try {
      final fromStr = from.toIso8601String().split('T')[0];
      final toStr = to.toIso8601String().split('T')[0];
      
      final response = await http.get(
       Uri.parse('$baseUrl/api/history?serial=$serial&from=$fromStr&to=$toStr'),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        final List<dynamic> data = json['data'];
        return data.map((h) => HistoricoPunto.fromJson(h)).toList();
      }
      return [];
    } catch (e) {
      print('Error getHistory: $e');
      return [];
    }
  }

  // Calcular consumo total entre fechas
  static Future<double> getTotalConsumptionBetween(
    String serial, 
    DateTime from, 
    DateTime to
  ) async {
    final history = await getHistory(serial, from, to);
    if (history.isEmpty) return 0;
    
    final first = history.first.totalFlow;
    final last = history.last.totalFlow;
    return last - first;
  }
}