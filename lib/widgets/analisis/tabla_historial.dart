// lib/widgets/analisis/tabla_historial.dart
import 'package:flutter/material.dart';
import '../../services/analisis_service.dart';
import '../../models/historico_punto.dart';
import '../../theme/app_theme.dart';

class TablaHistorial extends StatefulWidget {
  final String serial;
  final DateTime fechaInicio;
  final DateTime fechaFin;

  const TablaHistorial({
    super.key,
    required this.serial,
    required this.fechaInicio,
    required this.fechaFin,
  });

  @override
  State<TablaHistorial> createState() => _TablaHistorialState();
}

class _TablaHistorialState extends State<TablaHistorial> {
  List<HistoricoPunto> _datos = [];
  bool _cargando = true;
  int _pagina = 0;
  static const int _porPagina = 20;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  @override
  void didUpdateWidget(TablaHistorial old) {
    super.didUpdateWidget(old);
    if (old.serial != widget.serial ||
        old.fechaInicio != widget.fechaInicio ||
        old.fechaFin != widget.fechaFin) {
      _cargarDatos();
    }
  }

  Future<void> _cargarDatos() async {
    setState(() => _cargando = true);
    final datos = await AnalisisService.getHistory(
        widget.serial, widget.fechaInicio, widget.fechaFin);
    setState(() {
      _datos = datos;
      _cargando = false;
      _pagina = 0;
    });
  }

  List<HistoricoPunto> get _paginaDatos {
    final start = _pagina * _porPagina;
    final end = (start + _porPagina).clamp(0, _datos.length);
    if (start >= _datos.length) return [];
    return _datos.sublist(start, end);
  }

  int get _totalPaginas =>
      (_datos.length / _porPagina).ceil().clamp(1, 9999);

  String _fmtFecha(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}/'
        '${d.month.toString().padLeft(2, '0')}  '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.green));
    }

    if (_datos.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.table_chart_rounded,
                size: 72, color: AppColors.divider),
            const SizedBox(height: 16),
            const Text('Sin datos en este rango',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 16)),
          ],
        ),
      );
    }

    return Column(
      children: [
        // ── Barra superior 
        Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.green.withOpacity(0.25)),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.table_rows_rounded,
                    color: AppColors.green, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_datos.length} registros encontrados',
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14),
                    ),
                    Text(
                      '${_fmtFecha(_datos.first.registerDate)} → ${_fmtFecha(_datos.last.registerDate)}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 11),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.download_rounded),
                color: AppColors.amberDark,
                tooltip: 'Exportar CSV',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Exportando datos...'),
                    backgroundColor: AppColors.green,
                  ));
                },
              ),
            ],
          ),
        ),

        // ── Tabla 
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: ListView.builder(
                itemCount: _paginaDatos.length + 1,
                itemBuilder: (_, i) {
                  if (i == 0) return _HeaderTabla();
                  final p = _paginaDatos[i - 1];
                  final esImpar = i.isOdd;
                  return Container(
                    color: esImpar ? AppColors.background : Colors.white,
                    padding: const EdgeInsets.symmetric(
                        vertical: 12, horizontal: 12),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(_fmtFecha(p.registerDate),
                              style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: 12)),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            p.flowRate.toStringAsFixed(2),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                                color: AppColors.green,
                                fontWeight: FontWeight.w700,
                                fontSize: 13),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            p.temperature.toStringAsFixed(1),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                                color: AppColors.amberDark,
                                fontWeight: FontWeight.w700,
                                fontSize: 13),
                          ),
                        ),
                        Expanded(
                          flex: 2,
                          child: Text(
                            p.totalFlow.toStringAsFixed(0),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),

        // ── Paginación ─────────────────────────────────────────
        if (_totalPaginas > 1)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _PagBtn(
                  icon: Icons.chevron_left_rounded,
                  activo: _pagina > 0,
                  onTap: () => setState(() => _pagina--),
                ),
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.green.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                        color: AppColors.green.withOpacity(0.3)),
                  ),
                  child: Text('${_pagina + 1} / $_totalPaginas',
                      style: const TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.w700)),
                ),
                _PagBtn(
                  icon: Icons.chevron_right_rounded,
                  activo: _pagina < _totalPaginas - 1,
                  onTap: () => setState(() => _pagina++),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _HeaderTabla extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.green,
      padding:
          const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      child: const Row(
        children: [
          Expanded(
            flex: 3,
            child: Text('Fecha/Hora',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ),
          Expanded(
            flex: 2,
            child: Text('Caudal',
                textAlign: TextAlign.right,
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ),
          Expanded(
            flex: 2,
            child: Text('Temp',
                textAlign: TextAlign.right,
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ),
          Expanded(
            flex: 2,
            child: Text('Total',
                textAlign: TextAlign.right,
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _PagBtn extends StatelessWidget {
  final IconData icon;
  final bool activo;
  final VoidCallback onTap;
  const _PagBtn(
      {required this.icon, required this.activo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: activo ? onTap : null,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: activo
              ? AppColors.green.withOpacity(0.1)
              : AppColors.background,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: activo
                  ? AppColors.green.withOpacity(0.3)
                  : AppColors.divider),
        ),
        child: Icon(icon,
            color: activo ? AppColors.green : AppColors.divider,
            size: 22),
      ),
    );
  }
}