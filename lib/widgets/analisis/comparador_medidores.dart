// lib/widgets/analisis/comparador_medidores.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../services/analisis_service.dart';
import '../../models/flow_meter.dart';
import '../../theme/app_theme.dart';

class ComparadorMedidores extends StatefulWidget {
  final List<FlowMeter> medidores;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;

  const ComparadorMedidores({
    super.key,
    required this.medidores,
    this.fechaInicio,
    this.fechaFin,
  });

  @override
  State<ComparadorMedidores> createState() => _ComparadorMedidoresState();
}

class _ComparadorMedidoresState extends State<ComparadorMedidores> {
  Map<String, double> _consumoTotal = {};
  bool _cargando = true;
  int _tipoGrafica = 0; // 0: barras, 1: pastel, 2: ranking

  // Paleta alineada con la app
  static const List<Color> _colores = [
    AppColors.green,
    AppColors.amber,
    AppColors.amberDark,
    AppColors.greenMuted,
    Color(0xFF1565C0),
    Color(0xFFE53935),
    Color(0xFF6A1B9A),
    Color(0xFF00838F),
  ];

  @override
  void initState() {
    super.initState();
    _calcular();
  }

  @override
  void didUpdateWidget(ComparadorMedidores old) {
    super.didUpdateWidget(old);
    if (old.medidores != widget.medidores ||
        old.fechaInicio != widget.fechaInicio ||
        old.fechaFin != widget.fechaFin) {
      _calcular();
    }
  }

  Future<void> _calcular() async {
    setState(() => _cargando = true);
    final Map<String, double> consumos = {};

    for (final m in widget.medidores) {
      try {
        if (widget.fechaInicio != null && widget.fechaFin != null) {
          final h = await AnalisisService.getHistory(
              m.serialNumber, widget.fechaInicio!, widget.fechaFin!);
          if (h.length >= 2) {
            consumos[m.serialNumber] = h.last.totalFlow - h.first.totalFlow;
          }
        } else {
          final d = await AnalisisService.getDailyConsumption(m.serialNumber);
          if (d.isNotEmpty) consumos[m.serialNumber] = d.first.consumption;
        }
      } catch (_) {}
    }

    if (mounted) setState(() { _consumoTotal = consumos; _cargando = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator(color: AppColors.green));
    }

    if (_consumoTotal.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.compare_arrows_rounded, size: 72, color: AppColors.divider),
            const SizedBox(height: 16),
            const Text('Sin datos para comparar',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16)),
          ],
        ),
      );
    }

    return Column(
      children: [
        // ── Selector tipo gráfica 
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
              _TabBtn(label: 'Barras', icon: Icons.bar_chart_rounded,
                  sel: _tipoGrafica == 0, onTap: () => setState(() => _tipoGrafica = 0)),
              _TabBtn(label: 'Pastel', icon: Icons.pie_chart_rounded,
                  sel: _tipoGrafica == 1, onTap: () => setState(() => _tipoGrafica = 1)),
              _TabBtn(label: 'Ranking', icon: Icons.leaderboard_rounded,
                  sel: _tipoGrafica == 2, onTap: () => setState(() => _tipoGrafica = 2)),
            ],
          ),
        ),

        // ── Gráfica 
        Expanded(
          flex: 3,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider),
                boxShadow: const [
                  BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 2))
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _buildGrafica(),
              ),
            ),
          ),
        ),

        // ── Tabla ranking
        Expanded(
          flex: 2,
          child: _TablaRanking(consumos: _consumoTotal, colores: _colores, medidores: widget.medidores),
        ),
      ],
    );
  }

  Widget _buildGrafica() {
    final entries = _consumoTotal.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    switch (_tipoGrafica) {
      case 0:
        return _GraficaBarras(entries: entries, colores: _colores);
      case 1:
        return _GraficaPastel(entries: entries, colores: _colores);
      default:
        return _GraficaRankingLineal(entries: entries, colores: _colores);
    }
  }
}

// ── Gráfica Barras 

class _GraficaBarras extends StatelessWidget {
  final List<MapEntry<String, double>> entries;
  final List<Color> colores;
  const _GraficaBarras({required this.entries, required this.colores});

  @override
  Widget build(BuildContext context) {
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
              style: const TextStyle(
                  color: AppColors.textSecondary, fontSize: 10),
            ),
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (v, _) {
              final i = v.toInt();
              if (i >= 0 && i < entries.length) {
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text('M${i + 1}',
                      style: const TextStyle(
                          color: AppColors.textSecondary, fontSize: 10)),
                );
              }
              return const Text('');
            },
          ),
        ),
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      ),
      barGroups: entries.asMap().entries.map((e) {
        return BarChartGroupData(
          x: e.key,
          barRods: [
            BarChartRodData(
              toY: e.value.value,
              color: colores[e.key % colores.length],
              width: 22,
              borderRadius: BorderRadius.circular(6),
              backDrawRodData: BackgroundBarChartRodData(
                show: true,
                toY: (entries.map((e) => e.value).reduce((a, b) => a > b ? a : b)) * 1.1,
                color: AppColors.background,
              ),
            ),
          ],
        );
      }).toList(),
    ));
  }
}

