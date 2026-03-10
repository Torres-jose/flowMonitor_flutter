// lib/widgets/analisis/selector_fechas.dart
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class SelectorFechas extends StatefulWidget {
  final Function(DateTime, DateTime) onFechasSeleccionadas;

  const SelectorFechas({super.key, required this.onFechasSeleccionadas});

  @override
  State<SelectorFechas> createState() => _SelectorFechasState();
}

class _SelectorFechasState extends State<SelectorFechas> {
  DateTime? _fechaInicio;
  DateTime? _fechaFin;

  Future<void> _seleccionarFecha(
    BuildContext context, 
    bool esInicio
  ) async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.green,
              onPrimary: Colors.white,
              surface: AppColors.dark,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (fecha != null) {
      setState(() {
        if (esInicio) {
          _fechaInicio = fecha;
        } else {
          _fechaFin = fecha;
        }
      });
      
      if (_fechaInicio != null && _fechaFin != null) {
        widget.onFechasSeleccionadas(_fechaInicio!, _fechaFin!);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.dark,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rango de Fechas',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _BotonFecha(
                  label: 'Desde',
                  fecha: _fechaInicio,
                  onTap: () => _seleccionarFecha(context, true),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BotonFecha(
                  label: 'Hasta',
                  fecha: _fechaFin,
                  onTap: () => _seleccionarFecha(context, false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BotonFecha extends StatelessWidget {
  final String label;
  final DateTime? fecha;
  final VoidCallback onTap;

  const _BotonFecha({
    required this.label,
    required this.fecha,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white24),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          children: [
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              fecha == null 
                  ? 'Seleccionar' 
                  : '${fecha!.day}/${fecha!.month}/${fecha!.year}',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}