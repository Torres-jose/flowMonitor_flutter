// lib/widgets/analisis/generador_pdf.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../../services/analisis_service.dart';
import '../../models/flow_meter.dart';
import '../../models/historico_punto.dart';
import '../../theme/app_theme.dart';

class GeneradorPDF extends StatefulWidget {
  final FlowMeter medidor;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;

  const GeneradorPDF({
    super.key,
    required this.medidor,
    this.fechaInicio,
    this.fechaFin,
  });

  @override
  State<GeneradorPDF> createState() => _GeneradorPDFState();
}

class _GeneradorPDFState extends State<GeneradorPDF> {
  bool _generando = false;
  double _progreso = 0;
  String _etapa = '';
  List<HistoricoPunto> _datos = [];
  double _consumoTotal = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.fechaInicio == null || widget.fechaFin == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.amber.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.date_range_rounded,
                  size: 60, color: AppColors.amberDark),
            ),
            const SizedBox(height: 20),
            const Text('Selecciona un rango de fechas',
                style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 18,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            const Text('El rango es necesario para generar el reporte',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 13)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // ── Icono y título ────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFE53935).withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.picture_as_pdf_rounded,
                size: 72, color: Color(0xFFE53935)),
          ),
          const SizedBox(height: 20),
          const Text('Reporte PDF',
              style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),

          // ── Info del reporte ──────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
              ],
            ),
            child: Column(
              children: [
                _InfoRow(
                  icon: Icons.sensors_rounded,
                  label: 'Medidor',
                  value: widget.medidor.serialNumber,
                  color: AppColors.green,
                ),
                const Divider(height: 20, color: AppColors.divider),
                _InfoRow(
                  icon: Icons.location_on_rounded,
                  label: 'Ubicación',
                  value: widget.medidor.sitio ?? 'N/A',
                  color: AppColors.greenMuted,
                ),
                const Divider(height: 20, color: AppColors.divider),
                _InfoRow(
                  icon: Icons.calendar_today_rounded,
                  label: 'Desde',
                  value:
                      '${widget.fechaInicio!.day}/${widget.fechaInicio!.month}/${widget.fechaInicio!.year}',
                  color: AppColors.amberDark,
                ),
                const Divider(height: 20, color: AppColors.divider),
                _InfoRow(
                  icon: Icons.event_rounded,
                  label: 'Hasta',
                  value:
                      '${widget.fechaFin!.day}/${widget.fechaFin!.month}/${widget.fechaFin!.year}',
                  color: AppColors.amberDark,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // ── Barra de progreso ─────────────────────────────────
          if (_generando) ...[
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: [
                  Text(_etapa,
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 13)),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: _progreso,
                      minHeight: 8,
                      backgroundColor: AppColors.background,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.green),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${(_progreso * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(
                        color: AppColors.green,
                        fontWeight: FontWeight.w700,
                        fontSize: 16),
                  ),
                ],
              ),
            ),
          ] else ...[
            // ── Botón generar ────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _generarReporte,
                icon: const Icon(Icons.picture_as_pdf_rounded, size: 22),
                label: const Text('GENERAR Y COMPARTIR PDF',
                    style: TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFE53935),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14)),
                  elevation: 4,
                  shadowColor: const Color(0xFFE53935).withOpacity(0.3),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _generarReporte() async {
    setState(() { _generando = true; _progreso = 0.05; _etapa = 'Cargando datos...'; });

    try {
      _datos = await AnalisisService.getHistory(
        widget.medidor.serialNumber,
        widget.fechaInicio!,
        widget.fechaFin!,
      );

      if (_datos.isEmpty) throw Exception('Sin datos en el rango seleccionado');

      setState(() { _progreso = 0.35; _etapa = 'Calculando consumo...'; });

      if (_datos.length >= 2) {
        _consumoTotal = _datos.last.totalFlow - _datos.first.totalFlow;
      }

      setState(() { _progreso = 0.55; _etapa = 'Generando PDF...'; });
      final file = await _crearPDF();

      setState(() { _progreso = 0.85; _etapa = 'Preparando para compartir...'; });
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Reporte ${widget.medidor.serialNumber}',
      );

      setState(() { _progreso = 1.0; _etapa = '¡Listo!'; });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Reporte generado correctamente'),
          backgroundColor: AppColors.green,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => _generando = false);
    }
  }

  Future<File> _crearPDF() async {
    final pdf = pw.Document();
    final verde = PdfColor.fromInt(0xFF308C3E);
    final amber = PdfColor.fromInt(0xFFBF8C2C);

    pdf.addPage(pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(32),
      header: (_) => pw.Container(
        alignment: pw.Alignment.center,
        margin: const pw.EdgeInsets.only(bottom: 20),
        child: pw.Text('FLOW MONITOR — REPORTE DE CONSUMO',
            style: pw.TextStyle(
                fontSize: 18, fontWeight: pw.FontWeight.bold, color: verde)),
      ),
      footer: (_) => pw.Container(
        alignment: pw.Alignment.centerRight,
        margin: const pw.EdgeInsets.only(top: 16),
        child: pw.Text(
            'Generado: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
            style: pw.TextStyle(fontSize: 9, color: PdfColors.grey)),
      ),
      build: (_) => [
        // Info del medidor
        pw.Container(
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.grey300),
            borderRadius: pw.BorderRadius.circular(6),
          ),
          child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
            pw.Row(children: [
              pw.Expanded(
                  child: pw.Text(
                      'Medidor: ${widget.medidor.serialNumber}',
                      style: pw.TextStyle(
                          fontSize: 13, fontWeight: pw.FontWeight.bold))),
              pw.Text('Ubicación: ${widget.medidor.sitio ?? "N/A"}',
                  style: pw.TextStyle(fontSize: 11)),
            ]),
            pw.SizedBox(height: 6),
            pw.Row(children: [
              pw.Expanded(
                  child: pw.Text(
                      'Período: ${widget.fechaInicio!.day}/${widget.fechaInicio!.month}/${widget.fechaInicio!.year} — ${widget.fechaFin!.day}/${widget.fechaFin!.month}/${widget.fechaFin!.year}',
                      style: pw.TextStyle(fontSize: 11))),
              pw.Container(
                padding: const pw.EdgeInsets.all(6),
                decoration: pw.BoxDecoration(
                    color: amber, borderRadius: pw.BorderRadius.circular(4)),
                child: pw.Text(
                    'Total: ${_consumoTotal.toStringAsFixed(2)} L',
                    style: pw.TextStyle(
                        color: PdfColors.white,
                        fontWeight: pw.FontWeight.bold,
                        fontSize: 11)),
              ),
            ]),
          ]),
        ),
        pw.SizedBox(height: 18),
        pw.Text('DETALLE DE MEDICIONES',
            style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: verde)),
        pw.SizedBox(height: 10),
        pw.TableHelper.fromTextArray(
          headers: ['Fecha', 'Hora', 'Caudal', 'Temp', 'Total'],
          data: _datos.take(50).map((d) => [
                '${d.registerDate.day}/${d.registerDate.month}',
                '${d.registerDate.hour}:${d.registerDate.minute.toString().padLeft(2, '0')}',
                '${d.flowRate.toStringAsFixed(2)} L/min',
                '${d.temperature.toStringAsFixed(1)}°C',
                '${d.totalFlow.toStringAsFixed(0)} L',
              ]).toList(),
          border: pw.TableBorder.all(color: PdfColors.grey300),
          headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold, color: PdfColors.white),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey700),
          cellStyle: const pw.TextStyle(fontSize: 9),
        ),
        if (_datos.length > 50)
          pw.Padding(
            padding: const pw.EdgeInsets.only(top: 6),
            child: pw.Text('… y ${_datos.length - 50} registros más',
                style: pw.TextStyle(
                    fontSize: 9,
                    color: PdfColors.grey,
                    fontStyle: pw.FontStyle.italic)),
          ),
        pw.SizedBox(height: 18),
        // Estadísticas
        pw.Container(
          padding: const pw.EdgeInsets.all(14),
          decoration: pw.BoxDecoration(
              color: PdfColors.grey100,
              borderRadius: pw.BorderRadius.circular(6)),
          child: pw.Column(children: [
            pw.Text('RESUMEN ESTADÍSTICO',
                style: pw.TextStyle(
                    fontSize: 13, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 10),
            pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
                children: [
                  _statBox(
                      'Promedio Caudal',
                      '${(_datos.map((d) => d.flowRate).reduce((a, b) => a + b) / _datos.length).toStringAsFixed(2)} L/min',
                      verde),
                  _statBox(
                      'Máximo Caudal',
                      '${_datos.map((d) => d.flowRate).reduce((a, b) => a > b ? a : b).toStringAsFixed(2)} L/min',
                      amber),
                  _statBox(
                      'Temp Promedio',
                      '${(_datos.map((d) => d.temperature).reduce((a, b) => a + b) / _datos.length).toStringAsFixed(1)}°C',
                      PdfColors.blue),
                ]),
          ]),
        ),
      ],
    ));

    final dir = await getApplicationDocumentsDirectory();
    final file = File(
        '${dir.path}/reporte_${widget.medidor.serialNumber}_${DateTime.now().millisecondsSinceEpoch}.pdf');
    await file.writeAsBytes(await pdf.save());
    return file;
  }

  pw.Container _statBox(String label, String value, PdfColor color) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(8),
      child: pw.Column(children: [
        pw.Text(value,
            style: pw.TextStyle(
                fontSize: 10, fontWeight: pw.FontWeight.bold, color: color)),
        pw.Text(label,
            style: pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
      ]),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InfoRow(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w500)),
            Text(value,
                style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.w700)),
          ],
        ),
      ],
    );
  }
}