// ── Gráfica Pastel 

class _GraficaPastel extends StatelessWidget {
  final List<MapEntry<String, double>> entries;
  final List<Color> colores;
  const _GraficaPastel({required this.entries, required this.colores});

  @override
  Widget build(BuildContext context) {
    final total = entries.fold<double>(0, (s, e) => s + e.value);

    return PieChart(PieChartData(
      sections: entries.asMap().entries.map((e) {
        final pct = total > 0 ? (e.value.value / total * 100) : 0.0;
        return PieChartSectionData(
          value: e.value.value,
          title: '${pct.toStringAsFixed(1)}%',
          color: colores[e.key % colores.length],
          radius: 90,
          titleStyle: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.w700, fontSize: 12),
        );
      }).toList(),
      sectionsSpace: 3,
      centerSpaceRadius: 36,
    ));
  }
}

// ── Gráfica Ranking lineal 

class _GraficaRankingLineal extends StatelessWidget {
  final List<MapEntry<String, double>> entries;
  final List<Color> colores;
  const _GraficaRankingLineal({required this.entries, required this.colores});

  @override
  Widget build(BuildContext context) {
    final max = entries.isNotEmpty ? entries.first.value : 1.0;
    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (_, i) {
        final e = entries[i];
        final color = colores[i % colores.length];
        final pct = max > 0 ? e.value / max : 0.0;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            children: [
              Container(
                width: 26, height: 26,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                child: Center(
                  child: Text('${i + 1}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 12)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(e.key,
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13)),
                        Text('${e.value.toStringAsFixed(1)} M3',
                            style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w700,
                                fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: pct,
                        backgroundColor: AppColors.background,
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── Tabla ranking inferior ────────────────────────────────────────────────────

class _TablaRanking extends StatelessWidget {
  final Map<String, double> consumos;
  final List<Color> colores;
  final List<FlowMeter> medidores;

  const _TablaRanking(
      {required this.consumos, required this.colores, required this.medidores});

  @override
  Widget build(BuildContext context) {
    final sorted = consumos.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total =
        consumos.values.fold<double>(0, (s, v) => s + v);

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.leaderboard_rounded,
                    color: AppColors.green, size: 16),
              ),
              const SizedBox(width: 8),
              const Text('Ranking de Consumo',
                  style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700)),
            ],
          ),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.builder(
              itemCount: sorted.length,
              itemBuilder: (_, i) {
                final e = sorted[i];
                final color = colores[i % colores.length];
                final medidor = medidores.firstWhere(
                    (m) => m.serialNumber == e.key,
                    orElse: () => FlowMeter(
                        serialNumber: e.key,
                        flowRate: 0,
                        totalFlow: 0,
                        temperature: 0,
                        registerDate: DateTime.now()));
                final pct =
                    total > 0 ? (e.value / total * 100) : 0.0;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: color.withOpacity(0.25)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 26, height: 26,
                        decoration: BoxDecoration(
                            color: color, shape: BoxShape.circle),
                        child: Center(
                          child: Text('${i + 1}',
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(medidor.serialNumber,
                                style: const TextStyle(
                                    color: AppColors.textPrimary,
                                    fontWeight: FontWeight.w600)),
                            if (medidor.sitio != null &&
                                medidor.sitio != 'N/A')
                              Text(medidor.sitio!,
                                  style: const TextStyle(
                                      color: AppColors.textSecondary,
                                      fontSize: 11)),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text('${e.value.toStringAsFixed(2)} M3',
                              style: TextStyle(
                                  color: color,
                                  fontWeight: FontWeight.w700)),
                          Text('${pct.toStringAsFixed(1)}%',
                              style: TextStyle(
                                  color: color.withOpacity(0.7),
                                  fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Botón de tab ──────────────────────────────────────────────────────────────

class _TabBtn extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool sel;
  final VoidCallback onTap;

  const _TabBtn(
      {required this.label,
      required this.icon,
      required this.sel,
      required this.onTap});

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
                  size: 15,
                  color: sel ? Colors.white : AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(label,
                  style: TextStyle(
                      color: sel ? Colors.white : AppColors.textSecondary,
                      fontWeight:
                          sel ? FontWeight.w700 : FontWeight.w400,
                      fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}