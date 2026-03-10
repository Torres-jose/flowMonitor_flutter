// lib/screens/splash_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';
import '../main.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Un solo controlador para todo — más simple y más rápido
  late final AnimationController _ctrl;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _contentOpacity;
  late final Animation<double> _barProgress;

  // Duración total de la animación: 1.6 s
  static const _totalMs = 1600;

  @override
  void initState() {
    super.initState();

    // Barra de estado transparente para que no haya franja de otro color
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ));

    _ctrl = AnimationController(
      duration: const Duration(milliseconds: _totalMs),
      vsync: this,
    );

    // Logo: escala 0→1 en los primeros 500 ms
    _logoScale = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.35, curve: Curves.easeOutBack),
      ),
    );

    // Logo opacity: aparece rápido
    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.0, 0.25, curve: Curves.easeIn),
      ),
    );

    // Texto + barra: aparecen después del logo
    _contentOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.25, 0.55, curve: Curves.easeIn),
      ),
    );

    // Barra de progreso: recorre todo el ancho entre 0.4 y 1.0
    _barProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _ctrl,
        curve: const Interval(0.38, 1.0, curve: Curves.easeInOut),
      ),
    );

    // Arrancar animación de inmediato
    _ctrl.forward();

    // Navegar cuando termine la animación
    _ctrl.addStatusListener((status) {
      if (status == AnimationStatus.completed && mounted) {
        _irAlShell();
      }
    });
  }

  void _irAlShell() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 400),
        pageBuilder: (_, __, ___) => const AppShell(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor debe coincidir con el launch_background nativo
      backgroundColor: AppColors.dark,
      body: AnimatedBuilder(
        animation: _ctrl,
        builder: (_, __) => Stack(
          children: [
            // ── Círculos de fondo decorativos (estáticos, sin costo) ──
            Positioned(
              top: -80,
              right: -60,
              child: Opacity(
                opacity: _contentOpacity.value * 0.5,
                child: Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.green.withOpacity(0.07),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: -100,
              left: -80,
              child: Opacity(
                opacity: _contentOpacity.value * 0.4,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.green.withOpacity(0.05),
                  ),
                ),
              ),
            ),

            // ── Contenido central ──────────────────────────────────────
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logo
                  Opacity(
                    opacity: _logoOpacity.value,
                    child: Transform.scale(
                      scale: _logoScale.value,
                      child: _Logo(),
                    ),
                  ),

                  const SizedBox(height: 32),

                  // Título
                  Opacity(
                    opacity: _contentOpacity.value,
                    child: Column(
                      children: [
                        ShaderMask(
                          shaderCallback: (bounds) =>
                              const LinearGradient(
                            colors: [AppColors.green, AppColors.amber],
                          ).createShader(bounds),
                          child: const Text(
                            'FLOW MONITOR AOSA',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Monitoreo de Flujo',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white.withOpacity(0.5),
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 48),

                  // Barra de progreso
                  Opacity(
                    opacity: _contentOpacity.value,
                    child: SizedBox(
                      width: 180,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: _barProgress.value,
                          minHeight: 3,
                          backgroundColor: Colors.white.withOpacity(0.08),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.green),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Versión ────────────────────────────────────────────────
            Positioned(
              bottom: 28,
              left: 0,
              right: 0,
              child: Opacity(
                opacity: _contentOpacity.value * 0.4,
                child: const Text(
                  'v1.0.0',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 11),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 110,
      height: 110,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.green.withOpacity(0.15),
        border: Border.all(
          color: AppColors.green.withOpacity(0.5),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.green.withOpacity(0.3),
            blurRadius: 30,
            spreadRadius: 4,
          ),
        ],
      ),
      child: const Icon(
        Icons.water_drop_rounded,
        size: 56,
        color: AppColors.green,
      ),
    );
  }
}