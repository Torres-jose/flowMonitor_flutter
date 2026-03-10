// lib/widgets/analisis/selector_multimedidor.dart
import 'package:flutter/material.dart';
import '../../services/analisis_service.dart';
import '../../models/flow_meter.dart';
import '../../theme/app_theme.dart';

class SelectorMultiMedidor extends StatefulWidget {
  final Function(List<FlowMeter>) onMedidoresSeleccionados;
  final List<FlowMeter>? seleccionInicial;

  const SelectorMultiMedidor({
    super.key,
    required this.onMedidoresSeleccionados,
    this.seleccionInicial,
  });

  @override
  State<SelectorMultiMedidor> createState() => _SelectorMultiMedidorState();
}

class _SelectorMultiMedidorState extends State<SelectorMultiMedidor> {
  List<FlowMeter> _medidores = [];
  List<FlowMeter> _seleccionados = [];
  bool _cargando = true;
  String _busqueda = '';

  @override
  void initState() {
    super.initState();
    _seleccionados = widget.seleccionInicial ?? [];
    _cargarMedidores();
  }

  Future<void> _cargarMedidores() async {
    final medidores = await AnalisisService.getMeters();
    setState(() {
      _medidores = medidores;
      _cargando = false;
    });
  }

  List<FlowMeter> get _medidoresFiltrados {
    if (_busqueda.isEmpty) return _medidores;
    return _medidores.where((m) =>
      m.serialNumber.toLowerCase().contains(_busqueda.toLowerCase()) ||
      (m.sitio?.toLowerCase().contains(_busqueda.toLowerCase()) ?? false)
    ).toList();
  }

  void _toggleSeleccion(FlowMeter medidor) {
    setState(() {
      if (_seleccionados.contains(medidor)) {
        _seleccionados.remove(medidor);
      } else {
        _seleccionados.add(medidor);
      }
    });
    widget.onMedidoresSeleccionados(_seleccionados);
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.green),
      );
    }

    return Column(
      children: [
        // Barra de búsqueda
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.dark,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white24),
          ),
          child: Column(
            children: [
              TextField(
                onChanged: (value) => setState(() => _busqueda = value),
                decoration: InputDecoration(
                  hintText: 'Buscar medidor...',
                  hintStyle: const TextStyle(color: Colors.white54),
                  prefixIcon: const Icon(Icons.search_rounded, color: Colors.white54),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.1), // ← CORREGIDO
                ),
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_seleccionados.length} seleccionados',
                    style: const TextStyle(color: Colors.white70),
                  ),
                  if (_seleccionados.isNotEmpty)
                    TextButton(
                      onPressed: () {
                        setState(() => _seleccionados.clear());
                        widget.onMedidoresSeleccionados([]);
                      },
                      style: TextButton.styleFrom( // ← CORREGIDO: style, no style()
                        foregroundColor: AppColors.amber,
                      ),
                      child: const Text('Limpiar'),
                    ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        
        // Lista de medidores
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: _medidoresFiltrados.length,
            itemBuilder: (context, index) {
              final medidor = _medidoresFiltrados[index];
              final isSelected = _seleccionados.contains(medidor);
              
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  gradient: isSelected
                      ? LinearGradient(
                          colors: [
                            AppColors.green.withValues(alpha: 0.3),
                            AppColors.green.withValues(alpha: 0.1),
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        )
                      : null,
                  color: isSelected ? null : AppColors.dark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.green : Colors.white.withValues(alpha: 0.2),
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.green : Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.sensors_rounded,
                      color: isSelected ? Colors.white : AppColors.green,
                    ),
                  ),
                  title: Text(
                    medidor.serialNumber,
                    style: TextStyle(
                      color: isSelected ? AppColors.green : Colors.white,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.normal,
                    ),
                  ),
                  subtitle: Text(
                    medidor.sitio ?? 'Sin ubicación',
                    style: TextStyle(
                      color: isSelected ? AppColors.green.withValues(alpha: 0.7) : Colors.white54,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check_circle_rounded, color: AppColors.green)
                      : const Icon(Icons.radio_button_unchecked_rounded, color: Colors.white54),
                  onTap: () => _toggleSeleccion(medidor),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}