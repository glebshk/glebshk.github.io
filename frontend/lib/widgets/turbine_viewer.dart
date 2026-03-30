import 'package:flutter/material.dart';
import '../models/sensor_reading.dart';

class TurbineViewer extends StatelessWidget {
  final SensorReading reading;

  const TurbineViewer({super.key, required this.reading});

  Color get _alertColor {
    switch (reading.status) {
      case 'critical':
        return const Color(0xFFFF4444);
      case 'warning':
        return const Color(0xFFFFAA00);
      default:
        return const Color(0xFF00DD88);
    }
  }

  String get _statusLabel {
    if (reading.alerts.isEmpty) return 'ALL SYSTEMS NORMAL';
    return '${reading.alerts.map((a) => a.toUpperCase()).join(' + ')} ALERT';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: reading.alerts.isNotEmpty
              ? _alertColor.withValues(alpha: 0.5)
              : Colors.white12,
          width: reading.alerts.isNotEmpty ? 2 : 1,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'DIGITAL TWIN',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _alertColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: _alertColor.withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: _alertColor,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: _alertColor.withValues(alpha: 0.8),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              _statusLabel,
                              softWrap: true,
                              style: TextStyle(
                                color: _alertColor,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 600),
                child: Image.asset(
                  reading.turbineImagePath,
                  key: ValueKey(reading.turbineImagePath),
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stack) => const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.wind_power,
                            color: Colors.white24, size: 48),
                        SizedBox(height: 8),
                        Text(
                          'Image not found\nCheck assets/images/',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.white24, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text(
                      'POWER OUTPUT',
                      style: TextStyle(
                          color: Colors.white38,
                          fontSize: 10,
                          letterSpacing: 1),
                    ),
                    const Spacer(),
                    Text(
                      '${reading.powerOutput.toStringAsFixed(2)} MW',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (reading.powerOutput / 2.0).clamp(0.0, 1.0),
                    backgroundColor: Colors.white10,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      reading.powerOutput > 1.5
                          ? const Color(0xFF00DD88)
                          : reading.powerOutput > 0.5
                              ? const Color(0xFFFFAA00)
                              : const Color(0xFFFF4444),
                    ),
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}