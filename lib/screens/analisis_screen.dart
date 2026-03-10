// lib/screens/analisis_screen.dart
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../services/analisis_service.dart';
import '../models/flow_meter.dart';
import '../widgets/analisis/vista_calor.dart';
import '../widgets/analisis/vista_tabla.dart';
import '../widgets/analisis/vista_graficas.dart';
import '../widgets/analisis/vista_comparacion.dart';
import '../widgets/analisis/vista_reporte.dart';

// ─── Modelo de cada función ──────────────────────────────────────────────────
class _Funcion {
  final String id;
  final IconData icon;
  final String titulo;
  final String descripcion;
  final Color color;
  final bool requiereFechas;

  const _Funcion({
    required this.id,
    required this.icon,
    required this.titulo,
    required this.descripcion,
    required this.color,
    this.requiereFechas = false,
  });
}

const _funciones = [
  _Funcion(
    id: 'calor',
    icon: Icons.grid_view_rounded,
    titulo: 'Mapa de Calor',
    descripcion: 'Consumo por día en grilla de colores',
    color: AppColors.green,
  ),
  _Funcion(
    id: 'graficas',
    icon: Icons.show_chart_rounded,
    titulo: 'Gráficas',
    descripcion: 'Diario, mensual y anual',
    color: AppColors.amberDark,
  ),
  _Funcion(
    id: 'comparar',
    icon: Icons.compare_arrows_rounded,
    titulo: 'Comparar',
    descripcion: 'Compara múltiples medidores',
    color: AppColors.greenMuted,
  ),
  _Funcion(
    id: 'tabla',
    icon: Icons.table_rows_rounded,
    titulo: 'Historial',
    descripcion: 'Tabla paginada con exportación',
    color: AppColors.amber,
    requiereFechas: true,
  ),
  _Funcion(
    id: 'pdf',
    icon: Icons.picture_as_pdf_rounded,
    titulo: 'Reporte PDF',
    descripcion: 'Genera y comparte reporte',
    color: Color(0xFFE53935),
    requiereFechas: true,
  ),
];

// ─────────────────────────────────────────────────────────────────────────────

class AnalisisScreen extends StatefulWidget {
  final VoidCallback? onMenuTap;
  const AnalisisScreen({super.key, this.onMenuTap});

  @override
  State<AnalisisScreen> createState() => _AnalisisScreenState();
}

