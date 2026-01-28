import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:flutter/material.dart';

class RemainingTimeWidget extends StatelessWidget {
  final String label;
  final int value;

  const RemainingTimeWidget({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          height: 60,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10.0),
            color: AppColors.primary,
          ),
          child: Text(
            value.toString(),
            style: TextStyle(
              fontSize: AppText.medium,
              color: Colors.black,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Text(
          label,
          style: TextStyle(fontSize: AppText.body, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
