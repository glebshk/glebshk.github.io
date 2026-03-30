import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/dashboard_provider.dart';
import '../widgets/turbine_viewer.dart';
import '../widgets/sensor_chart.dart';
import '../widgets/status_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF13131F),
      body: Consumer<DashboardProvider>(
        builder: (context, provider, _) {
          final current = provider.current;
          ///final connect = provider.pass(_self->)
          final history = provider.history;
          final thresholds = provider.thresholds;

          double? tMin(String key) =>
              (thresholds[key]?['min'] as num?)?.toDouble();
          double? tMax(String key) =>
              (thresholds[key]?['max'] as num?)?.toDouble();

          return Column(
            children: [
              // ── Top bar ──────────────────────────────────────────────
              Container(
                height: 56,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: const BoxDecoration(
                  color: Color(0xFF1E1E2E),
                  border: Border(
                    bottom: BorderSide(color: Colors.white12),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.wind_power,
                      color: Color(0xFF00DD88),
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'IoT Digital Twin Dashboard',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      '— Wind Turbine Monitor',
                      style: TextStyle(color: Colors.white38, fontSize: 14),
                    ),
                    const Spacer(),
                    // Connection status pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: provider.connected
                            ? const Color(0xFF00DD88).withValues(alpha: 0.15)
                            : Colors.red.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: provider.connected
                                  ? const Color(0xFF00DD88)
                                  : Colors.red,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            provider.connected ? 'LIVE' : 'CONNECTING...',
                            style: TextStyle(
                              color: provider.connected
                                  ? const Color(0xFF00DD88)
                                  : Colors.red,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── Main content ─────────────────────────────────────────
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left — turbine 3D viewer
                      SizedBox(
                        width: 340,
                        child: TurbineViewer(reading: current),
                      ),
                      const SizedBox(width: 16),

                      // Right — status cards + charts
                      Expanded(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              // Status cards — one per sensor
                              IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: StatusCard(
                                        label: 'RPM',
                                        value: current.rpm.toStringAsFixed(1),
                                        unit: 'rpm',
                                        icon: Icons.rotate_right,
                                        isAlert:
                                            current.alerts.contains('rpm'),
                                        isCritical:
                                            current.status == 'critical' &&
                                                current.alerts.contains('rpm'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: StatusCard(
                                        label: 'Temperature',
                                        value: current.temperature
                                            .toStringAsFixed(1),
                                        unit: '°C',
                                        icon: Icons.thermostat,
                                        isAlert: current.alerts
                                            .contains('temperature'),
                                        isCritical:
                                            current.status == 'critical' &&
                                                current.alerts
                                                    .contains('temperature'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: StatusCard(
                                        label: 'Vibration',
                                        value: current.vibration
                                            .toStringAsFixed(2),
                                        unit: 'm/s²',
                                        icon: Icons.vibration,
                                        isAlert: current.alerts
                                            .contains('vibration'),
                                        isCritical:
                                            current.status == 'critical' &&
                                                current.alerts
                                                    .contains('vibration'),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: StatusCard(
                                        label: 'Wind Speed',
                                        value: current.windSpeed
                                            .toStringAsFixed(1),
                                        unit: 'm/s',
                                        icon: Icons.air,
                                        isAlert: current.alerts
                                            .contains('wind_speed'),
                                        isCritical:
                                            current.status == 'critical' &&
                                                current.alerts
                                                    .contains('wind_speed'),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Charts — one per sensor
                              SensorChart(
                                label: 'RPM',
                                unit: 'rpm',
                                color: const Color(0xFF4E9FE5),
                                history: history,
                                valueSelector: (r) => r.rpm,
                                thresholdMin: tMin('rpm'),
                                thresholdMax: tMax('rpm'),
                              ),
                              const SizedBox(height: 12),
                              SensorChart(
                                label: 'Temperature',
                                unit: '°C',
                                color: const Color(0xFFFF7043),
                                history: history,
                                valueSelector: (r) => r.temperature,
                                thresholdMin: tMin('temperature'),
                                thresholdMax: tMax('temperature'),
                              ),
                              const SizedBox(height: 12),
                              SensorChart(
                                label: 'Vibration',
                                unit: 'm/s²',
                                color: const Color(0xFFAB47BC),
                                history: history,
                                valueSelector: (r) => r.vibration,
                                thresholdMin: tMin('vibration'),
                                thresholdMax: tMax('vibration'),
                              ),
                              const SizedBox(height: 12),
                              SensorChart(
                                label: 'Wind Speed',
                                unit: 'm/s',
                                color: const Color(0xFF26C6DA),
                                history: history,
                                valueSelector: (r) => r.windSpeed,
                                thresholdMin: tMin('wind_speed'),
                                thresholdMax: tMax('wind_speed'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}