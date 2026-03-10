// lib/widgets/analisis/selector_medidor.dart
import 'package:flutter/material.dart';
import '../../services/analisis_service.dart';
import '../../models/flow_meter.dart';
import '../../theme/app_theme.dart';

class SelectorMedidor extends StatefulWidget {
  final Function(FlowMeter) onMedidorSeleccionado;

  const SelectorMedidor({super.key, required this.onMedidorSeleccionado});

  @override
  State<SelectorMedidor> createState() => _SelectorMedidorState();
}

class _SelectorMedidorState extends State<SelectorMedidor> {
  List<FlowMeter> _medidores = [];
  FlowMeter? _seleccionado;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarMedidores();
  }


  Future<void> _cargarMedidores() async {
  print('🔄 Cargando medidores...');
  final medidores = await AnalisisService.getMeters();
  print('📊 Medidores recibidos: ${medidores.length}');
  for (var m in medidores) {
    print('   - ${m.serialNumber} (${m.sitio})');
  }
  setState(() {
    _medidores = medidores;
    _cargando = false;
  });
}

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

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
            'Seleccionar Medidor',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _medidores.map((medidor) {
              final isSelected = _seleccionado?.serialNumber == medidor.serialNumber;
              return FilterChip(
                label: Text('${medidor.serialNumber} (${medidor.sitio})'),
                selected: isSelected,
                onSelected: (selected) {
                  setState(() => _seleccionado = selected ? medidor : null);
                  if (selected) widget.onMedidorSeleccionado(medidor);
                },
                backgroundColor: Colors.white.withOpacity(0.1),
                selectedColor: AppColors.green,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: 13,
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}