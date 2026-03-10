// lib/services/config_service.dart
import 'package:shared_preferences/shared_preferences.dart';

class ConfigService {
  static final ConfigService _instance = ConfigService._internal();
  factory ConfigService() => _instance;
  ConfigService._internal();

  static const String _keyServerUrl = 'server_url';
  static const String _keyOfflineTimeout = 'offline_timeout';
  static const String _keyAlertsEnabled = 'alerts_enabled';
  
  static const String _defaultServerUrl = 'http://192.168.1.176:3000';
  static const int _defaultOfflineTimeout = 10000; // 10 segundos en ms

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Server URL
  String get serverUrl => _prefs.getString(_keyServerUrl) ?? _defaultServerUrl;
  
  Future<void> setServerUrl(String url) async {
    await _prefs.setString(_keyServerUrl, url);
  }

  // Offline Timeout (en ms)
  int get offlineTimeoutMs => _prefs.getInt(_keyOfflineTimeout) ?? _defaultOfflineTimeout;
  
  int get offlineTimeoutSeconds => offlineTimeoutMs ~/ 1000;
  
  Future<void> setOfflineTimeout(int seconds) async {
    await _prefs.setInt(_keyOfflineTimeout, seconds * 1000);
  }

  // Alerts enabled
  bool get alertsEnabled => _prefs.getBool(_keyAlertsEnabled) ?? true;
  
  Future<void> setAlertsEnabled(bool enabled) async {
    await _prefs.setBool(_keyAlertsEnabled, enabled);
  }

  // Reset to defaults
  Future<void> resetToDefaults() async {
    await _prefs.remove(_keyServerUrl);
    await _prefs.remove(_keyOfflineTimeout);
    await _prefs.remove(_keyAlertsEnabled);
  }

  bool get isDarkMode => _prefs.getBool('dark_mode') ?? true;

Future<void> setDarkMode(bool value) async {
  await _prefs.setBool('dark_mode', value);
}


}