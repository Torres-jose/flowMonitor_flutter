import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'screens/analisis_screen.dart';
import 'screens/settings_screen.dart';
import 'services/socket_service.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'services/config_service.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ConfigService().init(); // Inicializar config antes de correr la app
  runApp(const FlowMonitorApp());
}

class FlowMonitorApp extends StatelessWidget {
  const FlowMonitorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flow Monitor AOSA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      home: const SplashScreen(),
    );
  }
}

/// Shell con IndexedStack: las pantallas nunca se destruyen,
/// el socket nunca se corta. El drawer vive aquí y cada pantalla
/// recibe el scaffoldKey para poder abrirlo con el botón hamburguesa.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    SocketService().connect();
  }

  @override
  void dispose() {
    SocketService().disposeService();
    super.dispose();
  }

  void openDrawer() => scaffoldKey.currentState?.openDrawer();

  void navigateTo(int index) {
    setState(() => _selectedIndex = index);
    scaffoldKey.currentState?.closeDrawer();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: scaffoldKey,
      drawer: _AppDrawer(
        selectedIndex: _selectedIndex,
        onNavigate: navigateTo,
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          DashboardScreen(onMenuTap: openDrawer),
          AnalisisScreen(onMenuTap: openDrawer),
          SettingsScreen(onMenuTap: openDrawer),
        ],
      ),
    );
  }
}


class _AppDrawer extends StatelessWidget {
  final int selectedIndex;
  final void Function(int) onNavigate;

  const _AppDrawer({required this.selectedIndex, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: AppColors.dark,
        child: Column(
          children: [
            // Header degradado
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(
                  top: 56, left: 24, right: 24, bottom: 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.green, AppColors.greenMuted],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.propane_tank,
                        color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 16),
                  const Text('Flow Monitor AOSA',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('Monitoreo de caudal en tiempo real',
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 13)),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _DrawerItem(
              icon: Icons.dashboard_rounded,
              title: 'Dashboard',
              subtitle: 'Medidores en vivo',
              index: 0,
              selectedIndex: selectedIndex,
              onTap: () => onNavigate(0),
            ),
            _DrawerItem(
              icon: Icons.bar_chart_rounded,
              title: 'Análisis',
              subtitle: 'Historial y reportes',
              index: 1,
              selectedIndex: selectedIndex,
              onTap: () => onNavigate(1),
            ),
            _DrawerItem(
              icon: Icons.settings_rounded,
              title: 'Configuración',
              subtitle: 'Servidor y alertas',
              index: 2,
              selectedIndex: selectedIndex,
              onTap: () => onNavigate(2),
            ),

            const Spacer(),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Flow Monitor v1.0.0',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.3), fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final int index;
  final int selectedIndex;
  final VoidCallback onTap;

  const _DrawerItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.index,
    required this.selectedIndex,
    required this.onTap,
  });

  bool get isActive => index == selectedIndex;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: isActive
                  ? AppColors.green.withOpacity(0.22)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: isActive
                  ? Border.all(color: AppColors.green.withOpacity(0.5))
                  : null,
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.amber.withOpacity(0.2)
                        : Colors.white.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon,
                      color:
                          isActive ? AppColors.amber : Colors.white54,
                      size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              color: isActive
                                  ? Colors.white
                                  : Colors.white70,
                              fontWeight: isActive
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              fontSize: 16)),
                      Text(subtitle,
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.4),
                              fontSize: 12)),
                    ],
                  ),
                ),
                if (isActive)
                  Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                        color: AppColors.amber,
                        shape: BoxShape.circle),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}