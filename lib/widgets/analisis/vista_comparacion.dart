// lib/widgets/analisis/vista_comparacion.dart
import 'package:flutter/material.dart';
import '../../models/flow_meter.dart';
import 'comparador_medidores.dart';

class VistaComparacion extends StatelessWidget {
  final List<FlowMeter> medidores;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;

  const VistaComparacion({
    super.key,
    required this.medidores,
    this.fechaInicio,
    this.fechaFin,
  });

  @override
  Widget build(BuildContext context) {
    return ComparadorMedidores(
      medidores: medidores,
      fechaInicio: fechaInicio,
      fechaFin: fechaFin,
    );
  }
}