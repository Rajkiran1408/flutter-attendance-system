import 'package:flutter/material.dart';

class BadgeWidget extends StatelessWidget {
  final String label;
  final bool dot;
  final Color? color;
  final Color? bg;

  const BadgeWidget({
    super.key,
    required this.label,
    this.dot = false,
    this.color,
    this.bg,
  });

  @override
  Widget build(BuildContext context) {
    Color textColor;
    Color bgColor;

    final lower = label.toLowerCase();
    if (lower == 'present' || lower == 'admin' || lower == 'completed') {
      textColor = color ?? const Color(0xFF16A34A);
      bgColor = bg ?? const Color(0xFFF0FDF4);
    } else if (lower == 'absent' || lower == 'failed') {
      textColor = color ?? const Color(0xFFDC2626);
      bgColor = bg ?? const Color(0xFFFEF2F2);
    } else if (lower == 'late' || lower == 'staff' || lower == 'pending') {
      textColor = color ?? const Color(0xFFD97706);
      bgColor = bg ?? const Color(0xFFFFFBEB);
    } else if (lower == 'student') {
      textColor = color ?? const Color(0xFF2563EB);
      bgColor = bg ?? const Color(0xFFEFF6FF);
    } else {
      textColor = color ?? const Color(0xFF475569);
      bgColor = bg ?? const Color(0xFFF1F5F9);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: textColor.withOpacity(0.2), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: textColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
