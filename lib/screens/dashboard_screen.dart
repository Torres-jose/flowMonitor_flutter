import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/flow_meter.dart';
import '../services/socket_service.dart';
import '../theme/app_theme.dart';

// ─── punto de historial para la gráfica 
class _ChartPoint {
  final double x;
  final double y;
  const _ChartPoint(this.x, this.y);
}


//  DASHBOARD SCREEN


class DashboardScreen extends StatefulWidget {
  final VoidCallback? onMenuTap;
  const DashboardScreen({super.key, this.onMenuTap});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _sock = SocketService();

  bool _backendConnected = false;
  final Map<String, FlowMeter> _metersMap = {};
  bool _loading = true;

  // historial por medidor
  final Map<String, List<_ChartPoint>> _history = {};
  static const int _maxPts = 40;

  @override
  void initState() {
    super.initState();

    // carga estado existente del singleton
    for (final m in _sock.currentMeters) {
      _metersMap[m.serialNumber] = m;
    }
    if (_metersMap.isNotEmpty) _loading = false;
    _backendConnected = _sock.backendConnected;

    _sock.onBackendStatus = (c) {
      if (mounted) setState(() => _backendConnected = c);
    };

    _sock.onMeterUpdate = (meter) {
      if (!mounted) return;
      setState(() {
        _metersMap[meter.serialNumber] = meter;
        _loading = false;
        final pts =
            _history.putIfAbsent(meter.serialNumber, () => []);
        pts.add(_ChartPoint(pts.length.toDouble(), meter.flowRate));
        if (pts.length > _maxPts) pts.removeAt(0);
        // re-numerar x para que el eje sea continuo
        for (var i = 0; i < pts.length; i++) {
          _history[meter.serialNumber]![i] =
              _ChartPoint(i.toDouble(), pts[i].y);
        }
      });
    };

    _sock.onMeterOffline = (meter) {
      if (mounted) setState(() => _metersMap[meter.serialNumber] = meter);
    };
  }

  @override
  void dispose() {
    _sock.onBackendStatus = null;
    _sock.onMeterUpdate = null;
    _sock.onMeterOffline = null;
    super.dispose();
  }

  List<FlowMeter> get _sorted {
    final l = _metersMap.values.toList();
    l.sort((a, b) {
      if (a.isOnline != b.isOnline) return a.isOnline ? -1 : 1;
      return a.serialNumber.compareTo(b.serialNumber);
    });
    return l;
  }

  @override
  Widget build(BuildContext context) {
    final meters = _sorted;
    final onlineCnt = meters.where((m) => m.isOnline).length;

    return Scaffold(
      // ── AppBar con botón hamburguesa explícito ──────────────────────────
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, size: 28),
          tooltip: 'Menú',
          onPressed: widget.onMenuTap,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Flow Monitor AOSA',
                style:
                    TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            Text(
              _loading
                  ? 'Conectando...'
                  : '$onlineCnt/${meters.length} dispositivos en línea',
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.8),
                  fontWeight: FontWeight.w400),
            ),
          ],
        ),
        actions: [
          // indicador backend
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _backendConnected
                        ? AppColors.amber
                        : Colors.red.shade300,
                    shape: BoxShape.circle,
                    boxShadow: _backendConnected
                        ? [
                            BoxShadow(
                                color: AppColors.amber.withOpacity(0.7),
                                blurRadius: 8,
                                spreadRadius: 1)
                          ]
                        : null,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _backendConnected ? 'Online' : 'Offline',
                  style: TextStyle(
                      fontSize: 13,
                      color: _backendConnected
                          ? AppColors.amber
                          : Colors.red.shade200,
                      fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),


      body: Column(
        children: [
          if (meters.isNotEmpty) _SummaryBar(meters: meters),
          Expanded(child: _body(meters)),
        ],
      ),
    );
  }

  Widget _body(List<FlowMeter> meters) {
    if (_loading) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
                color: AppColors.green, strokeWidth: 3),
            const SizedBox(height: 20),
            Text('Conectando al servidor...',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 16)),
          ],
        ),
      );
    }

    if (!_backendConnected && meters.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.wifi_off_rounded,
                  size: 80, color: Colors.red.shade300),
              const SizedBox(height: 20),
              const Text('Sin conexión al servidor',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary)),
              const SizedBox(height: 10),
              const Text(
                'Verifica que el servidor esté encendido\ny que estés en la misma red.',
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 15),
              ),
              const SizedBox(height: 28),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 32, vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  setState(() => _loading = true);
                  _sock.connect();
                },
                icon: const Icon(Icons.refresh_rounded, size: 22),
                label: const Text('Reintentar',
                    style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      );
    }

    if (meters.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sensors_off_rounded,
                size: 72, color: AppColors.greenMuted.withOpacity(0.35)),
            const SizedBox(height: 16),
            const Text('Sin medidores registrados',
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            Text('Esperando datos del servidor...',
                style: TextStyle(
                    color: AppColors.textSecondary, fontSize: 15)),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.green,
      onRefresh: () async =>
          await Future.delayed(const Duration(milliseconds: 400)),
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        itemCount: meters.length,
        itemBuilder: (_, i) => _MeterCard(
          meter: meters[i],
          history: _history[meters[i].serialNumber] ?? [],
        ),
      ),
    );
  }
}


