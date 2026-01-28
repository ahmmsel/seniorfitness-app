import 'dart:io';

import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/profile_summary.dart';
import 'package:app/data/services/profile_api_service.dart';
import 'package:app/core/constants/app_colors.dart';
import 'package:app/blocs/auth/auth_bloc.dart';
import 'package:app/blocs/auth/auth_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key, required this.summary});

  final ProfileSummary summary;

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final ProfileApiService _profileService = ProfileApiService();
  final ImagePicker _imagePicker = ImagePicker();

  late final TextEditingController _heightController;
  late final TextEditingController _weightController;
  File? _pickedImage;

  String? _goal;
  String? _level;
  String? _bodyType;

  bool _isSaving = false;
  bool _hasChanges = false;

  static const List<Map<String, String>> _goalOptions = [
    {'value': 'lose_weight', 'label': 'خسارة الوزن'},
    {'value': 'build_muscle', 'label': 'بناء العضلات'},
    {'value': 'improve_cardio', 'label': 'تحسين اللياقة'},
    {'value': 'maintain_fitness', 'label': 'الحفاظ على اللياقة'},
  ];

  static const List<Map<String, String>> _levelOptions = [
    {'value': 'sedentary', 'label': 'كسول'},
    {'value': 'lightly_active', 'label': 'نشط بخفة'},
    {'value': 'active', 'label': 'نشيط'},
    {'value': 'very_active', 'label': 'نشيط جداً'},
  ];

  static const List<Map<String, String>> _bodyTypes = [
    {'value': 'underweight', 'label': 'نحيف'},
    {'value': 'normal', 'label': 'عادي'},
    {'value': 'overweight', 'label': 'زيادة وزن'},
    {'value': 'obese', 'label': 'سمنة'},
  ];

  @override
  void initState() {
    super.initState();
    final profile = widget.summary.profile;
    _heightController = TextEditingController(
      text: profile.height?.toString() ?? '',
    );
    _weightController = TextEditingController(
      text: profile.weight?.toString() ?? '',
    );
    _goal = profile.goal ?? _goalOptions.first['value'];
    _level = profile.level ?? _levelOptions.first['value'];
    _bodyType = profile.bodyType ?? _bodyTypes.first['value'];
  }

  @override
  void dispose() {
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picked = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      imageQuality: 85,
    );
    if (picked == null) return;
    setState(() {
      _pickedImage = File(picked.path);
      _markChanged();
    });
  }

  void _markChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  String? _validateRequiredNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'هذا الحقل مطلوب';
    }
    return double.tryParse(value.trim()) == null
        ? 'أدخل قيمة رقمية صحيحة'
        : null;
  }

  double _parseRequiredDouble(TextEditingController controller) {
    return double.parse(controller.text.trim());
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _profileService.updateTraineeProfileData(
        height: _parseRequiredDouble(_heightController),
        weight: _parseRequiredDouble(_weightController),
        goal: _goal,
        level: _level,
        bodyType: _bodyType,
        profileImage: _pickedImage,
      );

      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _hasChanges = true;
      });

      // Trigger full app refresh
      context.read<AuthBloc>().add(const AuthRefreshRequested());

      Navigator.of(context).pop(true);
    } on ProfileUpdateException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('حاول مرة أخرى لاحقا')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        Navigator.of(context).pop(_hasChanges);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تحديث الملف الشخصي'),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(_hasChanges),
          ),
        ),
        body: Center(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = MediaQuery.of(context).size.width;
              final isSmallScreen = screenWidth < 360;
              final maxWidth = screenWidth > 600 ? 600.0 : double.infinity;
              final horizontalPadding = isSmallScreen
                  ? AppSpacing.small
                  : AppSpacing.medium;

              return SingleChildScrollView(
                child: Container(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  padding: EdgeInsets.all(horizontalPadding),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Profile image picker / preview
                        Center(
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              CircleAvatar(
                                radius: isSmallScreen ? 40 : 48,
                                backgroundColor: Colors.grey.shade200,
                                backgroundImage: _pickedImage != null
                                    ? FileImage(_pickedImage!) as ImageProvider
                                    : (widget.summary.profile.profileImage !=
                                              null
                                          ? NetworkImage(
                                              widget
                                                  .summary
                                                  .profile
                                                  .profileImage!,
                                            )
                                          : null),
                                child:
                                    _pickedImage == null &&
                                        widget.summary.profile.profileImage ==
                                            null
                                    ? Icon(
                                        Icons.person,
                                        size: isSmallScreen ? 40 : 48,
                                        color: Colors.grey,
                                      )
                                    : null,
                              ),
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Material(
                                  color: AppColors.primary,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: _pickImage,
                                    child: const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Icon(
                                        Icons.camera_alt,
                                        color: Colors.black,
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              if (_pickedImage != null)
                                Positioned(
                                  left: 0,
                                  bottom: 0,
                                  child: Material(
                                    color: Colors.white,
                                    shape: const CircleBorder(),
                                    child: InkWell(
                                      customBorder: const CircleBorder(),
                                      onTap: () => setState(() {
                                        _pickedImage = null;
                                        _markChanged();
                                      }),
                                      child: const Padding(
                                        padding: EdgeInsets.all(6.0),
                                        child: Icon(
                                          Icons.close,
                                          color: Colors.black,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        TextFormField(
                          controller: _heightController,
                          decoration: const InputDecoration(
                            labelText: 'الطول (سم)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: _validateRequiredNumber,
                          onChanged: (_) => _markChanged(),
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        TextFormField(
                          controller: _weightController,
                          decoration: const InputDecoration(
                            labelText: 'الوزن (كغ)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.number,
                          validator: _validateRequiredNumber,
                          onChanged: (_) => _markChanged(),
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        DropdownButtonFormField<String>(
                          key: ValueKey('goal-$_goal'),
                          initialValue: _goal,
                          decoration: const InputDecoration(
                            labelText: 'الهدف',
                            border: OutlineInputBorder(),
                          ),
                          items: _goalOptions
                              .map(
                                (option) => DropdownMenuItem<String>(
                                  value: option['value'],
                                  child: Text(option['label'] ?? ''),
                                ),
                              )
                              .toList(),
                          onChanged: _isSaving
                              ? null
                              : (value) {
                                  setState(() => _goal = value ?? _goal);
                                  _markChanged();
                                },
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        DropdownButtonFormField<String>(
                          key: ValueKey('level-$_level'),
                          initialValue: _level,
                          decoration: const InputDecoration(
                            labelText: 'مستوى النشاط',
                            border: OutlineInputBorder(),
                          ),
                          items: _levelOptions
                              .map(
                                (option) => DropdownMenuItem<String>(
                                  value: option['value'],
                                  child: Text(option['label'] ?? ''),
                                ),
                              )
                              .toList(),
                          onChanged: _isSaving
                              ? null
                              : (value) {
                                  setState(() => _level = value ?? _level);
                                  _markChanged();
                                },
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        DropdownButtonFormField<String>(
                          key: ValueKey('bodyType-$_bodyType'),
                          initialValue: _bodyType,
                          decoration: const InputDecoration(
                            labelText: 'نوع الجسم',
                            border: OutlineInputBorder(),
                          ),
                          items: _bodyTypes
                              .map(
                                (option) => DropdownMenuItem<String>(
                                  value: option['value'],
                                  child: Text(option['label'] ?? ''),
                                ),
                              )
                              .toList(),
                          onChanged: _isSaving
                              ? null
                              : (value) {
                                  setState(
                                    () => _bodyType = value ?? _bodyType,
                                  );
                                  _markChanged();
                                },
                        ),
                        const SizedBox(height: AppSpacing.large),
                        ElevatedButton.icon(
                          onPressed: _isSaving ? null : _saveProfile,
                          icon: _isSaving
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.save),
                          label: const Text('حفظ التعديلات'),
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.symmetric(
                              vertical: isSmallScreen ? 12 : AppSpacing.medium,
                            ),
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
