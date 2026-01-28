import 'package:app/core/constants/app_spacing.dart';
import 'package:app/presentation/screens/trainee/onboarding/widgets/body_type_card_widget.dart';
import 'package:app/presentation/screens/trainee/trainee_navigation.dart';
import 'package:app/blocs/auth/auth_bloc.dart';
import 'package:app/blocs/auth/auth_event.dart';
import 'package:app/blocs/onboarding/onboarding_cubit.dart';
import 'package:app/blocs/onboarding/onboarding_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BodyTypeScreen extends StatelessWidget {
  const BodyTypeScreen({super.key});

  static final List<Map<String, dynamic>> _bodyTypes = [
    {
      'type': 'underweight',
      'title': 'نحيف',
      'image': 'assets/images/underweight.png',
    },
    {'type': 'normal', 'title': 'عادي', 'image': 'assets/images/normal.png'},
    {
      'type': 'overweight',
      'title': 'زياده في الوزن',
      'image': 'assets/images/overweight.png',
    },
    {'type': 'obese', 'title': 'سمين', 'image': 'assets/images/obese.png'},
  ];

  Future<void> _handleBodyTypeSelection(
    BuildContext context,
    String bodyType,
  ) async {
    final cubit = context.read<OnboardingCubit>();

    try {
      cubit.setBodyType(bodyType);
      await cubit.createTraineeProfile();
      if (!context.mounted) return;
      context.read<AuthBloc>().add(const AuthCheckRequested());

      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const TraineeNavigation()),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('حاول مرة أخرى لاحقا')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(title: const Text('نوع الجسم'), centerTitle: true),
          body: Stack(
            children: [
              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.medium,
                  ),
                  child: GridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 4.0,
                    crossAxisSpacing: 4.0,
                    shrinkWrap: true,
                    childAspectRatio: 1,
                    children: _bodyTypes.map((type) {
                      final image = type['image'] as String;
                      final title = type['title'] as String;
                      final value = type['type'] as String;

                      return BodyTypeCardWidget(
                        imagePath: image,
                        title: title,
                        onTap: state.isLoading
                            ? () {}
                            : () => _handleBodyTypeSelection(context, value),
                      );
                    }).toList(),
                  ),
                ),
              ),
              if (state.isLoading)
                Container(
                  color: Colors.black26,
                  child: const Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        );
      },
    );
  }
}