//  BARRA DE RESUMEN SUPERIOR


class _SummaryBar extends StatelessWidget {
  final List<FlowMeter> meters;
  const _SummaryBar({required this.meters});

  @override
  Widget build(BuildContext context) {
    final online = meters.where((m) => m.isOnline).length;
    final offline = meters.length - online;
    final totalFlow =
        meters.fold<int>(0, (s, m) => s + m.totalFlow);
    final avgFlow = meters.isEmpty
        ? 0.0
        : meters.fold<double>(0, (s, m) => s + m.flowRate) /
            meters.length;

    return Container(
      color: AppColors.green,
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
      child: Row(
        children: [
          _SChip(Icons.sensors_rounded, '${meters.length}',
              'Dispositivos', Colors.white),
          const SizedBox(width: 6),
          _SChip(Icons.wifi_rounded, '$online', 'En línea',
              AppColors.amber),
          const SizedBox(width: 6),
          _SChip(
              Icons.wifi_off_rounded,
              '$offline',
              'Offline',
              offline > 0
                  ? Colors.red.shade300
                  : Colors.white.withOpacity(0.5)),
          const SizedBox(width: 6),
          _SChip(Icons.speed_rounded,
              '${avgFlow.toStringAsFixed(1)}', 'SCM prom', Colors.white),
          const SizedBox(width: 6),
          _SChip(Icons.water_rounded, _fmt(totalFlow), 'Total litros',
              Colors.white),
        ],
      ),
    );
  }

  String _fmt(int v) {
    // siempre muestra número completo con separador de miles
    if (v >= 1000000) {
      return '${(v / 1000000).toStringAsFixed(2)} M';
    }
    if (v >= 1000) {
      final s = v.toString();
      // insertar punto cada 3 dígitos desde la derecha
      final buf = StringBuffer();
      for (var i = 0; i < s.length; i++) {
        if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
        buf.write(s[i]);
      }
      return buf.toString();
    }
    return '$v';
  }
}

