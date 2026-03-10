// lib/widgets/analisis/grafica_calor.dart
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class GraficaCalor extends StatefulWidget {
  final List<Map<String, dynamic>> datos;
  final String titulo;

  const GraficaCalor({super.key, required this.datos, required this.titulo});

  @override
  State<GraficaCalor> createState() => _GraficaCalorState();
}

class _GraficaCalorState extends State<GraficaCalor> {
  int _paginaActual = 0;
  static const int _itemsPorPagina = 35;

  List<Map<String, dynamic>> get _pagina {
    final start = _paginaActual * _itemsPorPagina;
    final end = (start + _itemsPorPagina).clamp(0, widget.datos.length);
    if (start >= widget.datos.length) return [];
    return widget.datos.sublist(start, end);
  }

  int get _totalPaginas =>
      (widget.datos.length / _itemsPorPagina).ceil().clamp(1, 9999);

  Color _colorPorIntensidad(double valor, double maxValor) {
    if (maxValor == 0) return AppColors.green.withOpacity(0.15);
    final t = (valor / maxValor).clamp(0.0, 1.0);
    if (t < 0.2) return AppColors.green.withOpacity(0.35);
    if (t < 0.45) return AppColors.greenMuted;
    if (t < 0.65) return AppColors.amber;
    if (t < 0.85) return AppColors.amberDark;
    return const Color(0xFFE53935);
  }

  void _mostrarDetalle(DateTime fecha, double valor, double maxValor) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _DetalleSheet(
        fecha: fecha,
        valor: valor,
        maxValor: maxValor,
        color: _colorPorIntensidad(valor, maxValor),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.datos.isEmpty) {
      return Container(
        height: 180,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.divider),
        ),
        child: const Text('Sin datos disponibles',
            style: TextStyle(color: AppColors.textSecondary)),
      );
    }

    final maxValor = widget.datos
        .map((d) => d['valor'] as double)
        .reduce((a, b) => a > b ? a : b);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Leyenda ──────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _LeyendaItem(color: AppColors.green.withOpacity(0.35), label: 'Muy bajo'),
              _LeyendaItem(color: AppColors.greenMuted, label: 'Bajo'),
              _LeyendaItem(color: AppColors.amber, label: 'Medio'),
              _LeyendaItem(color: AppColors.amberDark, label: 'Alto'),
              _LeyendaItem(color: const Color(0xFFE53935), label: 'Máx'),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // ── Grid ─────────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
          child: Column(
            children: [
              // Encabezado del mes
              if (_pagina.isNotEmpty)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${_mesEspanol(_pagina.first['fecha'].month)} ${_pagina.first['fecha'].year}',
                      style: const TextStyle(
                          color: AppColors.green,
                          fontWeight: FontWeight.w800,
                          fontSize: 16),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.amber.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.amber.withOpacity(0.3)),
                      ),
                      child: Text(
                        'Máx: ${maxValor.toStringAsFixed(1)} L',
                        style: const TextStyle(
                            color: AppColors.amberDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 12),

              // Días semana header
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _DiaLabel('L'), _DiaLabel('M'), _DiaLabel('X'),
                  _DiaLabel('J'), _DiaLabel('V'), _DiaLabel('S'), _DiaLabel('D'),
                ],
              ),

              const SizedBox(height: 8),

              // Grid días
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  crossAxisSpacing: 4,
                  mainAxisSpacing: 4,
                  childAspectRatio: 0.85,
                ),
                itemCount: _pagina.length,
                itemBuilder: (_, i) {
                  final item = _pagina[i];
                  final fecha = item['fecha'] as DateTime;
                  final valor = item['valor'] as double;
                  final color = _colorPorIntensidad(valor, maxValor);

                  return GestureDetector(
                    onTap: () => _mostrarDetalle(fecha, valor, maxValor),
                    child: Container(
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(8),
                        boxShadow: [
                          BoxShadow(
                              color: color.withOpacity(0.3),
                              blurRadius: 3,
                              offset: const Offset(0, 1))
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${fecha.day}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13)),
                          Text('${valor.toStringAsFixed(0)}',
                              style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 9)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),

        // ── Paginación ────────────────────────────────────────────
        if (_totalPaginas > 1) ...[
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _PagBtn(
                icon: Icons.chevron_left_rounded,
                activo: _paginaActual > 0,
                onTap: () => setState(() => _paginaActual--),
              ),
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.green.withOpacity(0.3)),
                ),
                child: Text(
                  '${_paginaActual + 1} / $_totalPaginas',
                  style: const TextStyle(
                      color: AppColors.green,
                      fontWeight: FontWeight.w700),
                ),
              ),
              _PagBtn(
                icon: Icons.chevron_right_rounded,
                activo: _paginaActual < _totalPaginas - 1,
                onTap: () => setState(() => _paginaActual++),
              ),
            ],
          ),
        ],
      ],
    );
  }

  String _mesEspanol(int m) {
    const meses = [
      'Enero','Febrero','Marzo','Abril','Mayo','Junio',
      'Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'
    ];
    return meses[m - 1];
  }
}

