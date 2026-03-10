// lib/widgets/analisis/vista_calor.dart
import 'package:flutter/material.dart';
import '../../services/analisis_service.dart';
import '../../models/flow_meter.dart';
import '../../theme/app_theme.dart';
import 'grafica_calor.dart';

class VistaCalor extends StatefulWidget {
  final List<FlowMeter> medidores;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;

  const VistaCalor({
    super.key,
    required this.medidores,
    this.fechaInicio,
    this.fechaFin,
  });

  @override
  State<VistaCalor> createState() => _VistaCalorState();
}

class _VistaCalorState extends State<VistaCalor> {
  List<Map<String, dynamic>> _datos = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() { _cargando = true; _error = null; });
    try {
      final serial = widget.medidores.first.serialNumber;
      final data = await AnalisisService.getDailyConsumption(serial);
      setState(() {
        _datos = data.map((d) => {'fecha': d.date, 'valor': d.consumption}).toList();
        _cargando = false;
      });
    } catch (e) {
      setState(() { _error = e.toString(); _cargando = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator(color: AppColors.green));
    }
    if (_error != null) {
      return _ErrorVista(mensaje: _error!, onRetry: _cargarDatos);
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: GraficaCalor(
        datos: _datos,
        titulo: widget.medidores.first.serialNumber,
      ),
    );
  }
}

class _ErrorVista extends StatelessWidget {
  final String mensaje;
  final VoidCallback onRetry;
  const _ErrorVista({required this.mensaje, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline_rounded, size: 60, color: Colors.red),
          const SizedBox(height: 12),
          Text(mensaje, style: const TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Reintentar'),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.green, foregroundColor: Colors.white),
          ),
        ],
      ),
    );
  }
}