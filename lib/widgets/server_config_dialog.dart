// lib/widgets/server_config_dialog.dart
import 'package:flutter/material.dart';
import '../services/config_service.dart';
import '../theme/app_theme.dart';

class ServerConfigDialog extends StatefulWidget {
  const ServerConfigDialog({super.key});

  @override
  State<ServerConfigDialog> createState() => _ServerConfigDialogState();
}

class _ServerConfigDialogState extends State<ServerConfigDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _ipController;
  late TextEditingController _portController;
  late TextEditingController _timeoutController;
  bool _useHttps = false;

  @override
  void initState() {
    super.initState();
    final config = ConfigService();
    final uri = Uri.parse(config.serverUrl);
    
    _ipController = TextEditingController(text: uri.host);
    _portController = TextEditingController(text: uri.port.toString());
    _timeoutController = TextEditingController(
      text: config.offlineTimeoutSeconds.toString(),
    );
    _useHttps = uri.scheme == 'https';
  }

  @override
  void dispose() {
    _ipController.dispose();
    _portController.dispose();
    _timeoutController.dispose();
    super.dispose();
  }

  String? _validateIp(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ingrese una IP';
    }
    // Validación básica de IP
    final ipRegex = RegExp(r'^(\d{1,3}\.){3}\d{1,3}$|^localhost$');
    if (!ipRegex.hasMatch(value) && value != 'localhost') {
      return 'IP inválida (ej: 192.168.1.100)';
    }
    return null;
  }

  String? _validatePort(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ingrese un puerto';
    }
    final port = int.tryParse(value);
    if (port == null || port < 1 || port > 65535) {
      return 'Puerto inválido (1-65535)';
    }
    return null;
  }

  String? _validateTimeout(String? value) {
    if (value == null || value.isEmpty) {
      return 'Ingrese timeout';
    }
    final timeout = int.tryParse(value);
    if (timeout == null || timeout < 1 || timeout > 60) {
      return 'Timeout entre 1-60 segundos';
    }
    return null;
  }

  Future<void> _saveConfig() async {
    if (!_formKey.currentState!.validate()) return;

    final scheme = _useHttps ? 'https' : 'http';
    final url = '$scheme://${_ipController.text}:${_portController.text}';
    final timeout = int.parse(_timeoutController.text);

    await ConfigService()
      ..setServerUrl(url)
      ..setOfflineTimeout(timeout);

    if (mounted) {
      Navigator.of(context).pop(true);
      
      // Mostrar mensaje de éxito
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Configuración guardada. Reinicie la conexión.'),
          backgroundColor: AppColors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Configurar Servidor'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Protocolo
         
              const SizedBox(height: 16),
              
              Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        const Text('Protocolo: '),
                        ChoiceChip(
                          label: const Text('http'),
                          selected: !_useHttps,
                          onSelected: (selected) {
                            if (selected) setState(() => _useHttps = false);
                          },
                        ),
                        ChoiceChip(
                          label: const Text('https'),
                          selected: _useHttps,
                          onSelected: (selected) {
                            if (selected) setState(() => _useHttps = true);
                          },
                        ),
                      ],
                    ),
                                  // IP
              TextFormField(
                controller: _ipController,
                decoration: const InputDecoration(
                  labelText: 'Dirección IP',
                  hintText: 'ej: 192.168.1.100',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.dns_rounded),
                ),
                validator: _validateIp,
              ),
              const SizedBox(height: 12),
              
              // Puerto
              TextFormField(
                controller: _portController,
                decoration: const InputDecoration(
                  labelText: 'Puerto',
                  hintText: '3000',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.numbers_rounded),
                ),
                keyboardType: TextInputType.number,
                validator: _validatePort,
              ),
              const SizedBox(height: 12),
              
              // Timeout
              TextFormField(
                controller: _timeoutController,
                decoration: const InputDecoration(
                  labelText: 'Timeout offline (segundos)',
                  hintText: '10',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.timer_rounded),
                  suffixText: 'seg',
                ),
                keyboardType: TextInputType.number,
                validator: _validateTimeout,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _saveConfig,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.green,
            foregroundColor: Colors.white,
          ),
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}