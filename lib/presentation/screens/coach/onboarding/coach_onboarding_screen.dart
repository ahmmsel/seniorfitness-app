import 'dart:io';

import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/presentation/screens/coach/coach_navigation.dart';
import 'package:app/blocs/auth/auth_bloc.dart';
import 'package:app/blocs/auth/auth_event.dart';
import 'package:app/blocs/onboarding/onboarding_cubit.dart';
import 'package:app/blocs/onboarding/onboarding_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CoachOnboardingScreen extends StatefulWidget {
  const CoachOnboardingScreen({super.key});

  @override
  State<CoachOnboardingScreen> createState() => _CoachOnboardingScreenState();
}

class _CoachOnboardingScreenState extends State<CoachOnboardingScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers for text fields
  final TextEditingController _descController = TextEditingController();
  final TextEditingController _yearsController = TextEditingController();
  final TextEditingController _nutriPriceController = TextEditingController();
  final TextEditingController _workoutPriceController = TextEditingController();
  final TextEditingController _fullPriceController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  XFile? _profileImage;

  @override
  void dispose() {
    _descController.dispose();
    _yearsController.dispose();
    _nutriPriceController.dispose();
    _workoutPriceController.dispose();
    _fullPriceController.dispose();
    super.dispose();
  }

  Future<void> _pickProfileImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
      maxWidth: 1024,
      maxHeight: 1024,
    );

    if (picked != null) {
      setState(() => _profileImage = picked);
      if (mounted) {
        context.read<OnboardingCubit>().updateCoachProfile(
          profileImagePath: picked.path,
        );
      }
    }
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      // الوصول إلى الـ Cubit
      final cubit = context.read<OnboardingCubit>();

      // تحديث الـ Cubit بالقيم النهائية
      cubit.updateCoachProfile(
        description: _descController.text.trim(),
        yearsOfExperience: double.tryParse(_yearsController.text),
        nutritionPrice: double.tryParse(_nutriPriceController.text),
        workoutPrice: double.tryParse(_workoutPriceController.text),
        fullPackagePrice: double.tryParse(_fullPriceController.text),
        profileImagePath: _profileImage?.path,
      );

      try {
        // استخدام دالة الإرسال الخاصة بالمدرب
        await cubit.createCoachProfile();
        if (!mounted) return;
        context.read<AuthBloc>().add(const AuthCheckRequested());

        // **التعامل مع النجاح:**

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إنشاء الملف الشخصي بنجاح!'),
            backgroundColor: AppColors.primary,
          ),
        );

        // إعادة التوجيه إلى الشاشة الرئيسية أو أي شاشة أخرى
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const CoachNavigation()),
        );
      } catch (e) {
        // **التعامل مع الأخطاء:**
        if (mounted) {
          String message = 'فشل إنشاء الملف الشخصي. يرجى المحاولة مرة أخرى.';
          if (e is DioException) {
            final response = e.response?.data;
            if (response != null && response['message'] != null) {
              message = response['message'].toString();
            } else if (e.response?.statusCode == 422) {
              message = 'فشل التحقق من البيانات. تحقق من الحقول المطلوبة.';
            }
          } else if (e is Exception) {
            message = e.toString().replaceFirst('Exception: ', '');
          }

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              'إعداد الملف الشخصي للمدرب',
              style: TextStyle(
                fontSize: AppText.h3,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            elevation: 0,
          ),
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.medium),
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildImagePicker(state),
                      const SizedBox(height: AppSpacing.large),
                      const SizedBox(height: AppSpacing.medium),
                      Text(
                        'تخصصك',
                        style: Theme.of(context).textTheme.titleLarge,
                        textDirection:
                            TextDirection.rtl, // تحديد اتجاه النص لليمين
                      ),
                      const SizedBox(height: AppSpacing.small),
                      _buildSpecialtyDropdown(state),

                      const SizedBox(height: AppSpacing.large),
                      _buildNumericField(
                        controller: _yearsController,
                        label: 'سنوات الخبرة *',
                        hint: 'مثال: 5',
                        // استخدام دالة تحديث المدرب في المزود الموحد
                        onChanged: (value) =>
                            context.read<OnboardingCubit>().updateCoachProfile(
                              yearsOfExperience: double.tryParse(value),
                            ),
                      ),

                      const SizedBox(height: AppSpacing.large),
                      Text(
                        'التسعير (شهرياً)',
                        style: Theme.of(context).textTheme.titleLarge!.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                      const SizedBox(height: AppSpacing.small),
                      _buildNumericField(
                        controller: _nutriPriceController,
                        label: 'سعر خطة التغذية *',
                        hint: '0.00',
                        onChanged: (value) =>
                            context.read<OnboardingCubit>().updateCoachProfile(
                              nutritionPrice: double.tryParse(value),
                            ),
                      ),
                      const SizedBox(height: AppSpacing.medium),
                      _buildNumericField(
                        controller: _workoutPriceController,
                        label: 'سعر خطة التمرين *',
                        hint: '0.00',
                        onChanged: (value) =>
                            context.read<OnboardingCubit>().updateCoachProfile(
                              workoutPrice: double.tryParse(value),
                            ),
                      ),
                      const SizedBox(height: AppSpacing.medium),
                      _buildNumericField(
                        controller: _fullPriceController,
                        label: 'سعر الباقة الكاملة *',
                        hint: '0.00',
                        onChanged: (value) =>
                            context.read<OnboardingCubit>().updateCoachProfile(
                              fullPackagePrice: double.tryParse(value),
                            ),
                      ),

                      const SizedBox(height: AppSpacing.large),
                      _buildDescriptionField(state),

                      const SizedBox(height: AppSpacing.extraLarge * 2),
                      _buildSubmitButton(state),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildImagePicker(OnboardingState state) {
    final theme = Theme.of(context);
    final image = _profileImage;
    ImageProvider? preview;
    if (image != null) {
      preview = FileImage(File(image.path));
    }

    return Center(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: theme.colorScheme.surface,
            foregroundImage: preview,
            onForegroundImageError: preview != null ? (_, __) {} : null,
            child: preview == null
                ? Icon(
                    Icons.person,
                    size: 40,
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  )
                : null,
          ),
          const SizedBox(height: AppSpacing.small),
          TextButton.icon(
            onPressed: state.isLoading ? null : () => _pickProfileImage(),
            icon: const Icon(Icons.photo_camera_back),
            label: const Text('إضافة صورة شخصية'),
          ),
        ],
      ),
    );
  }

  // ترجمة حقول القائمة المنسدلة (Dropdown)
  Widget _buildSpecialtyDropdown(OnboardingState state) {
    // دالة مساعدة لترجمة قيمة التخصص من الأنجليزية إلى العربية
    String translateSpecialty(String specialty) {
      switch (specialty) {
        case 'nutrition':
          return 'خطط تغذية';
        case 'workout':
          return 'خطط تمارين';
        case 'both':
          return 'تغذية وتمارين معاً';
        default:
          return specialty;
      }
    }

    return DropdownButtonFormField<String>(
      // الوصول إلى حالة ملف المدرب من الـ state
      initialValue: state.coachProfile.specialty,
      decoration: InputDecoration(
        labelText: 'اختر تخصصك الرئيسي *',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.small),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.small),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.small),
          borderSide: const BorderSide(color: AppColors.primary, width: 2.0),
        ),
        contentPadding: const EdgeInsets.symmetric(
          vertical: AppSpacing.small,
          horizontal: AppSpacing.medium,
        ),
      ),
      // استخدام قائمة التخصصات الثابتة من OnboardingState
      items: OnboardingState.specialties.map((String specialty) {
        return DropdownMenuItem<String>(
          value: specialty,
          // عرض الاسم المترجم
          child: Text(translateSpecialty(specialty)),
        );
      }).toList(),
      onChanged: (String? newValue) {
        context.read<OnboardingCubit>().updateCoachProfile(
          specialty: newValue,
        ); // استخدام دالة التحديث الجديدة
      },
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'الرجاء اختيار تخصص.';
        }
        return null;
      },
    );
  }

  // ترجمة حقول الإدخال الرقمية
  Widget _buildNumericField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required ValueChanged<String> onChanged,
  }) {
    return TextFormField(
      controller: controller,
      textAlign: TextAlign.right, // محاذاة لليمين
      textDirection:
          TextDirection.ltr, // استخدام اتجاه النص من اليسار لـ الأرقام
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
      ],
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.small),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.small),
          borderSide: const BorderSide(color: AppColors.primary, width: 2.0),
        ),
      ),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'هذا الحقل مطلوب.';
        }
        final number = double.tryParse(value);
        if (number == null || number < 0) {
          return 'يجب أن يكون رقماً صالحاً وموجباً.';
        }
        return null;
      },
    );
  }

  // ترجمة حقل الوصف
  Widget _buildDescriptionField(OnboardingState state) {
    return TextFormField(
      controller: _descController,
      maxLines: 4,
      maxLength: 300,
      textAlign: TextAlign.right, // محاذاة لليمين
      decoration: InputDecoration(
        labelText: 'نبذة عنك (اختياري)',
        hintText: 'أخبرنا عن فلسفتك في التدريب، خبرتك، وأسلوبك...',
        alignLabelWithHint: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.small),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.small),
          borderSide: const BorderSide(color: AppColors.primary, width: 2.0),
        ),
      ),
      onSaved: (value) {
        context.read<OnboardingCubit>().updateCoachProfile(
          description: value,
        ); // استخدام دالة التحديث الجديدة
      },
    );
  }

  // ترجمة زر الإرسال
  Widget _buildSubmitButton(OnboardingState state) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        // استخدام علامة التحميل (isLoading) من الـ state
        onPressed: state.isLoading ? null : _submitForm,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.small),
          ),
          elevation: 0,
        ),
        child: state.isLoading
            ? const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 3.0),
              )
            : Text(
                'إكمال الملف الشخصي',
                style: TextStyle(
                  fontSize: AppText.medium,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
      ),
    );
  }
}
