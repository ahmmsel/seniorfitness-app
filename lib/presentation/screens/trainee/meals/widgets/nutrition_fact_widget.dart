import 'package:app/core/constants/app_text.dart';
import 'package:flutter/material.dart';

class NutritionFactWidget extends StatelessWidget {
  final String label;
  final String value;

  const NutritionFactWidget({
    super.key,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label: $value',
      style: TextStyle(fontSize: AppText.medium, fontWeight: FontWeight.w500),
    );
  }
}