class _SChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  const _SChip(this.icon, this.value, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border:
              Border.all(color: Colors.white.withOpacity(0.18)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 17),
            const SizedBox(height: 3),
            FittedBox(
              child: Text(value,
                  style: TextStyle(
                      color: color,
                      fontSize: 15,
                      fontWeight: FontWeight.w800)),
            ),
            Text(label,
                style: TextStyle(
                    color: color.withOpacity(0.8), fontSize: 9),
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

//  TARJETA DE MEDIDOR

class _MeterCard extends StatelessWidget {
  final FlowMeter meter;
  final List<_ChartPoint> history;

  const _MeterCard({required this.meter, required this.history});

  @override
  Widget build(BuildContext context) {
    final online = meter.isOnline;
    final headerColor = online ? AppColors.green : const Color(0xFF757575);

    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 3,
      shadowColor: Colors.black.withOpacity(0.12),
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          //Header
          Container(
            decoration: BoxDecoration(
              color: headerColor,
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(18)),
            ),
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 14),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.18),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.propane_tank,
                      color: Colors.white, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meter.serialNumber,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Text(
                        _fmtDate(meter.registerDate),
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.75),
                            fontSize: 12),
                      ),
                    ],
                  ),
                ),
                // badge estado
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: online
                        ? Colors.white
                        : Colors.red.shade100,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: online
                              ? AppColors.onlineGreen
                              : AppColors.offlineRed,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        online ? 'EN LÍNEA' : 'OFFLINE',
                        style: TextStyle(
                            color: online
                                ? AppColors.onlineGreen
                                : AppColors.offlineRed,
                            fontSize: 12,
                            fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Métricas ────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: Row(
              children: [
                _BigMetric(
                  icon: Icons.speed_rounded,
                  label: 'Caudal actual',
                  value: meter.flowRate.toStringAsFixed(2),
                  unit: 'SCM',
                  color: AppColors.green,
                ),
                const SizedBox(width: 10),
                _BigMetric(
                  icon: Icons.thermostat_rounded,
                  label: 'Temperatura',
                  value: meter.temperature.toStringAsFixed(1),
                  unit: '°C',
                  color: AppColors.amber,
                ),
                const SizedBox(width: 10),
                _TotalFlow(totalFlow: meter.totalFlow),
              ],
            ),
          ),

          // ── Gráfica ──────────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
            child: _FlowChart(history: history, online: online),
          ),
        ],
      ),
    );
  }

  String _fmtDate(DateTime d) {
    final l = d.toLocal();
    final h = l.hour.toString().padLeft(2, '0');
    final m = l.minute.toString().padLeft(2, '0');
    final s = l.second.toString().padLeft(2, '0');
    return '${l.day}/${l.month}/${l.year}  $h:$m:$s';
  }
}
// ── Métrica grande 
class _BigMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String unit;
  final Color color;

  const _BigMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
        decoration: BoxDecoration(
          color: color.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.22)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 8),
            FittedBox(
              child: Text(
                value,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Text(unit,
                style: TextStyle(
                    fontSize: 14,
                    color: color,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }
}

//Total Flow: número completo + animación 

class _TotalFlow extends StatelessWidget {
  final int totalFlow;
  const _TotalFlow({required this.totalFlow});

  @override
  Widget build(BuildContext context) {
    // Separar en miles con punto
    final formatted = _fmtFull(totalFlow);

    return Expanded(
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
        decoration: BoxDecoration(
          color: AppColors.amberDark.withOpacity(0.07),
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: AppColors.amberDark.withOpacity(0.22)),
        ),
        child: Column(
          children: [
            const Icon(Icons.water_rounded,
                color: AppColors.amberDark, size: 30),
            const SizedBox(height: 8),
            FittedBox(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: totalFlow.toDouble()),
                duration: const Duration(milliseconds: 600),
                curve: Curves.easeOut,
                builder: (_, val, __) => Text(
                  _fmtFull(val.toInt()),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            const Text('L',
                style: TextStyle(
                    fontSize: 14,
                    color: AppColors.amberDark,
                    fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            const Text('Total acumulado',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 11, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  static String _fmtFull(int v) {
    final s = v.toString();
    final buf = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}
//  GRÁFICA FL_CHART EN TIEMPO REAL


class _FlowChart extends StatelessWidget {
  final List<_ChartPoint> history;
  final bool online;

  const _FlowChart({required this.history, required this.online});

  @override
  Widget build(BuildContext context) {
    final hasData = history.length >= 2;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // título gráfica
        Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: online ? AppColors.green : Colors.grey,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            const Text('Caudal en tiempo real (SCM)',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary)),
            const Spacer(),
            if (hasData)
              Text(
                '${history.last.y.toStringAsFixed(2)} SCM',
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.green),
              ),
          ],
        ),
        const SizedBox(height: 10),

        // chart o placeholder
        Container(
          height: 150,
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider),
          ),
          child: hasData
              ? Padding(
                  padding: const EdgeInsets.only(
                      top: 12, right: 16, bottom: 8),
                  child: _buildChart(),
                )
              : Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.show_chart_rounded,
                          color: AppColors.greenMuted.withOpacity(0.4),
                          size: 36),
                      const SizedBox(height: 6),
                      Text(
                        online
                            ? 'Acumulando datos...'
                            : 'Dispositivo desconectado',
                        style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13),
                      ),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildChart() {
    final spots =
        history.map((p) => FlSpot(p.x, p.y)).toList();
    final maxY =
        history.map((p) => p.y).reduce((a, b) => a > b ? a : b);
    final minY =
        history.map((p) => p.y).reduce((a, b) => a < b ? a : b);
    final range = (maxY - minY).abs();
    final pad = range < 1 ? 1.5 : range * 0.25;

    return LineChart(
      LineChartData(
        minY: (minY - pad).clamp(0, double.infinity),
        maxY: maxY + pad,
        clipData: const FlClipData.all(),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: pad > 0 ? pad : 1,
          getDrawingHorizontalLine: (_) =>
              const FlLine(color: AppColors.divider, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 46,
              interval: pad > 0 ? pad : 1,
              getTitlesWidget: (v, _) => Text(
                v.toStringAsFixed(1),
                style: const TextStyle(
                    fontSize: 11, color: AppColors.textSecondary),
              ),
            ),
          ),
          rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false)),
          bottomTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false)),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) =>
                AppColors.dark.withOpacity(0.88),
            tooltipPadding: const EdgeInsets.symmetric(
                horizontal: 12, vertical: 6),
            getTooltipItems: (spots) => spots
                .map((s) => LineTooltipItem(
                      '${s.y.toStringAsFixed(2)} SCM',
                      const TextStyle(
                          color: AppColors.amber,
                          fontWeight: FontWeight.w700,
                          fontSize: 13),
                    ))
                .toList(),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            curveSmoothness: 0.3,
            color: AppColors.green,
            barWidth: 2.5,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, _, __, idx) {
                final isLast = idx == spots.length - 1;
                return FlDotCirclePainter(
                  radius: isLast ? 6 : 2.5,
                  color: isLast ? AppColors.amber : AppColors.green,
                  strokeWidth: isLast ? 2.5 : 0,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  AppColors.green.withOpacity(0.28),
                  AppColors.green.withOpacity(0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
        ],
      ),
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeInOut,
    );
  }
}