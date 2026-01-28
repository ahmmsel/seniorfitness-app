import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/presentation/screens/trainee/onboarding/personal_info_screen.dart';
import 'package:app/presentation/screens/trainee/onboarding/widgets/goal_option_widget.dart';
import 'package:app/presentation/widgets/hero_widget.dart';
import 'package:app/blocs/onboarding/onboarding_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class GoalScreen extends StatefulWidget {
  const GoalScreen({super.key});

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('حدد هدفك'), centerTitle: true),
      body: SingleChildScrollView(
        child: Column(
          children: <Widget>[
            const HeroWidget(path: 'assets/images/goal.png'),
            const SizedBox(height: AppSpacing.extraLarge),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Text(
                    'ما هو هدفك الرئيسي؟',
                    style: TextStyle(
                      fontSize: AppText.h1,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.small),
                  const Text(
                    'اختر الهدف الذي ترغب في تحقيقه من خلال برنامجنا التدريبي.',
                    style: TextStyle(fontSize: AppText.body),
                  ),
                  const SizedBox(height: AppSpacing.large),
                  GoalOptionWidget(
                    icon: Icons.balance,
                    title: 'خسارة الوزن',
                    description: 'فقدان الدهون وتحسين اللياقة العامة',
                    onTap: () {
                      context.read<OnboardingCubit>().setGoal('lose_weight');
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PersonalInfoScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16.0),
                  GoalOptionWidget(
                    icon: Icons.fitness_center,
                    title: 'بناء العضلات',
                    description: 'زيادة الكتلة العضلية والقوة',
                    onTap: () {
                      context.read<OnboardingCubit>().setGoal('build_muscle');
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PersonalInfoScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16.0),
                  GoalOptionWidget(
                    icon: Icons.monitor_heart_outlined,
                    title: 'تحسين اللياقة البدنية',
                    description: 'تعزيز صحة القلب والتحمل',
                    onTap: () {
                      context.read<OnboardingCubit>().setGoal('improve_cardio');
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PersonalInfoScreen(),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 16.0),
                  GoalOptionWidget(
                    icon: Icons.run_circle_outlined,
                    title: 'الحفاظ على اللياقة',
                    description: 'الحفاظ على نمط حياة صحي ونشيط',
                    onTap: () {
                      context.read<OnboardingCubit>().setGoal(
                        'maintain_fitness',
                      );
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PersonalInfoScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
