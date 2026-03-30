class SensorReading {
  final String timestamp;
  final double rpm;
  final double temperature;
  final double vibration;
  final double windSpeed;
  final double powerOutput;
  final List<String> alerts;
  final String status;

  SensorReading({
    required this.timestamp,
    required this.rpm,
    required this.temperature,
    required this.vibration,
    required this.windSpeed,
    required this.powerOutput,
    required this.alerts,
    required this.status,
  });

  String get primaryAlert => alerts.isNotEmpty ? alerts.first : 'none';

  String get turbineImagePath {
    if (status == 'critical') {
      return 'assets/images/Untitled.png';
    }
    switch (primaryAlert) {
      case 'rpm':
        return 'assets/images/rpm_alert.png';
      case 'temperature':
        return 'assets/images/temp.png';
      case 'vibration':
        return 'assets/images/alert_vibration.png';
      default:
        return 'assets/images/turbine_success.png';
    }
  }

  factory SensorReading.fromJson(Map<String, dynamic> json) {
    return SensorReading(
      timestamp:   json['timestamp'] as String,
      rpm:         (json['rpm'] as num).toDouble(),
      temperature: (json['temperature'] as num).toDouble(),
      vibration:   (json['vibration'] as num).toDouble(),
      windSpeed:   (json['wind_speed'] as num).toDouble(),
      powerOutput: (json['power_output'] as num).toDouble(),
      alerts:      List<String>.from(json['alerts'] as List),
      status:      json['status'] as String,
    );
  }

  factory SensorReading.initial() {
    return SensorReading(
      timestamp:   DateTime.now().toIso8601String(),
      rpm:         0,
      temperature: 0,
      vibration:   0,
      windSpeed:   0,
      powerOutput: 0,
      alerts:      [],
      status:      'normal',
    );
  }
}