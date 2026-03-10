// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/config_service.dart';
import '../services/socket_service.dart';
import '../widgets/server_config_dialog.dart';

class SettingsScreen extends StatefulWidget {
  final VoidCallback? onMenuTap;
  const SettingsScreen({super.key, this.onMenuTap});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final ConfigService _config = ConfigService();
  bool _alertsEnabled = true;
  String _serverUrl = '';
  int _timeout = 10;

  @override
  void initState() {
    super.initState();
    _loadConfig();
  }

  Future<void> _loadConfig() async {
    setState(() {
      _alertsEnabled = _config.alertsEnabled;
      _serverUrl = _config.serverUrl.replaceFirst('http://', '').replaceFirst('https://', '');
      _timeout = _config.offlineTimeoutSeconds;
    });
  }

  Future<void> _showServerConfig() async {
    final shouldRefresh = await showDialog<bool>(
      context: context,
      builder: (context) => const ServerConfigDialog(),
    );

    if (shouldRefresh == true) {
      await _loadConfig();
      
      // Opcional: preguntar si quiere reconectar ahora
      final reconnect = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Reconectar'),
          content: const Text('¿Desea reconectar con la nueva configuración?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Después'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green,
                foregroundColor: Colors.white,
              ),
              child: const Text('Reconectar ahora'),
            ),
          ],
        ),
      );

      if (reconnect == true) {
        // Reiniciar conexión socket
        final socket = SocketService();
        socket.disconnect();
        socket.connect();
      }
    }
  }

  Future<void> _toggleAlerts(bool value) async {
    await _config.setAlertsEnabled(value);
    setState(() => _alertsEnabled = value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.menu_rounded, size: 28),
          tooltip: 'Menú',
          onPressed: widget.onMenuTap,
        ),
        title: const Text('Configuración'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const _SectionHeader(title: 'Conexión'),
          _SettingsTile(
            icon: Icons.dns_rounded,
            title: 'Servidor',
            subtitle: _serverUrl,
            onTap: _showServerConfig,
          ),
          _SettingsTile(
            icon: Icons.timer_rounded,
            title: 'Timeout offline',
            subtitle: '$_timeout segundos',
            onTap: _showServerConfig, // También abre el diálogo
          ),
          const SizedBox(height: 16),
          
          const _SectionHeader(title: 'Alertas'),
          _SettingsTile(
            icon: Icons.notifications_rounded,
            title: 'Alertas de desconexión',
            subtitle: _alertsEnabled ? 'Activadas' : 'Desactivadas',
            trailing: Switch(
              value: _alertsEnabled,
              onChanged: _toggleAlerts,
              activeColor: AppColors.green,
            ),
          ),
          const SizedBox(height: 16),
          
          const _SectionHeader(title: 'Acerca de'),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            title: 'Versión',
            subtitle: '1.0.0',
          ),
          
          const SizedBox(height: 24),
          
          // Botón para reiniciar conexión manualmente
          Center(
            child: ElevatedButton.icon(
              onPressed: () {
                SocketService().disconnect();
                SocketService().connect();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Reconectando...'),
                    backgroundColor: AppColors.green,
                  ),
                );
              },
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reconectar ahora'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green.withOpacity(0.1),
                foregroundColor: AppColors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8, top: 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.2,
          color: AppColors.green,
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppColors.green.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.green, size: 22),
        ),
        title: Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.w600, fontSize: 16)),
        subtitle: Text(subtitle,
            style: const TextStyle(
                fontSize: 13, color: AppColors.textSecondary)),
        trailing: trailing ??
            (onTap != null
                ? const Icon(Icons.chevron_right_rounded,
                    color: AppColors.textSecondary)
                : null),
        onTap: onTap,
      ),
    );
  }
}