class _AnalisisScreenState extends State<AnalisisScreen> {
  List<FlowMeter> _medidores = [];
  List<FlowMeter> _seleccionados = [];
  DateTime? _fechaInicio;
  DateTime? _fechaFin;
  _Funcion? _funcionActiva;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarMedidores();
  }

  Future<void> _cargarMedidores() async {
    final lista = await AnalisisService.getMeters();
    if (mounted) {
      setState(() {
        _medidores = lista;
        _cargando = false;
      });
    }
  }

  // ── Validación antes de abrir una función ───────────────────────────────
  void _abrirFuncion(_Funcion f) {
    if (_seleccionados.isEmpty) {
      _snack('Selecciona al menos un medidor', Colors.orange);
      return;
    }
    if (f.requiereFechas && (_fechaInicio == null || _fechaFin == null)) {
      _snack('Esta función requiere rango de fechas', Colors.orange);
      return;
    }
    setState(() => _funcionActiva = f);
  }

  void _snack(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: color,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  Future<void> _seleccionarFecha(bool esInicio) async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.green,
            onPrimary: Colors.white,
            surface: AppColors.dark,
            onSurface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (fecha != null && mounted) {
      setState(() {
        if (esInicio) {
          _fechaInicio = fecha;
        } else {
          _fechaFin = fecha;
        }
      });
    }
  }

  // ── AppBar dinámico ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: _funcionActiva == null
          ? AppBar(
              leading: IconButton(
                icon: const Icon(Icons.menu_rounded, size: 28),
                onPressed: widget.onMenuTap,
              ),
              title: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Análisis',
                      style: TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  Text('Selecciona medidor y función',
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                          fontWeight: FontWeight.w400)),
                ],
              ),
            )
          : AppBar(
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded),
                onPressed: () => setState(() => _funcionActiva = null),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_funcionActiva!.titulo,
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800)),
                  Text(
                    '${_seleccionados.length} medidor(es)',
                    style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                        fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
      body: _cargando
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.green))
          : _funcionActiva == null
              ? _MenuPrincipal(
                  medidores: _medidores,
                  seleccionados: _seleccionados,
                  fechaInicio: _fechaInicio,
                  fechaFin: _fechaFin,
                  onToggleMedidor: (m) => setState(() {
                    if (_seleccionados.contains(m)) {
                      _seleccionados.remove(m);
                    } else {
                      _seleccionados.add(m);
                    }
                  }),
                  onLimpiarSeleccion: () =>
                      setState(() => _seleccionados.clear()),
                  onSeleccionarFechaInicio: () => _seleccionarFecha(true),
                  onSeleccionarFechaFin: () => _seleccionarFecha(false),
                  onLimpiarFechas: () => setState(() {
                    _fechaInicio = null;
                    _fechaFin = null;
                  }),
                  onAbrirFuncion: _abrirFuncion,
                )
              : _buildVistaFuncion(),
    );
  }

  Widget _buildVistaFuncion() {
    final m = _seleccionados;
    final fi = _fechaInicio;
    final ff = _fechaFin;

    switch (_funcionActiva!.id) {
      case 'calor':
        return VistaCalor(medidores: m, fechaInicio: fi, fechaFin: ff);
      case 'graficas':
        return VistaGraficas(medidor: m.first);
      case 'comparar':
        return VistaComparacion(
            medidores: m, fechaInicio: fi, fechaFin: ff);
      case 'tabla':
        return VistaTabla(
            medidores: m, fechaInicio: fi!, fechaFin: ff!);
      case 'pdf':
        return VistaReporte(
            medidor: m.first, fechaInicio: fi, fechaFin: ff);
      default:
        return const SizedBox();
    }
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  MENÚ PRINCIPAL (widget puro, sin lógica de negocio)
// ════════════════════════════════════════════════════════════════════════════

class _MenuPrincipal extends StatelessWidget {
  final List<FlowMeter> medidores;
  final List<FlowMeter> seleccionados;
  final DateTime? fechaInicio;
  final DateTime? fechaFin;
  final void Function(FlowMeter) onToggleMedidor;
  final VoidCallback onLimpiarSeleccion;
  final VoidCallback onSeleccionarFechaInicio;
  final VoidCallback onSeleccionarFechaFin;
  final VoidCallback onLimpiarFechas;
  final void Function(_Funcion) onAbrirFuncion;

  const _MenuPrincipal({
    required this.medidores,
    required this.seleccionados,
    required this.fechaInicio,
    required this.fechaFin,
    required this.onToggleMedidor,
    required this.onLimpiarSeleccion,
    required this.onSeleccionarFechaInicio,
    required this.onSeleccionarFechaFin,
    required this.onLimpiarFechas,
    required this.onAbrirFuncion,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
      children: [
        // ── Selector de medidores ──────────────────────────────────
        _Seccion(
          icono: Icons.sensors_rounded,
          titulo: 'Medidores',
          badge: seleccionados.isNotEmpty ? '${seleccionados.length}' : null,
          accion: seleccionados.isNotEmpty
              ? TextButton(
                  onPressed: onLimpiarSeleccion,
                  child: const Text('Limpiar',
                      style: TextStyle(color: AppColors.amber, fontSize: 13)),
                )
              : null,
          child: medidores.isEmpty
              ? _EmptyHint('No hay medidores disponibles')
              : Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: medidores.map((m) {
                    final sel = seleccionados.contains(m);
                    return _MedidorChip(
                      medidor: m,
                      selected: sel,
                      onTap: () => onToggleMedidor(m),
                    );
                  }).toList(),
                ),
        ),

        const SizedBox(height: 14),

        // ── Selector de fechas ─────────────────────────────────────
        _Seccion(
          icono: Icons.date_range_rounded,
          titulo: 'Rango de Fechas',
          subtitulo: 'Opcional – requerido para Historial y PDF',
          accion: (fechaInicio != null || fechaFin != null)
              ? TextButton(
                  onPressed: onLimpiarFechas,
                  child: const Text('Limpiar',
                      style: TextStyle(color: AppColors.amber, fontSize: 13)),
                )
              : null,
          child: Row(
            children: [
              Expanded(
                child: _FechaBtn(
                  label: 'Desde',
                  fecha: fechaInicio,
                  onTap: onSeleccionarFechaInicio,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Icon(Icons.arrow_forward_rounded,
                    color: Colors.white.withOpacity(0.3), size: 18),
              ),
              Expanded(
                child: _FechaBtn(
                  label: 'Hasta',
                  fecha: fechaFin,
                  onTap: onSeleccionarFechaFin,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // ── Etiqueta funciones ─────────────────────────────────────
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 12),
          child: Row(
            children: [
              Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                      color: AppColors.green,
                      borderRadius: BorderRadius.circular(2))),
              const SizedBox(width: 10),
              const Text('FUNCIONES DISPONIBLES',
                  style: TextStyle(
                      color: AppColors.green,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2)),
            ],
          ),
        ),

        // ── Grid de funciones ──────────────────────────────────────
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.05,
          children: _funciones
              .map((f) => _FuncionCard(
                    funcion: f,
                    habilitado: seleccionados.isNotEmpty,
                    tieneFechas:
                        fechaInicio != null && fechaFin != null,
                    onTap: () => onAbrirFuncion(f),
                  ))
              .toList(),
        ),
      ],
    );
  }
}

// ════════════════════════════════════════════════════════════════════════════
//  WIDGETS LOCALES REUTILIZABLES
// ════════════════════════════════════════════════════════════════════════════

class _Seccion extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String? subtitulo;
  final String? badge;
  final Widget? accion;
  final Widget child;

  const _Seccion({
    required this.icono,
    required this.titulo,
    this.subtitulo,
    this.badge,
    this.accion,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child:
                    Icon(icono, color: AppColors.green, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(titulo,
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700)),
                        if (badge != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.green,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(badge!,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ],
                    ),
                    if (subtitulo != null)
                      Text(subtitulo!,
                          style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 11)),
                  ],
                ),
              ),
              if (accion != null) accion!,
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _MedidorChip extends StatelessWidget {
  final FlowMeter medidor;
  final bool selected;
  final VoidCallback onTap;

  const _MedidorChip({
    required this.medidor,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.green
              : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppColors.green
                : AppColors.divider,
            width: selected ? 2 : 1,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                      color: AppColors.green.withOpacity(0.25),
                      blurRadius: 8)
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.sensors_rounded,
              size: 16,
              color: selected ? Colors.white : AppColors.greenMuted,
            ),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medidor.serialNumber,
                  style: TextStyle(
                    color: selected
                        ? Colors.white
                        : AppColors.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                if (medidor.sitio != null && medidor.sitio != 'N/A')
                  Text(
                    medidor.sitio!,
                    style: TextStyle(
                      color: selected
                          ? Colors.white70
                          : AppColors.textSecondary,
                      fontSize: 10,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FechaBtn extends StatelessWidget {
  final String label;
  final DateTime? fecha;
  final VoidCallback onTap;

  const _FechaBtn(
      {required this.label, required this.fecha, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final hasDate = fecha != null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: hasDate
              ? AppColors.green.withOpacity(0.08)
              : AppColors.background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasDate ? AppColors.green : AppColors.divider,
            width: hasDate ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(Icons.calendar_today_rounded,
                size: 18,
                color: hasDate ? AppColors.green : AppColors.textSecondary),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 11,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 2),
            Text(
              hasDate
                  ? '${fecha!.day}/${fecha!.month}/${fecha!.year}'
                  : 'Seleccionar',
              style: TextStyle(
                color: hasDate
                    ? AppColors.green
                    : AppColors.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FuncionCard extends StatelessWidget {
  final _Funcion funcion;
  final bool habilitado;
  final bool tieneFechas;
  final VoidCallback onTap;

  const _FuncionCard({
    required this.funcion,
    required this.habilitado,
    required this.tieneFechas,
    required this.onTap,
  });

  bool get _activa =>
      habilitado && (!funcion.requiereFechas || tieneFechas);

  @override
  Widget build(BuildContext context) {
    final color = _activa ? funcion.color : Colors.grey;

    return GestureDetector(
      onTap: _activa ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: _activa
                  ? funcion.color.withOpacity(0.4)
                  : AppColors.divider),
          boxShadow: _activa
              ? [
                  BoxShadow(
                      color: funcion.color.withOpacity(0.12),
                      blurRadius: 10,
                      offset: const Offset(0, 4))
                ]
              : null,
        ),
        child: Stack(
          children: [
            // Fondo decorativo
            Positioned(
              right: -10,
              bottom: -10,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withOpacity(0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child:
                        Icon(funcion.icon, color: color, size: 26),
                  ),
                  const Spacer(),
                  Text(
                    funcion.titulo,
                    style: TextStyle(
                      color: _activa
                          ? AppColors.textPrimary
                          : Colors.grey,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    funcion.requiereFechas && !tieneFechas
                        ? 'Requiere fechas'
                        : funcion.descripcion,
                    style: TextStyle(
                      color: funcion.requiereFechas && !tieneFechas
                          ? Colors.orange
                          : AppColors.textSecondary,
                      fontSize: 10,
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
            // Badge "requiere"
            if (funcion.requiereFechas && !tieneFechas)
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                      color: Colors.orange, shape: BoxShape.circle),
                  child: const Icon(Icons.lock_clock_rounded,
                      size: 12, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHint extends StatelessWidget {
  final String msg;
  const _EmptyHint(this.msg);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(msg,
          style: const TextStyle(
              color: AppColors.textSecondary, fontSize: 13)),
    );
  }
}