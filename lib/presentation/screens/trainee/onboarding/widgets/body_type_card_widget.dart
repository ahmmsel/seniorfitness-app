import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:flutter/material.dart';

class BodyTypeCardWidget extends StatelessWidget {
  final String imagePath;
  final String title;
  final VoidCallback onTap;

  const BodyTypeCardWidget({
    super.key,
    required this.imagePath,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10.0),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.medium),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10.0),
                  child: Image(
                    image: AssetImage(imagePath),
                    width: double.infinity,
                    height: 160.0,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.small),
              Text(
                title,
                style: TextStyle(
                  fontSize: AppText.body,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
