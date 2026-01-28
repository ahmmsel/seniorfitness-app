import 'dart:io';

import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/coach_portfolio.dart';
import 'package:app/blocs/coach_portfolio/coach_portfolio_cubit.dart';
import 'package:app/blocs/coach_portfolio/coach_portfolio_state.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CoachPortfolioScreen extends StatelessWidget {
  const CoachPortfolioScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CoachPortfolioCubit()..loadPortfolio(),
      child: const DefaultTabController(
        length: 2,
        child: _CoachPortfolioView(),
      ),
    );
  }
}

class _CoachPortfolioView extends StatefulWidget {
  const _CoachPortfolioView();

  @override
  State<_CoachPortfolioView> createState() => _CoachPortfolioViewState();
}

class _CoachPortfolioViewState extends State<_CoachPortfolioView> {
  Future<void> _openTransformationForm(BuildContext context) async {
    final cubit = context.read<CoachPortfolioCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final result = await showModalBottomSheet<_PortfolioFormResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _TransformationFormSheet(),
    );

    if (!mounted || result == null) return;

    final success = await cubit.addTransformation(
      title: result.title,
      description: result.description,
      imagePath: result.image?.path,
      imageName: result.image?.name,
    );

    if (!mounted) return;
    if (success) {
      messenger.showSnackBar(
        const SnackBar(content: Text('تمت إضافة التحول بنجاح')),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(cubit.state.error ?? 'تعذر حفظ التحول')),
      );
    }
  }

  Future<void> _openCertificateForm(BuildContext context) async {
    final cubit = context.read<CoachPortfolioCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final result = await showModalBottomSheet<_PortfolioFormResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _CertificateFormSheet(),
    );

    if (!mounted || result == null) return;

    final success = await cubit.addCertificate(
      name: result.title,
      description: result.description,
      imagePath: result.image?.path,
      imageName: result.image?.name,
    );

    if (!mounted) return;
    if (success) {
      messenger.showSnackBar(
        const SnackBar(content: Text('تمت إضافة الشهادة بنجاح')),
      );
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(cubit.state.error ?? 'تعذر حفظ الشهادة')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tabController = DefaultTabController.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('إنجازات المدرب'),
        centerTitle: true,
        bottom: const TabBar(
          tabs: [
            Tab(text: 'التحولات'),
            Tab(text: 'الشهادات'),
          ],
        ),
      ),
      body: BlocBuilder<CoachPortfolioCubit, CoachPortfolioState>(
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.error != null &&
              state.transformations.isEmpty &&
              state.certificates.isEmpty) {
            return _ErrorState(
              message: state.error!,
              onRetry: () =>
                  context.read<CoachPortfolioCubit>().loadPortfolio(),
            );
          }

          return TabBarView(
            children: [
              _PortfolioList<CoachTransformation>(
                items: state.transformations,
                emptyLabel: 'لا توجد تحولات حتى الآن',
                onRefresh: () =>
                    context.read<CoachPortfolioCubit>().loadPortfolio(),
                onDelete: (item) async {
                  final messenger = ScaffoldMessenger.of(context);
                  try {
                    await context
                        .read<CoachPortfolioCubit>()
                        .deleteTransformation(item.id);
                    if (!mounted) return;
                    messenger.showSnackBar(
                      const SnackBar(content: Text('تم حذف التحول')),
                    );
                  } catch (error) {
                    if (!mounted) return;
                    messenger.showSnackBar(
                      const SnackBar(content: Text('حاول مرة أخرى لاحقا')),
                    );
                  }
                },
                isDeleting: (item) => state.isDeletingTransformation(item.id),
              ),
              _PortfolioList<CoachCertificate>(
                items: state.certificates,
                emptyLabel: 'لا توجد شهادات حتى الآن',
                onRefresh: () =>
                    context.read<CoachPortfolioCubit>().loadPortfolio(),
                onDelete: (item) async {
                  final messenger = ScaffoldMessenger.of(context);
                  try {
                    await context.read<CoachPortfolioCubit>().deleteCertificate(
                      item.id,
                    );
                    if (!mounted) return;
                    messenger.showSnackBar(
                      const SnackBar(content: Text('تم حذف الشهادة')),
                    );
                  } catch (error) {
                    if (!mounted) return;
                    messenger.showSnackBar(
                      const SnackBar(content: Text('حاول مرة أخرى لاحقا')),
                    );
                  }
                },
                isDeleting: (item) => state.isDeletingCertificate(item.id),
              ),
            ],
          );
        },
      ),
      floatingActionButton:
          BlocBuilder<CoachPortfolioCubit, CoachPortfolioState>(
            builder: (context, state) {
              final isSubmitting = state.isSubmitting;
              return FloatingActionButton.extended(
                onPressed: isSubmitting
                    ? null
                    : () {
                        final index = tabController.index;
                        if (index == 0) {
                          _openTransformationForm(context);
                        } else {
                          _openCertificateForm(context);
                        }
                      },
                label: Text(isSubmitting ? 'جارٍ الحفظ...' : 'إضافة جديدة'),
                icon: isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : const Icon(Icons.add),
              );
            },
          ),
    );
  }
}

