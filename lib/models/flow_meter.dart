// lib/models/flow_meter.dart
class FlowMeter {
  final String serialNumber;
  final double flowRate;
  final int totalFlow;
  final double temperature;
  final DateTime registerDate;
  final String? sitio;  // Cambiar a opcional con ?
  bool isOnline;

  FlowMeter({
    required this.serialNumber,
    required this.flowRate,
    required this.totalFlow,
    required this.temperature,
    required this.registerDate,
    this.sitio,  // Opcional
    this.isOnline = true,
  });

  factory FlowMeter.fromJson(Map<String, dynamic> json) {
    return FlowMeter(
      serialNumber: json['SerialNumber'] as String? ?? '',
      flowRate: (json['FlowRate'] ?? 0).toDouble(),
      totalFlow: (json['TotalFlow'] ?? 0).toInt(),
      temperature: (json['Temperature'] ?? 0).toDouble(),
      registerDate: _parseDate(json['RegisterDate']),
      sitio: json['Sitio'] as String? ?? 'N/A',
      isOnline: true,
    );
  }

  Map<String, dynamic> toJson() => {
        'SerialNumber': serialNumber,
        'FlowRate': flowRate,
        'TotalFlow': totalFlow,
        'Temperature': temperature,
        'RegisterDate': registerDate.toIso8601String(),
        'Sitio': sitio,
        'isOnline': isOnline,
      };

  FlowMeter copyWith({
    String? serialNumber,
    double? flowRate,
    int? totalFlow,
    double? temperature,
    DateTime? registerDate,
    String? sitio,
    bool? isOnline,
  }) {
    return FlowMeter(
      serialNumber: serialNumber ?? this.serialNumber,
      flowRate: flowRate ?? this.flowRate,
      totalFlow: totalFlow ?? this.totalFlow,
      temperature: temperature ?? this.temperature,
      registerDate: registerDate ?? this.registerDate,
      sitio: sitio ?? this.sitio,
      isOnline: isOnline ?? this.isOnline,
    );
  }

  static DateTime _parseDate(dynamic value) {
    if (value == null) return DateTime.now();
    try {
      return DateTime.parse(value as String);
    } catch (_) {
      return DateTime.now();
    }
  }
}