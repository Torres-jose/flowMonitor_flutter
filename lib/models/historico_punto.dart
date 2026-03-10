// lib/models/historico_punto.dart
class HistoricoPunto {
  final int id;
  final double flowRate;
  final double velocity;
  final double temperature;
  final double totalFlow;
  final DateTime registerDate;

  HistoricoPunto({
    required this.id,
    required this.flowRate,
    required this.velocity,
    required this.temperature,
    required this.totalFlow,
    required this.registerDate,
  });

  factory HistoricoPunto.fromJson(Map<String, dynamic> json) {
    return HistoricoPunto(
      id: json['id'] ?? 0,
      flowRate: (json['FlowRate'] ?? 0).toDouble(),
      velocity: (json['Velocity'] ?? 0).toDouble(),
      temperature: (json['Temperature'] ?? 0).toDouble(),
      totalFlow: (json['TotalFlowDecimal'] ?? 0).toDouble(),
      registerDate: DateTime.parse(json['RegisterDate'] ?? DateTime.now().toIso8601String()),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'FlowRate': flowRate,
        'Velocity': velocity,
        'Temperature': temperature,
        'TotalFlowDecimal': totalFlow,
        'RegisterDate': registerDate.toIso8601String(),
      };
}