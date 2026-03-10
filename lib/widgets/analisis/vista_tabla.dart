// lib/widgets/analisis/vista_tabla.dart
import 'package:flutter/material.dart';
import '../../models/flow_meter.dart';
import '../../theme/app_theme.dart';
import 'tabla_historial.dart';

class VistaTabla extends StatelessWidget {
  final List<FlowMeter> medidores;
  final DateTime fechaInicio;
  final DateTime fechaFin;

  const VistaTabla({
    super.key,
    required this.medidores,
    required this.fechaInicio,
    required this.fechaFin,
  });

  @override
  Widget build(BuildContext context) {
    return TablaHistorial(
      serial: medidores.first.serialNumber,
      fechaInicio: fechaInicio,
      fechaFin: fechaFin,
    );
  }
}