// ── Widgets auxiliares ────────────────────────────────────────────────────────

class _DetalleSheet extends StatelessWidget {
  final DateTime fecha;
  final double valor;
  final double maxValor;
  final Color color;

  const _DetalleSheet({
    required this.fecha,
    required this.valor,
    required this.maxValor,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    const meses = [
      'Enero','Febrero','Marzo','Abril','Mayo','Junio',
      'Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'
    ];
    const dias = ['Lunes','Martes','Miércoles','Jueves','Viernes','Sábado','Domingo'];
    final pct = maxValor > 0 ? (valor / maxValor * 100) : 0.0;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36, height: 4,
            decoration: BoxDecoration(
                color: AppColors.divider,
                borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14)),
                child: Icon(Icons.calendar_month_rounded, color: color, size: 30),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${fecha.day} de ${meses[fecha.month - 1]} ${fecha.year}',
                    style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.w700),
                  ),
                  Text(
                    dias[fecha.weekday - 1],
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.divider),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _DetalleMetrica(
                    label: 'Consumo',
                    valor: '${valor.toStringAsFixed(2)}',
                    unidad: 'Litros',
                    color: AppColors.green),
                Container(width: 1, height: 40, color: AppColors.divider),
                _DetalleMetrica(
                    label: '% del máximo',
                    valor: '${pct.toStringAsFixed(1)}',
                    unidad: '%',
                    color: AppColors.amberDark),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Cerrar', style: TextStyle(fontSize: 15)),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetalleMetrica extends StatelessWidget {
  final String label;
  final String valor;
  final String unidad;
  final Color color;

  const _DetalleMetrica(
      {required this.label,
      required this.valor,
      required this.unidad,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(valor,
            style: TextStyle(
                color: color, fontSize: 28, fontWeight: FontWeight.w800)),
        Text(unidad,
            style: TextStyle(color: color.withOpacity(0.7), fontSize: 12)),
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 11)),
      ],
    );
  }
}

class _LeyendaItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LeyendaItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14, height: 14,
          decoration: BoxDecoration(
              color: color, borderRadius: BorderRadius.circular(3)),
        ),
        const SizedBox(width: 4),
        Text(label,
            style: const TextStyle(
                color: AppColors.textSecondary, fontSize: 10)),
      ],
    );
  }
}

class _DiaLabel extends StatelessWidget {
  final String texto;
  const _DiaLabel(this.texto);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(texto,
          textAlign: TextAlign.center,
          style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              fontWeight: FontWeight.w600)),
    );
  }
}

class _PagBtn extends StatelessWidget {
  final IconData icon;
  final bool activo;
  final VoidCallback onTap;
  const _PagBtn({required this.icon, required this.activo, required this.onTap});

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
            color: activo ? AppColors.green : AppColors.divider, size: 22),
      ),
    );
  }
}