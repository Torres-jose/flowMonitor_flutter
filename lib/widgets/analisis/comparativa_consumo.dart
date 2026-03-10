// lib/widgets/analisis/comparativa_consumo.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/analisis_service.dart';
import '../../models/flow_meter.dart';
import '../../models/consumo_diario.dart';
import '../../models/consumo_mensual.dart';
import '../../theme/app_theme.dart';

class ComparativaConsumo extends StatefulWidget {
  final FlowMeter medidor;
  const ComparativaConsumo({super.key, required this.medidor});

  @override
  State<ComparativaConsumo> createState() => _ComparativaConsumoState();
}

class _ComparativaConsumoState extends State<ComparativaConsumo> {
  int _tipo = 0; // 0: diario, 1: mensual, 2: anual
  List<ConsumoDiario> _diarios = [];
  List<ConsumoMensual> _mensuales = [];
  bool _cargando = true;

  DateTime? _fechaDesde;
  DateTime? _fechaHasta;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() => _cargando = true);
    final d = await AnalisisService.getDailyConsumption(widget.medidor.serialNumber);
    final m = await AnalisisService.getMonthlyConsumption(widget.medidor.serialNumber);
    if (mounted) {
      setState(() {
        _diarios = d.take(30).toList();
        _mensuales = m.take(12).toList();
        _cargando = false;
      });
    }
  }

  List<ConsumoDiario> get _diariosFiltrados {
    if (_fechaDesde == null || _fechaHasta == null) return _diarios;
    return _diarios.where((d) =>
        !d.date.isBefore(_fechaDesde!) && !d.date.isAfter(_fechaHasta!)).toList();
  }

  Future<void> _seleccionarFecha(bool esDesde) async {
    final f = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppColors.green,
            onPrimary: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (f != null && mounted) {
      setState(() => esDesde ? _fechaDesde = f : _fechaHasta = f);
    }
  }

  // ── Stats calculados ──────────────────────────────────────────────────────
  _Stats _calcularStats() {
    List<double> vals = [];
    if (_tipo == 0) {
      vals = _diariosFiltrados.map((d) => d.consumption).toList();
    } else if (_tipo == 1) {
      vals = _mensuales.map((m) => m.consumption).toList();
    } else {
      final Map<String, double> anual = {};
      for (final m in _mensuales) {
        final a = m.month.split('-')[0];
        anual[a] = (anual[a] ?? 0) + m.consumption;
      }
      vals = anual.values.toList();
    }
    if (vals.isEmpty) return const _Stats(0, 0, 0, 0);
    final total = vals.reduce((a, b) => a + b);
    return _Stats(
      total / vals.length,
      vals.reduce((a, b) => a > b ? a : b),
      vals.reduce((a, b) => a < b ? a : b),
      total,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator(color: AppColors.green));
    }

    final stats = _calcularStats();

    return Column(
      children: [
        // ── Selector de tipo ──────────────────────────────────
        Container(
          margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.divider),
            boxShadow: const [
              BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
            ],
          ),
          child: Row(
            children: [
              _TabBtn(label: 'Diario', icon: Icons.today_rounded,
                  sel: _tipo == 0, onTap: () => setState(() => _tipo = 0)),
              _TabBtn(label: 'Mensual', icon: Icons.calendar_month_rounded,
                  sel: _tipo == 1, onTap: () => setState(() => _tipo = 1)),
              _TabBtn(label: 'Anual', icon: Icons.calendar_today_rounded,
                  sel: _tipo == 2, onTap: () => setState(() => _tipo = 2)),
            ],
          ),
        ),

        // ── Filtro de fechas (solo diario) ────────────────────
        if (_tipo == 0) _FiltroFechas(
          fechaDesde: _fechaDesde,
          fechaHasta: _fechaHasta,
          onDesde: () => _seleccionarFecha(true),
          onHasta: () => _seleccionarFecha(false),
          onLimpiar: () => setState(() { _fechaDesde = null; _fechaHasta = null; }),
        ),

        // ── Gráfica ────────────────────────────────────────────
        Expanded(
          child: Container(
            margin: const EdgeInsets.all(16),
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hint rotación en portrait
                OrientationBuilder(builder: (_, orientation) {
                  if (orientation == Orientation.portrait) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.amber.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.amber.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.screen_rotation_rounded,
                              color: AppColors.amberDark, size: 14),
                          SizedBox(width: 6),
                          Text('Gira para ver mejor',
                              style: TextStyle(
                                  color: AppColors.amberDark, fontSize: 11)),
                        ],
                      ),
                    );
                  }
                  return const SizedBox();
                }),
                Expanded(child: _buildGrafica()),
              ],
            ),
          ),
        ),

        // ── Estadísticas ───────────────────────────────────────
        _EstadisticasBar(stats: stats),
      ],
    );
  }

  Widget _buildGrafica() {
    switch (_tipo) {
      case 0:
        return _GraficaDiaria(datos: _diariosFiltrados);
      case 1:
        return _GraficaMensual(datos: _mensuales);
      default:
        return _GraficaAnual(datos: _mensuales);
    }
  }
}

