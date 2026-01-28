import 'package:app/core/constants/app_colors.dart';
import 'package:flutter/material.dart';

class BodyViewerWidget extends StatelessWidget {
  final bool isFront;
  final Function(String) onMuscleTap;

  const BodyViewerWidget({
    super.key,
    required this.isFront,
    required this.onMuscleTap,
  });

  @override
  Widget build(BuildContext context) {
    final image = isFront
        ? 'assets/images/front_body.png'
        : 'assets/images/back_body.png';

    final points = isFront ? _front : _back;

    return Stack(
      children: [
        Center(child: Image.asset(image)),
        ...points.map(
          (p) => Positioned(
            top: p['top'] as double?,
            left: p['left'] as double?,
            right: p['right'] as double?,
            child: GestureDetector(
              onTap: () => onMuscleTap(p['muscle'] as String),
              child: const _Dot(),
            ),
          ),
        ),
      ],
    );
  }
}

/// just a small separated reusable dot widget
class _Dot extends StatelessWidget {
  const _Dot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 25,
      height: 25,
      decoration: const BoxDecoration(
        color: AppColors.primary,
        shape: BoxShape.circle,
      ),
    );
  }
}

final _front = [
  {'top': 150.0, 'left': 50.0, 'muscle': 'Chest'},
  {'top': 110.0, 'left': 150.0, 'muscle': 'Shoulders'},
  {'top': 170.0, 'right': 20.0, 'muscle': 'Biceps'},
  {'top': 190.0, 'left': 100.0, 'muscle': 'Abs'},
  {'top': 340.0, 'left': 40.0, 'muscle': 'Quads'},
];

final _back = [
  {'top': 140.0, 'left': 60.0, 'muscle': 'Back'},
];
