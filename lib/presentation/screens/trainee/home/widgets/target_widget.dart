import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/presentation/screens/trainee/home/widgets/target_card_widget.dart';
import 'package:flutter/material.dart';

class TargetWidget extends StatelessWidget {
  final Map<String, dynamic> data;

  const TargetWidget({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'الاهداف',
          style: TextStyle(fontSize: AppText.h2, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSpacing.medium),
        TargetCardWidget(
          label: '${data['target_water_liters']} لتر',
          icon: Icons.water_drop,
          color: Colors.blue,
        ),
        const SizedBox(height: AppSpacing.tiny),
        Row(
          children: [
            Expanded(
              child: TargetCardWidget(
                label: '${data['target_calories']} سعره',
                icon: Icons.whatshot,
                color: Colors.deepOrange,
              ),
            ),
            const SizedBox(width: AppSpacing.tiny),
            Expanded(
              child: TargetCardWidget(
                label: '${data['target_steps']} خطوة',
                icon: Icons.directions_run,
                color: Colors.green,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
