import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import '../models/sensor_reading.dart';
import '../services/api_service.dart';

class DashboardProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  // Current reading shown on gauges and 3D viewer
  SensorReading _current = SensorReading.initial();
  SensorReading get current => _current;

  // History for charts — last 100 readings
  List<SensorReading> _history = [];
  List<SensorReading> get history => _history;

  // Alert thresholds for chart lines
  Map<String, dynamic> _thresholds = {};
  Map<String, dynamic> get thresholds => _thresholds;

  // Connection state
  bool _connected = false;
  bool get connected => _connected;

  StreamSubscription? _wsSub;

  /// Called once when the dashboard screen opens
  Future<void> initialize() async {
    await _loadInitialData();
    _connectWebSocket();
  }

  Future<void> _loadInitialData() async {
    try {
      // Load history so charts aren't empty on startup
      _history    = await _api.fetchHistory();
      _thresholds = await _api.fetchThresholds();
      if (_history.isNotEmpty) {
        _current = _history.last;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to load initial data: $e');
    }
  }

  void _connectWebSocket() {
    final channel = _api.openWebSocket();

    _wsSub = channel.stream.listen(
      (message) {
        final data = json.decode(message as String) as Map<String, dynamic>;

        // First message is history dump — load it into chart
        if (data['type'] == 'history') {
          final readings = (data['readings'] as List)
              .map((r) => SensorReading.fromJson(r as Map<String, dynamic>))
              .toList();
          _history = readings;
          _connected = true;
          notifyListeners();
          return;
        }

        // All subsequent messages are individual readings
        final reading = SensorReading.fromJson(data);
        _current = reading;

        // Add to history, cap at 100
        _history.add(reading);
        if (_history.length > 100) {
          _history.removeAt(0);
        }

        notifyListeners();
      },
      onError: (error) {
        _connected = false;
        notifyListeners();
        debugPrint('WebSocket error: $error');
        // Retry after 3 seconds
        Future.delayed(const Duration(seconds: 3), _connectWebSocket);
      },
      onDone: () {
        _connected = false;
        notifyListeners();
        // Retry after 3 seconds
        Future.delayed(const Duration(seconds: 3), _connectWebSocket);
      },
    );
  }

  @override
  void dispose() {
    _wsSub?.cancel();
    super.dispose();
  }
}
