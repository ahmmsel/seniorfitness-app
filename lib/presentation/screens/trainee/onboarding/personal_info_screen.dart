import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/presentation/screens/trainee/onboarding/body_type_screen.dart';
import 'package:app/presentation/widgets/hero_widget.dart';
import 'package:app/blocs/onboarding/onboarding_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PersonalInfoScreen extends StatefulWidget {
  const PersonalInfoScreen({super.key});

  @override
  State<PersonalInfoScreen> createState() => _PersonalInfoScreenState();
}

class _PersonalInfoScreenState extends State<PersonalInfoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  String _selectedLevel = 'active';

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _onNext() {
    if (!_formKey.currentState!.validate()) return;

    final height = double.parse(_heightController.text.trim());
    final weight = double.parse(_weightController.text.trim());

    context.read<OnboardingCubit>().setPersonalInfo(
      height: height,
      weight: weight,
      level: _selectedLevel,
    );

    if (mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const BodyTypeScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('الملف الشخصي'), centerTitle: true),
      body: SingleChildScrollView(
        child: Column(
          children: [
            const HeroWidget(path: 'assets/images/personal_information.png'),
            const SizedBox(height: AppSpacing.extraLarge),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.medium,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  children: <Widget>[
                    TextFormField(
                      controller: _heightController,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'الطول (cm)',
                        border: OutlineInputBorder(),
                        helperText: '50 - 300 سم',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'الرجاء إدخال الطول';
                        }
                        final height = double.tryParse(value.trim());
                        if (height == null) {
                          return 'الرجاء إدخال رقم صحيح';
                        }
                        if (height < 50 || height > 300) {
                          return 'الطول يجب أن يكون بين 50 و 300 سم';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    TextFormField(
                      controller: _weightController,
                      keyboardType: TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: InputDecoration(
                        labelText: 'الوزن (kg)',
                        border: OutlineInputBorder(),
                        helperText: '20 - 500 كجم',
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'الرجاء إدخال الوزن';
                        }
                        final weight = double.tryParse(value.trim());
                        if (weight == null) {
                          return 'الرجاء إدخال رقم صحيح';
                        }
                        if (weight < 20 || weight > 500) {
                          return 'الوزن يجب أن يكون بين 20 و 500 كجم';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    DropdownButtonFormField(
                      initialValue: _selectedLevel,
                      items: const [
                        DropdownMenuItem(
                          value: 'sedentary',
                          child: Text('كَسُول'),
                        ),
                        DropdownMenuItem(
                          value: 'lightly_active',
                          child: Text('نشط بخفة'),
                        ),
                        DropdownMenuItem(value: 'active', child: Text('نشيط')),
                        DropdownMenuItem(
                          value: 'very_active',
                          child: Text('نشيط جدا'),
                        ),
                      ],
                      decoration: InputDecoration(
                        labelText: 'اختر مستواك',
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        setState(() => _selectedLevel = value as String);
                      },
                    ),
                    const SizedBox(height: AppSpacing.medium),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _onNext,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: EdgeInsets.symmetric(
                            vertical: AppSpacing.medium,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                        ),
                        child: Text(
                          'متابعة',
                          style: TextStyle(
                            fontSize: AppText.body,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
