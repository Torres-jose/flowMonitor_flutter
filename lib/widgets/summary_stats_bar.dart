import 'package:flutter/material.dart';
import '../models/flow_meter.dart';
import '../theme/app_theme.dart';

/// Barra resumen en la parte superior del dashboard
class SummaryStatsBar extends StatelessWidget {
  final List<FlowMeter> meters;

  const SummaryStatsBar({super.key, required this.meters});

  @override
  Widget build(BuildContext context) {
    final online = meters.where((m) => m.isOnline).length;
    final offline = meters.length - online;
    final totalFlow = meters.fold<int>(0, (sum, m) => sum + m.totalFlow);
    final avgTemp = meters.isEmpty
        ? 0.0
        : meters.fold<double>(0, (s, m) => s + m.temperature) / meters.length;

    return Container(
      color: AppColors.green,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Row(
        children: [
          _StatChip(
            icon: Icons.sensors_rounded,
            value: '${meters.length}',
            label: 'Medidores',
            color: Colors.white,
          ),
          const SizedBox(width: 8),
          _StatChip(
            icon: Icons.wifi_rounded,
            value: '$online',
            label: 'En línea',
            color: AppColors.amber,
          ),
          const SizedBox(width: 8),
          _StatChip(
            icon: Icons.wifi_off_rounded,
            value: '$offline',
            label: 'Desconect.',
            color: offline > 0 ? Colors.red.shade300 : Colors.white54,
          ),
          const SizedBox(width: 8),
          _StatChip(
            icon: Icons.water_rounded,
            value: _formatTotal(totalFlow),
            label: 'Total M3',
            color: Colors.white,
          ),
          const SizedBox(width: 8),
          _StatChip(
            icon: Icons.thermostat_rounded,
            value: '${avgTemp.toStringAsFixed(1)}°',
            label: 'Prom T°',
            color: Colors.white,
          ),
        ],
      ),
    );
  }

  String _formatTotal(int total) {
    if (total >= 1000000) return '${(total / 1000000).toStringAsFixed(1)}M';
    if (total >= 1000) return '${(total / 1000).toStringAsFixed(1)}k';
    return '$total';
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withOpacity(0.2)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(height: 4),
            FittedBox(
              child: Text(
                value,
                style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: color.withOpacity(0.8),
                fontSize: 9,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}