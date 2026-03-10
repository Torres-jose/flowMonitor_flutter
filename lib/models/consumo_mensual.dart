// lib/models/consumo_mensual.dart
class ConsumoMensual {
  final String month;
  final double consumption;

  ConsumoMensual({
    required this.month,
    required this.consumption,
  });

  factory ConsumoMensual.fromJson(Map<String, dynamic> json) {
    return ConsumoMensual(
      month: json['month'],
      consumption: (json['consumption'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'month': month,
        'consumption': consumption,
      };
}