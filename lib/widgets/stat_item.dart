import 'package:flutter/material.dart';
import 'package:web_palee/utils/responsive_helper.dart';

/// Reusable statistics item widget
class StatItem extends StatelessWidget {
  final String number;
  final String label;
  final Color? textColor;

  const StatItem({
    super.key,
    required this.number,
    required this.label,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveHelper.isMobile(context);
    final defaultColor = textColor ?? Colors.white;

    return Column(
      children: [
        Text(
          number,
          style: TextStyle(
            fontSize: ResponsiveHelper.getResponsiveFontSize(
              context,
              mobile: 36,
              tablet: 42,
              desktop: 48,
            ),
            fontWeight: FontWeight.bold,
            color: defaultColor,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: ResponsiveHelper.getResponsiveFontSize(
              context,
              mobile: 14,
              tablet: 15,
              desktop: 16,
            ),
            color: defaultColor.withOpacity(0.9),
            fontWeight: FontWeight.w500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