// ── Stats data class ──────────────────────────────────────────────────────────
class _Stats {
  final double promedio;
  final double maximo;
  final double minimo;
  final double total;
  const _Stats(this.promedio, this.maximo, this.minimo, this.total);
}

// ── Filtro de fechas ──────────────────────────────────────────────────────────

class _FiltroFechas extends StatelessWidget {
  final DateTime? fechaDesde;
  final DateTime? fechaHasta;
  final VoidCallback onDesde;
  final VoidCallback onHasta;
  final VoidCallback onLimpiar;

  const _FiltroFechas({
    required this.fechaDesde, required this.fechaHasta,
    required this.onDesde, required this.onHasta, required this.onLimpiar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(child: _FechaBtn(label: 'Desde', fecha: fechaDesde, onTap: onDesde)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Icon(Icons.arrow_forward_rounded,
                color: AppColors.divider, size: 16),
          ),
          Expanded(child: _FechaBtn(label: 'Hasta', fecha: fechaHasta, onTap: onHasta)),
          if (fechaDesde != null || fechaHasta != null)
            IconButton(
              icon: const Icon(Icons.clear_rounded, size: 18),
              color: AppColors.textSecondary,
              onPressed: onLimpiar,
              tooltip: 'Limpiar filtro',
            ),
        ],
      ),
    );
  }
}

class _FechaBtn extends StatelessWidget {
  final String label;
  final DateTime? fecha;
  final VoidCallback onTap;
  const _FechaBtn({required this.label, required this.fecha, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final has = fecha != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: has ? AppColors.green.withOpacity(0.07) : AppColors.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: has ? AppColors.green : AppColors.divider),
        ),
        child: Column(
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 10)),
            const SizedBox(height: 2),
            Text(
              has ? '${fecha!.day}/${fecha!.month}/${fecha!.year}' : 'Seleccionar',
              style: TextStyle(
                  color: has ? AppColors.green : AppColors.textPrimary,
                  fontWeight: FontWeight.w700,
                  fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Estadísticas ──────────────────────────────────────────────────────────────

class _EstadisticasBar extends StatelessWidget {
  final _Stats stats;
  const _EstadisticasBar({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
        ],
      ),
      child: Row(
        children: [
          _StatItem('Promedio', stats.promedio, AppColors.green),
          _Div(),
          _StatItem('Máximo', stats.maximo, AppColors.amberDark),
          _Div(),
          _StatItem('Mínimo', stats.minimo, AppColors.greenMuted),
          _Div(),
          _StatItem('Total', stats.total, AppColors.amber),
        ],
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final double valor;
  final Color color;
  const _StatItem(this.label, this.valor, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          Text(valor.toStringAsFixed(1),
              style: TextStyle(
                  color: color, fontWeight: FontWeight.w800, fontSize: 16)),
          Text('L',
              style: TextStyle(
                  color: color.withOpacity(0.7), fontSize: 10)),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 10)),
        ],
      ),
    );
  }
}

class _Div extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 36, color: AppColors.divider);
}

// ── Gráficas ──────────────────────────────────────────────────────────────────

class _GraficaDiaria extends StatelessWidget {
  final List<ConsumoDiario> datos;
  const _GraficaDiaria({required this.datos});

