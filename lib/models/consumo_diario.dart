// lib/models/consumo_diario.dart
import 'package:flutter/material.dart';

class ConsumoDiario {
  final DateTime date;
  final double consumption;

  ConsumoDiario({
    required this.date,
    required this.consumption,
  });

  factory ConsumoDiario.fromJson(Map<String, dynamic> json) {
    return ConsumoDiario(
      date: DateTime.parse(json['date']),
      consumption: (json['consumption'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'consumption': consumption,
      };
}

// Clase para comparación (la que faltaba)
class ComparacionConsumo {
  final String label;
  final double valor;
  final Color color;

  ComparacionConsumo({
    required this.label,
    required this.valor,
    required this.color,
  });
}