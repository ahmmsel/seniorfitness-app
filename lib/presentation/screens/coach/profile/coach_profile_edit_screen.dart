import 'dart:io';

import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/coach_profile_summary.dart';
import 'package:app/data/services/profile_api_service.dart';
import 'package:app/blocs/auth/auth_bloc.dart';
import 'package:app/blocs/auth/auth_event.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

class CoachProfileEditScreen extends StatefulWidget {
  const CoachProfileEditScreen({super.key, required this.summary});

  final CoachProfileSummary summary;

  @override
  State<CoachProfileEditScreen> createState() => _CoachProfileEditScreenState();
}

class _CoachProfileEditScreenState extends State<CoachProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final ProfileApiService _profileService = ProfileApiService();
  final ImagePicker _imagePicker = ImagePicker();

  late final TextEditingController _descriptionController;
  late final TextEditingController _yearsController;
  late final TextEditingController _nutritionPriceController;
  late final TextEditingController _workoutPriceController;
  late final TextEditingController _fullPackagePriceController;

  String? _specialty;

  bool _isSaving = false;
  bool _hasChanges = false;
  File? _pickedImage;
  bool _removeAvatar = false;

  static const List<Map<String, String>> _specialtyOptions = [
    {'value': 'nutrition', 'label': 'خطط التغذية'},
    {'value': 'workout', 'label': 'خطط التمرين'},
    {'value': 'both', 'label': 'برامج شاملة'},
  ];

  @override
  void initState() {
    super.initState();
    final summary = widget.summary;
    _descriptionController = TextEditingController(
      text: summary.description ?? '',
    );
    _yearsController = TextEditingController(
      text: summary.yearsOfExperience?.toString() ?? '',
    );
    _nutritionPriceController = TextEditingController(
      text: summary.nutritionPrice?.toString() ?? '',
    );
    _workoutPriceController = TextEditingController(
      text: summary.workoutPrice?.toString() ?? '',
    );
    _fullPackagePriceController = TextEditingController(
      text: summary.fullPackagePrice?.toString() ?? '',
    );
    _specialty = summary.specialty ?? _specialtyOptions.first['value'];
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _yearsController.dispose();
    _nutritionPriceController.dispose();
    _workoutPriceController.dispose();
    _fullPackagePriceController.dispose();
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
      _removeAvatar = false;
      _markChanged();
    });
  }

  void _markChanged() {
    if (!_hasChanges) {
      setState(() => _hasChanges = true);
    }
  }

  String? _validateOptionalNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return double.tryParse(value.trim()) == null
        ? 'أدخل قيمة رقمية صحيحة'
        : null;
  }

  double? _parseOptionalDouble(TextEditingController controller) {
    final raw = controller.text.trim();
    if (raw.isEmpty) return null;
    return double.tryParse(raw);
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSaving = true);

    try {
      await _profileService.updateCoachProfileData(
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        specialty: _specialty,
        yearsOfExperience: _parseOptionalDouble(_yearsController),
        nutritionPrice: _parseOptionalDouble(_nutritionPriceController),
        workoutPrice: _parseOptionalDouble(_workoutPriceController),
        fullPackagePrice: _parseOptionalDouble(_fullPackagePriceController),
        profileImage: _pickedImage,
        removeAvatar: _removeAvatar ? true : null,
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
          title: const Text('تعديل ملف المدرب'),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.of(context).pop(_hasChanges),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.medium),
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
                        radius: 48,
                        backgroundColor: Colors.grey.shade200,
                        backgroundImage: _pickedImage != null
                            ? FileImage(_pickedImage!) as ImageProvider
                            : (widget.summary.profileImage != null
                                  ? NetworkImage(widget.summary.profileImage!)
                                  : null),
                        child:
                            _pickedImage == null &&
                                widget.summary.profileImage == null
                            ? const Icon(
                                Icons.person,
                                size: 48,
                                color: Colors.grey,
                              )
                            : null,
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Material(
                          color: Theme.of(context).colorScheme.primary,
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
                      if (_pickedImage != null ||
                          widget.summary.profileImage != null)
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
                                _removeAvatar = true;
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
                const SizedBox(height: AppSpacing.large),
                DropdownButtonFormField<String>(
                  key: ValueKey('specialty-$_specialty'),
                  initialValue: _specialty,
                  decoration: const InputDecoration(
                    labelText: 'التخصص',
                    border: OutlineInputBorder(),
                  ),
                  items: _specialtyOptions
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
                          setState(() => _specialty = value ?? _specialty);
                          _markChanged();
                        },
                ),
                const SizedBox(height: AppSpacing.medium),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'نبذة عنك',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 4,
                  onChanged: (_) => _markChanged(),
                ),
                const SizedBox(height: AppSpacing.medium),
                TextFormField(
                  controller: _yearsController,
                  decoration: const InputDecoration(
                    labelText: 'سنوات الخبرة',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: _validateOptionalNumber,
                  onChanged: (_) => _markChanged(),
                ),
                const SizedBox(height: AppSpacing.medium),
                TextFormField(
                  controller: _nutritionPriceController,
                  decoration: const InputDecoration(
                    labelText: 'سعر خطة التغذية',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: _validateOptionalNumber,
                  onChanged: (_) => _markChanged(),
                ),
                const SizedBox(height: AppSpacing.medium),
                TextFormField(
                  controller: _workoutPriceController,
                  decoration: const InputDecoration(
                    labelText: 'سعر خطة التمرين',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: _validateOptionalNumber,
                  onChanged: (_) => _markChanged(),
                ),
                const SizedBox(height: AppSpacing.medium),
                TextFormField(
                  controller: _fullPackagePriceController,
                  decoration: const InputDecoration(
                    labelText: 'سعر الباقة الكاملة',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: _validateOptionalNumber,
                  onChanged: (_) => _markChanged(),
                ),
                const SizedBox(height: AppSpacing.large),
                ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveProfile,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: const Text('حفظ التعديلات'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.medium,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