  @override
  Widget build(BuildContext context) {
    if (datos.isEmpty) {
      return const Center(
          child: Text('Sin datos', style: TextStyle(color: AppColors.textSecondary)));
    }
    final spots = datos.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.consumption))
        .toList();

    return LineChart(LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (_) =>
            const FlLine(color: AppColors.divider, strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 44,
            getTitlesWidget: (v, _) => Text(v.toInt().toString(),
                style: const TextStyle(
                    color: AppColors.textSecondary, fontSize: 10)),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 5,
            getTitlesWidget: (v, _) {
              final i = v.toInt();
              if (i >= 0 && i < datos.length) {
                return Text('${datos[i].date.day}',
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 10));
              }
              return const Text('');
            },
          ),
        ),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: AppColors.green,
          barWidth: 2.5,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [AppColors.green.withOpacity(0.2), Colors.transparent],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    ));
  }
}

class _GraficaMensual extends StatelessWidget {
  final List<ConsumoMensual> datos;
  const _GraficaMensual({required this.datos});

  static const _meses = [
    'Ene','Feb','Mar','Abr','May','Jun','Jul','Ago','Sep','Oct','Nov','Dic'
  ];

  @override
  Widget build(BuildContext context) {
    if (datos.isEmpty) {
      return const Center(
          child: Text('Sin datos', style: TextStyle(color: AppColors.textSecondary)));
    }
    return BarChart(BarChartData(
      gridData: const FlGridData(show: false),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 44,
            getTitlesWidget: (v, _) => Text(
              '${(v / 1000).toStringAsFixed(0)}k',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (v, _) {
              final i = v.toInt();
              if (i >= 0 && i < datos.length) {
                try {
                  final mes = int.parse(datos[i].month.split('-')[1]) - 1;
                  return Text(_meses[mes],
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 10));
                } catch (_) {}
              }
              return const Text('');
            },
          ),
        ),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      barGroups: datos.asMap().entries.map((e) {
        return BarChartGroupData(x: e.key, barRods: [
          BarChartRodData(
            toY: e.value.consumption,
            gradient: const LinearGradient(
              colors: [AppColors.green, AppColors.greenMuted],
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
            ),
            width: 16,
            borderRadius: BorderRadius.circular(4),
          ),
        ]);
      }).toList(),
    ));
  }
}

class _GraficaAnual extends StatelessWidget {
  final List<ConsumoMensual> datos;
  const _GraficaAnual({required this.datos});

  @override
  Widget build(BuildContext context) {
    if (datos.isEmpty) {
      return const Center(
          child: Text('Sin datos', style: TextStyle(color: AppColors.textSecondary)));
    }
    final Map<String, double> anual = {};
    for (final d in datos) {
      final a = d.month.split('-')[0];
      anual[a] = (anual[a] ?? 0) + d.consumption;
    }
    final keys = anual.keys.toList();
    final spots = keys.asMap().entries
        .map((e) => FlSpot(e.key.toDouble(), anual[e.value]!))
        .toList();

    return LineChart(LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        getDrawingHorizontalLine: (_) =>
            const FlLine(color: AppColors.divider, strokeWidth: 1),
      ),
      borderData: FlBorderData(show: false),
      titlesData: FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 44,
            getTitlesWidget: (v, _) => Text(
              '${(v / 1000).toStringAsFixed(0)}k',
              style: const TextStyle(color: AppColors.textSecondary, fontSize: 10),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (v, _) {
              final i = v.toInt();
              if (i >= 0 && i < keys.length) {
                return Text(keys[i],
                    style: const TextStyle(
                        color: AppColors.textSecondary, fontSize: 10));
              }
              return const Text('');
            },
          ),
        ),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: AppColors.amberDark,
          barWidth: 3,
          dotData: FlDotData(
            show: true,
            getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                radius: 4,
                color: AppColors.amberDark,
                strokeWidth: 2,
                strokeColor: Colors.white),
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              colors: [AppColors.amberDark.withOpacity(0.15), Colors.transparent],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
        ),
      ],
    ));
  }
}

class _TabBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool sel;
  final VoidCallback onTap;
  const _TabBtn({required this.label, required this.icon, required this.sel, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: sel ? AppColors.green : Colors.transparent,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon,
                  size: 14,
                  color: sel ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(label,
                  style: TextStyle(
                      color: sel ? Colors.white : AppColors.textSecondary,
                      fontWeight: sel ? FontWeight.w700 : FontWeight.w400,
                      fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}