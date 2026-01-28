import 'package:flutter/material.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';

class TargetCardWidget extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;

  const TargetCardWidget({
    super.key,
    required this.label,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Row(
          children: [
            Icon(icon, size: 40.0, color: color),
            const SizedBox(width: AppSpacing.small),
            Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [Text(label, style: TextStyle(fontSize: AppText.body))],
            ),
          ],
        ),
      ),
    );
  }
}
