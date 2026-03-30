import 'package:flutter/material.dart';

class StatusCard extends StatelessWidget {
  final String label;
  final String value;
  final String unit;
  final bool isAlert;
  final bool isCritical;
  final IconData icon;

  const StatusCard({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.icon,
    this.isAlert = false,
    this.isCritical = false,
  });

  Color get _statusColor {
    if (isCritical) return const Color(0xFFFF4444);
    if (isAlert)    return const Color(0xFFFFAA00);
    return const Color(0xFF00DD88);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isAlert
              ? _statusColor.withValues(alpha: 0.5)
              : Colors.white12,
          width: isAlert ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, color: _statusColor, size: 14),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white54,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: _statusColor,
                  shape: BoxShape.circle,
                  boxShadow: isAlert
                      ? [
                          BoxShadow(
                            color: _statusColor.withValues(alpha: 0.6),
                            blurRadius: 5,
                          )
                        ]
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    color: isAlert ? _statusColor : Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(width: 3),
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text(
                    unit,
                    style: const TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                    ),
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