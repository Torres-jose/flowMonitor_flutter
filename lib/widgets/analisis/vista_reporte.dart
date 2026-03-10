// lib/widgets/analisis/vista_reporte.dart
import 'package:flutter/material.dart';
import '../../models/flow_meter.dart';
import 'generador_pdf.dart';

class VistaReporte extends StatelessWidget {
  final FlowMeter medidor;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;

  const VistaReporte({
    super.key,
    required this.medidor,
    this.fechaInicio,
    this.fechaFin,
  });

  @override
  Widget build(BuildContext context) {
    return GeneradorPDF(
      medidor: medidor,
      fechaInicio: fechaInicio,
      fechaFin: fechaFin,
    );
  }
}