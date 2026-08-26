import 'package:flutter/material.dart';

class StatCardWidget extends StatelessWidget {
  final String label;
  final dynamic value;
  final IconData? icon;
  final Color accent;
  final Color iconBg;

  const StatCardWidget({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.accent = const Color(0xFF304443),
    this.iconBg = const Color(0xFFEBF1F0),
  });

  @override
  Widget build(BuildContext context) {
    final displayVal = value == null ? '—' : value.toString();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2C403E), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (icon != null)
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 16, color: accent),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            displayVal,
            style: const TextStyle(
              color: Color(0xFFF1F5F9),
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
