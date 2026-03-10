// lib/widgets/analisis/vista_graficas.dart
import 'package:flutter/material.dart';
import '../../models/flow_meter.dart';
import 'comparativa_consumo.dart';

class VistaGraficas extends StatelessWidget {
  final FlowMeter medidor;
  const VistaGraficas({super.key, required this.medidor});

  @override
  Widget build(BuildContext context) {
    return ComparativaConsumo(medidor: medidor);
  }
}