class _PortfolioList<T> extends StatelessWidget {
  const _PortfolioList({
    required this.items,
    required this.emptyLabel,
    required this.onRefresh,
    required this.onDelete,
    required this.isDeleting,
  });

  final List<T> items;
  final String emptyLabel;
  final Future<void> Function() onRefresh;
  final Future<void> Function(T item) onDelete;
  final bool Function(T item) isDeleting;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: onRefresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(AppSpacing.large),
          children: [
            Center(
              child: Text(
                emptyLabel,
                style: Theme.of(context).textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSpacing.medium),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.small),
        itemBuilder: (context, index) {
          final item = items[index];
          final deleting = isDeleting(item);

          if (item is CoachTransformation) {
            return _TransformationCard(
              transformation: item,
              isDeleting: deleting,
              onDelete: () => onDelete(item),
            );
          }

          if (item is CoachCertificate) {
            return _CertificateCard(
              certificate: item,
              isDeleting: deleting,
              onDelete: () => onDelete(item),
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}

class _TransformationCard extends StatelessWidget {
  const _TransformationCard({
    required this.transformation,
    required this.isDeleting,
    required this.onDelete,
  });

  final CoachTransformation transformation;
  final bool isDeleting;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final imageUrl = transformation.imageUrl;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    transformation.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: isDeleting ? null : onDelete,
                  icon: isDeleting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_outline),
                  tooltip: 'حذف التحول',
                ),
              ],
            ),
            if (transformation.description != null &&
                transformation.description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.small),
                child: Text(transformation.description!),
              ),
            if (imageUrl != null && imageUrl.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.medium),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey.shade200,
                        alignment: Alignment.center,
                        child: const Icon(Icons.broken_image),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CertificateCard extends StatelessWidget {
  const _CertificateCard({
    required this.certificate,
    required this.isDeleting,
    required this.onDelete,
  });

  final CoachCertificate certificate;
  final bool isDeleting;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final imageUrl = certificate.imageUrl;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    certificate.name,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: isDeleting ? null : onDelete,
                  icon: isDeleting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_outline),
                  tooltip: 'حذف الشهادة',
                ),
              ],
            ),
            if (certificate.description != null &&
                certificate.description!.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.small),
                child: Text(certificate.description!),
              ),
            if (imageUrl != null && imageUrl.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.medium),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: Colors.grey.shade200,
                        alignment: Alignment.center,
                        child: const Icon(Icons.broken_image),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _TransformationFormSheet extends StatefulWidget {
  const _TransformationFormSheet();

  @override
  State<_TransformationFormSheet> createState() =>
      _TransformationFormSheetState();
}

