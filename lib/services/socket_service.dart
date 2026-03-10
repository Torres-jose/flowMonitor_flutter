// lib/services/socket_service.dart
import 'dart:async';
import 'package:flow_monitor_app/models/flow_meter.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;
import 'config_service.dart';

class SocketService {
  // ── Singleton 
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();


  io.Socket? _socket;
  final _controller = StreamController<List<FlowMeter>>.broadcast();
  Stream<List<FlowMeter>> get stream => _controller.stream;

  final Map<String, FlowMeter> _meters = {};
  final Map<String, Timer> _offlineTimers = {};

  bool _backendConnected = false;
  bool get backendConnected => _backendConnected;
  bool _hasConnected = false;

  // Callbacks
  void Function(bool connected)? onBackendStatus;
  void Function(FlowMeter meter)? onMeterUpdate;
  void Function(FlowMeter meter)? onMeterOffline;

  /// Snapshot inmutable del estado actual
  List<FlowMeter> get currentMeters => List.unmodifiable(_meters.values);

  void connect() {
  print('Intentando conectar a: ${ConfigService().serverUrl}');
  
  if (_hasConnected) {
    print('Ya conectado, ignorando...');
    return;
  }
  _hasConnected = true;

  final config = ConfigService();
  final url = config.serverUrl;

  print('Conectando a: $url');

  _socket = io.io(
    url,
    io.OptionBuilder()
        .setTransports(['websocket'])
        .enableAutoConnect()
        .enableReconnection()
        .setReconnectionAttempts(double.infinity)
        .setReconnectionDelay(2000)
        .build(),
  );

  _socket!.onConnect((_) {
    print('Conectado al servidor!');
    _backendConnected = true;
    onBackendStatus?.call(true);
  });

  _socket!.onDisconnect((_) {
    print('Desconectado del servidor');
    _backendConnected = false;
    onBackendStatus?.call(false);
    for (final m in _meters.values) {
      m.isOnline = false;
      onMeterOffline?.call(m);
    }
    _emitList();
  });

  _socket!.onConnectError((data) {
    print('Error de conexión: $data');
    _backendConnected = false;
    onBackendStatus?.call(false);
  });

  _socket!.on('realtime', _handleRealtimeEvent);
  }

  void _handleRealtimeEvent(dynamic data) {
    if (_controller.isClosed) return;

    try {
      List<dynamic> metersData = [];
      if (data is List) {
        metersData = data;
      } else if (data is Map) {
        metersData = data.containsKey('SerialNumber') ? [data] : data.values.toList();
      } else {
        return;
      }

      for (var json in metersData) {
        if (json is! Map<String, dynamic>) continue;
        final meter = FlowMeter.fromJson(json);
        _meters[meter.serialNumber] = meter;
        onMeterUpdate?.call(meter);

        _offlineTimers[meter.serialNumber]?.cancel();
        _offlineTimers[meter.serialNumber] =
            Timer(Duration(milliseconds: ConfigService().offlineTimeoutMs), () {
          final m = _meters[meter.serialNumber];
          if (m != null) {
            m.isOnline = false;
            onMeterOffline?.call(m);
            _emitList();
          }
        });
      }

      _emitList();
    } catch (e, st) {
      assert(() {
        print('Error realtime: $e\n$st');
        return true;
      }());
    }
  }

  void _emitList() {
    if (!_controller.isClosed) {
      _controller.add(_meters.values.toList());
    }
  }

  void disconnect() {
    _offlineTimers.values.forEach((t) => t.cancel());
    _offlineTimers.clear();
    _socket?.dispose();
    _socket = null;
    _hasConnected = false;
    _backendConnected = false;
  }

  /// Solo llamar al cerrar la app por completo (no al navegar)
  void disposeService() {
    disconnect();
  }
}