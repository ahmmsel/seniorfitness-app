import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/coach_detail.dart';
import 'package:app/data/services/discover_service.dart';
import 'package:app/data/services/purchase_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class CoachDetailScreen extends ConsumerStatefulWidget {
  const CoachDetailScreen({super.key, required this.coachId});

  final int coachId;

  @override
  ConsumerState<CoachDetailScreen> createState() => _CoachDetailScreenState();
}

class _CoachDetailScreenState extends ConsumerState<CoachDetailScreen> {
  final DiscoverService _service = DiscoverService();
  final PurchaseService _purchaseService = PurchaseService();
  late Future<CoachDetail> _detailFuture;
  final Map<String, bool> _purchasingPlanTypes = {};

  @override
  void initState() {
    super.initState();
    _detailFuture = _service.fetchCoachDetail(widget.coachId);
  }

  Future<void> _refresh() async {
    final future = _service.fetchCoachDetail(widget.coachId);
    setState(() {
      _detailFuture = future;
    });
    await future;
  }

  Future<void> _handlePurchase({
    required int coachProfileId,
    required String planType,
    required String packageTitle,
  }) async {
    setState(() => _purchasingPlanTypes[planType] = true);

    try {
      final response = await _purchaseService.purchasePackage(
        coachProfileId: coachProfileId,
        planType: planType,
      );

      if (!mounted) return;

      final url = Uri.parse(response.checkoutUrl);
      final launched = await launchUrl(
        url,
        mode: LaunchMode.externalApplication,
      );

      if (!mounted) return;

      if (!launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تعذر فتح صفحة الدفع'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } on DioException catch (e) {
      if (!mounted) return;

      String errorMessage = 'حدث خطأ أثناء معالجة الطلب';

      if (e.response?.statusCode == 422) {
        final data = e.response?.data;
        if (data is Map<String, dynamic>) {
          errorMessage = data['message'] ?? errorMessage;
          if (data['errors'] != null) {
            final errors = data['errors'] as Map<String, dynamic>;
            errorMessage = errors.values.first.toString();
          }
        }
      } else if (e.response?.statusCode == 403) {
        errorMessage = 'غير مصرح لك بإجراء هذه العملية';
      } else if (e.response?.statusCode == 500) {
        final data = e.response?.data;
        if (data is Map<String, dynamic>) {
          errorMessage = data['message'] ?? 'فشل إنشاء الدفع';
        } else {
          errorMessage = 'فشل إنشاء الدفع';
        }
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حاول مرة أخرى لاحقا'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _purchasingPlanTypes[planType] = false);
      }
    }
  }

  String _computeInitials(String name) {
    if (name.trim().isEmpty) return '?';
    final parts = name.trim().split(' ');
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('تفاصيل المدرب'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _refresh,
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث',
          ),
        ],
      ),
      body: FutureBuilder<CoachDetail>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.medium),
                children: [
                  Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.redAccent,
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        const Text('حاول مرة أخرى لاحقا'),
                        const SizedBox(height: AppSpacing.medium),
                        ElevatedButton.icon(
                          onPressed: _refresh,
                          icon: const Icon(Icons.refresh),
                          label: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }

          final coach = snapshot.data;
          if (coach == null) {
            return const Center(child: Text('لا توجد بيانات'));
          }

          return RefreshIndicator(
            onRefresh: _refresh,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CoachHeader(coach: coach, computeInitials: _computeInitials),
                  const SizedBox(height: AppSpacing.medium),
                  _CompactInfoRow(coach: coach),
                  const SizedBox(height: AppSpacing.large),
                  if (coach.transformations.isNotEmpty) ...[
                    _SectionTitle(
                      title: 'التحولات (${coach.transformations.length})',
                    ),
                    const SizedBox(height: AppSpacing.small),
                    _TransformationsGallery(
                      transformations: coach.transformations,
                    ),
                    const SizedBox(height: AppSpacing.large),
                  ],
                  if (coach.certificates.isNotEmpty) ...[
                    _SectionTitle(
                      title: 'الشهادات (${coach.certificates.length})',
                    ),
                    const SizedBox(height: AppSpacing.small),
                    _CertificatesGallery(certificates: coach.certificates),
                    const SizedBox(height: AppSpacing.large),
                  ],
                  if (coach.nutritionPrice != null ||
                      coach.workoutPrice != null ||
                      coach.fullPackagePrice != null) ...[
                    _SectionTitle(title: 'الباقات'),
                    const SizedBox(height: AppSpacing.small),
                    _PricingTable(
                      coach: coach,
                      onPurchase: _handlePurchase,
                      purchasingPlanTypes: _purchasingPlanTypes,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _CoachHeader extends StatelessWidget {
  const _CoachHeader({required this.coach, required this.computeInitials});

  final CoachDetail coach;
  final String Function(String) computeInitials;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = coach.profileImageUrl;
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;
    final initials = computeInitials(coach.name);

    return Column(
      children: [
        CircleAvatar(
          radius: 50,
          backgroundColor: theme.colorScheme.primary,
          foregroundImage: hasImage ? NetworkImage(imageUrl) : null,
          onForegroundImageError: hasImage ? (_, __) {} : null,
          child: Text(
            initials,
            style: TextStyle(
              color: theme.colorScheme.onPrimary,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Text(
          coach.name,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.tiny),
        Text(
          coach.email,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _CompactInfoRow extends StatelessWidget {
  const _CompactInfoRow({required this.coach});

  final CoachDetail coach;

  String _mapSpecialtyToArabic(String? specialty) {
    if (specialty == null || specialty.isEmpty) return 'غير محدد';
    final lower = specialty.toLowerCase();
    if (lower.contains('workout') || lower.contains('تمارين')) return 'تمارين';
    if (lower.contains('nutrition') || lower.contains('تغذية')) return 'تغذية';
    if (lower.contains('both') || lower.contains('كلاهما')) {
      return 'تمارين وتغذية';
    }
    return specialty;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Icon(Icons.category, size: 20),
                  const SizedBox(height: 4),
                  Text('التخصص', style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    _mapSpecialtyToArabic(coach.specialty),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            if (coach.yearsOfExperience != null) ...[
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(Icons.timeline, size: 20),
                    const SizedBox(height: 4),
                    Text('الخبرة', style: theme.textTheme.bodySmall),
                    const SizedBox(height: 4),
                    Text(
                      '${coach.yearsOfExperience!.toStringAsFixed(0)} سنة',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Theme.of(
        context,
      ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }
}

class _TransformationsGallery extends StatelessWidget {
  const _TransformationsGallery({required this.transformations});

  final List<CoachTransformationDetail> transformations;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: transformations.map((transformation) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.small),
          child: Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (transformation.imageUrl != null &&
                    transformation.imageUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        transformation.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          alignment: Alignment.center,
                          child: const Icon(Icons.broken_image),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.medium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transformation.title,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (transformation.description != null &&
                          transformation.description!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.tiny),
                          child: Text(
                            transformation.description!,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _CertificatesGallery extends StatelessWidget {
  const _CertificatesGallery({required this.certificates});

  final List<CoachCertificateDetail> certificates;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: certificates.map((certificate) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.small),
          child: Card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (certificate.imageUrl != null &&
                    certificate.imageUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    child: AspectRatio(
                      aspectRatio: 16 / 9,
                      child: Image.network(
                        certificate.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          color: Colors.grey.shade200,
                          alignment: Alignment.center,
                          child: const Icon(Icons.broken_image),
                        ),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.medium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        certificate.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      if (certificate.description != null &&
                          certificate.description!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: AppSpacing.tiny),
                          child: Text(
                            certificate.description!,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _PricingTable extends StatelessWidget {
  const _PricingTable({
    required this.coach,
    required this.onPurchase,
    required this.purchasingPlanTypes,
  });

  final CoachDetail coach;
  final Future<void> Function({
    required int coachProfileId,
    required String planType,
    required String packageTitle,
  })
  onPurchase;
  final Map<String, bool> purchasingPlanTypes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final packages = <_PackageItem>[
      if (coach.nutritionPrice != null)
        _PackageItem(
          title: 'خطة التغذية',
          price: coach.nutritionPrice!,
          icon: Icons.restaurant,
          description: 'خطة تغذية مخصصة',
          planType: 'nutrition',
        ),
      if (coach.workoutPrice != null)
        _PackageItem(
          title: 'خطة التمرين',
          price: coach.workoutPrice!,
          icon: Icons.fitness_center,
          description: 'خطة تمارين مخصصة',
          planType: 'workout',
        ),
      if (coach.fullPackagePrice != null)
        _PackageItem(
          title: 'الباقة الكاملة',
          price: coach.fullPackagePrice!,
          icon: Icons.workspace_premium,
          description: 'تغذية + تمارين',
          planType: 'full_package',
        ),
    ];

    return Column(
      children: packages.map((package) {
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.small),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.medium),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withAlpha(26),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(package.icon, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          package.title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          package.description,
                          style: theme.textTheme.bodySmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${package.price.toStringAsFixed(2)} د.إ',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.small),
                  ElevatedButton(
                    onPressed: purchasingPlanTypes[package.planType] == true
                        ? null
                        : () {
                            onPurchase(
                              coachProfileId: coach.id,
                              planType: package.planType,
                              packageTitle: package.title,
                            );
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.black,
                    ),
                    child: purchasingPlanTypes[package.planType] == true
                        ? const SizedBox(
                            height: 16,
                            width: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.black,
                              ),
                            ),
                          )
                        : const Text('شراء'),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _PackageItem {
  final String title;
  final double price;
  final IconData icon;
  final String description;
  final String planType;

  const _PackageItem({
    required this.title,
    required this.price,
    required this.icon,
    required this.description,
    required this.planType,
  });
}