class _TransformationFormSheetState extends State<_TransformationFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedImage;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      imageQuality: 85,
    );
    if (image != null) {
      setState(() => _pickedImage = image);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'إضافة تحول جديد',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.medium),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: 'عنوان التحول'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'يرجى إدخال العنوان'
                    : null,
              ),
              const SizedBox(height: AppSpacing.medium),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'الوصف (اختياري)'),
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.medium),
              _ImagePickerPreview(
                pickedImage: _pickedImage,
                onPickImage: _pickImage,
              ),
              const SizedBox(height: AppSpacing.large),
              ElevatedButton(
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  Navigator.of(context).pop(
                    _PortfolioFormResult(
                      title: _titleController.text.trim(),
                      description: _descriptionController.text.trim().isEmpty
                          ? null
                          : _descriptionController.text.trim(),
                      image: _pickedImage,
                    ),
                  );
                },
                child: const Text('حفظ التحول'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CertificateFormSheet extends StatefulWidget {
  const _CertificateFormSheet();

  @override
  State<_CertificateFormSheet> createState() => _CertificateFormSheetState();
}

class _CertificateFormSheetState extends State<_CertificateFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  XFile? _pickedImage;

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      imageQuality: 85,
    );
    if (image != null) {
      setState(() => _pickedImage = image);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'إضافة شهادة جديدة',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: AppSpacing.medium),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'اسم الشهادة'),
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'يرجى إدخال الاسم'
                    : null,
              ),
              const SizedBox(height: AppSpacing.medium),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'الوصف (اختياري)'),
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.medium),
              _ImagePickerPreview(
                pickedImage: _pickedImage,
                onPickImage: _pickImage,
              ),
              const SizedBox(height: AppSpacing.large),
              ElevatedButton(
                onPressed: () {
                  if (!_formKey.currentState!.validate()) return;
                  Navigator.of(context).pop(
                    _PortfolioFormResult(
                      title: _nameController.text.trim(),
                      description: _descriptionController.text.trim().isEmpty
                          ? null
                          : _descriptionController.text.trim(),
                      image: _pickedImage,
                    ),
                  );
                },
                child: const Text('حفظ الشهادة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImagePickerPreview extends StatelessWidget {
  const _ImagePickerPreview({
    required this.pickedImage,
    required this.onPickImage,
  });

  final XFile? pickedImage;
  final VoidCallback onPickImage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    Widget preview;

    if (pickedImage != null) {
      preview = Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              File(pickedImage!.path),
              height: 200,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            right: 8,
            top: 8,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: theme.colorScheme.surface.withAlpha(
                  (0.85 * 255).round(),
                ),
              ),
              onPressed: onPickImage,
              icon: const Icon(Icons.upload, size: 16),
              label: const Text('تغيير'),
            ),
          ),
        ],
      );
    } else {
      preview = InkWell(
        onTap: onPickImage,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          height: 160,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.dividerColor),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha((0.04 * 255).round()),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: theme.colorScheme.primary.withAlpha(
                    (0.08 * 255).round(),
                  ),
                ),
                child: Icon(
                  Icons.image_outlined,
                  size: 44,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'تحميل صورة (اختياري)',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'يفضل نسبة 16:9 · JPG/PNG · أقل من 5MB',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: onPickImage,
                icon: const Icon(Icons.upload),
                label: const Text('اختيار'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        preview,
        const SizedBox(height: AppSpacing.small),
        // keep the separate control for accessibility / keyboard users
        SizedBox(
          height: 40,
          child: OutlinedButton.icon(
            onPressed: onPickImage,
            icon: const Icon(Icons.upload),
            label: Text(pickedImage == null ? 'اختيار صورة' : 'تغيير الصورة'),
          ),
        ),
      ],
    );
  }
}

class _PortfolioFormResult {
  const _PortfolioFormResult({
    required this.title,
    this.description,
    this.image,
  });

  final String title;
  final String? description;
  final XFile? image;
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.medium),
            ElevatedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}
