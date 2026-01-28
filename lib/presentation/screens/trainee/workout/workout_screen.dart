import 'package:app/core/constants/app_colors.dart';
import 'package:app/presentation/screens/trainee/workout/workout_details_screen.dart';
import 'package:flutter/material.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  bool isFrontView = true;

  final List<Map<String, dynamic>> frontMusclePoints = [
    {'top': 150.0, 'left': 50.0, 'muscle': 'chest'},
    {'top': 110.0, 'left': 150.0, 'muscle': 'shoulders'},
    {'top': 170.0, 'right': 20.0, 'muscle': 'arms'},
    {'top': 190.0, 'left': 100.0, 'muscle': 'abs'},
    {'top': 340.0, 'left': 40.0, 'muscle': 'leg'},
  ];

  final List<Map<String, dynamic>> backMusclePoints = [
    {'top': 140.0, 'left': 60.0, 'muscle': 'back'},
  ];

  void _handleMuscleClick(String muscle) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WorkoutDetailsScreen(workout: muscle),
      ),
    );
  }

  void _toggleView() {
    setState(() {
      isFrontView = !isFrontView;
    });
  }

  @override
  Widget build(BuildContext context) {
    final points = isFrontView ? frontMusclePoints : backMusclePoints;
    final imagePath = isFrontView
        ? 'assets/images/front_body.png'
        : 'assets/images/back_body.png';

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final isSmallScreen = screenWidth < 360;
        final buttonPadding = isSmallScreen ? 10.0 : 14.0;
        final bottomSpacing = isSmallScreen ? 12.0 : 16.0;

        return Column(
          children: [
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Stack(
                    children: [
                      Image.asset(imagePath, fit: BoxFit.contain),
                      ...points.map((point) {
                        return Positioned(
                          top: point['top'] as double,
                          left: point['left'] as double?,
                          right: point['right'] as double?,
                          child: GestureDetector(
                            onTap: () =>
                                _handleMuscleClick(point['muscle'] as String),
                            child: Container(
                              width: 30.0,
                              height: 30.0,
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: bottomSpacing),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: ElevatedButton(
                  onPressed: _toggleView,
                  style: ElevatedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: buttonPadding),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(isFrontView ? 'عرض الظهر' : 'عرض الأمام'),
                ),
              ),
            ),
            SizedBox(height: bottomSpacing),
          ],
        );
      },
    );
  }
}
