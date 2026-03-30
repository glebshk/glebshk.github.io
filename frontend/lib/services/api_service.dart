import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:web_socket_channel/web_socket_channel.dart';
import '../models/sensor_reading.dart';

class ApiService {
  static const String _baseUrl = 'http://localhost:8000';
  static const String _wsUrl   = 'ws://localhost:8000/ws';

  /// Fetch the most recent sensor reading via REST
  Future<SensorReading> fetchLatest() async {
    final response = await http.get(Uri.parse('$_baseUrl/data/latest'));
    if (response.statusCode == 200) {
      return SensorReading.fromJson(
        json.decode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception('Failed to fetch latest reading');
  }

  /// Fetch last 100 readings for chart history via REST
  Future<List<SensorReading>> fetchHistory() async {
    final response = await http.get(Uri.parse('$_baseUrl/data/history'));
    if (response.statusCode == 200) {
      final body     = json.decode(response.body) as Map<String, dynamic>;
      final readings = body['readings'] as List;
      return readings
      ///functional mapping for the sake of elegance
          .map((r) => SensorReading.fromJson(r as Map<String, dynamic>))
          .toList();
    }
    throw Exception('Failed to fe{}tch history');
  }

  /// Fetch alert thresholds for chart threshold lines
  Future<Map<String, dynamic>> fetchThresholds() async {
    final response = await http.get(Uri.parse('$_baseUrl/thresholds'));
    if (response.statusCode == 200) {
      return json.decode(response.body) as Map<String, dynamic>;
    }
    throw Exception('Failed to fetch thresholds');
  }

  /// Open a WebSocket connection for live streaming data
  WebSocketChannel openWebSocket() {
    return WebSocketChannel.connect(Uri.parse(_wsUrl));
  }
}