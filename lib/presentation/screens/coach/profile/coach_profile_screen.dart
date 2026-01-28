import 'package:app/core/constants/app_spacing.dart';
import 'package:app/data/models/coach_profile_summary.dart';
import 'package:app/data/services/coach_service.dart';
import 'package:app/presentation/screens/auth/welcome_screen.dart';
import 'package:app/presentation/screens/coach/profile/coach_portfolio_screen.dart';
import 'package:app/presentation/screens/coach/profile/coach_profile_edit_screen.dart';
import 'package:app/blocs/auth/auth_bloc.dart';
import 'package:app/blocs/auth/auth_event.dart';
import 'package:app/blocs/auth/auth_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CoachProfileScreen extends StatefulWidget {
  const CoachProfileScreen({super.key});

  @override
  State<CoachProfileScreen> createState() => _CoachProfileScreenState();
}

class _CoachProfileScreenState extends State<CoachProfileScreen> {
  final CoachService _coachService = CoachService();
  late Future<CoachProfileSummary> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _coachService.fetchCoachProfileSummary();
  }

  Future<void> _refreshProfile() async {
    final future = _coachService.fetchCoachProfileSummary();
    setState(() {
      _profileFuture = future;
    });
    await future;
  }

  Future<void> _openEditScreen() async {
    try {
      final summary = await _coachService.fetchCoachProfileSummary();
      if (!mounted) return;

      final updated = await Navigator.of(context).push<bool>(
        MaterialPageRoute(
          builder: (_) => CoachProfileEditScreen(summary: summary),
        ),
      );

      if (updated == true) {
        await _refreshProfile();
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تم تحديث الملف الشخصي')));
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('حاول مرة أخرى لاحقا')));
    }
  }

  Future<void> _logout(BuildContext context) async {
    final navigator = Navigator.of(context);
    final authBloc = context.read<AuthBloc>();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تسجيل الخروج'),
        content: const Text('هل تريد تسجيل الخروج من حساب المدرب؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('الغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('نعم'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      authBloc.add(const AuthLogoutRequested());
      if (!mounted) return;

      // Hard reset: clear navigation stack completely
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const WelcomeScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ملف المدرب'),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: _openEditScreen,
            icon: const Icon(Icons.edit),
            tooltip: 'تعديل الملف',
          ),
          IconButton(
            onPressed: () => _refreshProfile(),
            icon: const Icon(Icons.refresh),
            tooltip: 'تحديث البيانات',
          ),
        ],
      ),
      body: FutureBuilder<CoachProfileSummary>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return RefreshIndicator(
              onRefresh: _refreshProfile,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(AppSpacing.medium),
                children: const [Text('حاول مرة أخرى لاحقا')],
              ),
            );
          }

          final summary = snapshot.data ?? CoachProfileSummary.empty();

          return RefreshIndicator(
            onRefresh: _refreshProfile,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _CoachHeader(summary: summary),
                  const SizedBox(height: AppSpacing.large),
                  _CoachInfoGrid(summary: summary),
                  const SizedBox(height: AppSpacing.large),
                  if ((summary.nutritionPrice ??
                          summary.workoutPrice ??
                          summary.fullPackagePrice) !=
                      null)
                    _CoachPricingSection(summary: summary),
                  if ((summary.nutritionPrice ??
                          summary.workoutPrice ??
                          summary.fullPackagePrice) !=
                      null)
                    const SizedBox(height: AppSpacing.large),
                  if (summary.description != null &&
                      summary.description!.trim().isNotEmpty)
                    _CoachDescriptionCard(description: summary.description!),
                  if (summary.description != null &&
                      summary.description!.trim().isNotEmpty)
                    const SizedBox(height: AppSpacing.large),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CoachPortfolioScreen(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.workspace_premium_outlined),
                    label: const Text('إدارة التحولات والشهادات'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.small,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  BlocBuilder<AuthBloc, AuthState>(
                    builder: (context, state) {
                      return ElevatedButton.icon(
                        onPressed: state.isLoading
                            ? null
                            : () => _logout(context),
                        icon: state.isLoading
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.2,
                                ),
                              )
                            : const Icon(Icons.logout),
                        label: const Text(
                          '\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c',
                        ),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppSpacing.small,
                          ),
                        ),
                      );
                    },
                  ),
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
  final CoachProfileSummary summary;

  const _CoachHeader({required this.summary});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = summary.profileImage;
    final hasImage = imageUrl != null && imageUrl.isNotEmpty;
    final initials = _computeInitials(summary.displayName);

    return Column(
      children: [
        CircleAvatar(
          radius: 42,
          backgroundColor: theme.colorScheme.primary,
          foregroundImage: hasImage ? NetworkImage(imageUrl) : null,
          onForegroundImageError: hasImage ? (_, __) {} : null,
          child: Text(
            initials,
            style: TextStyle(
              color: theme.colorScheme.onPrimary,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.small),
        Text(
          summary.displayName,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.tiny),
        Text(
          summary.email ?? '-',
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _CoachInfoGrid extends StatelessWidget {
  final CoachProfileSummary summary;

  const _CoachInfoGrid({required this.summary});

  @override
  Widget build(BuildContext context) {
    final items = <_InfoItem>[
      _InfoItem(
        title: 'التخصص',
        value: summary.translatedSpecialty,
        icon: Icons.category_outlined,
      ),
      _InfoItem(
        title: 'سنوات الخبرة',
        value: summary.yearsOfExperience != null
            ? summary.yearsOfExperience!.toStringAsFixed(0)
            : 'غير متاح',
        icon: Icons.timeline,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final twoColumns = maxWidth >= 520;
        final cardWidth = twoColumns
            ? (maxWidth - AppSpacing.medium) / 2
            : maxWidth;

        return Wrap(
          spacing: AppSpacing.medium,
          runSpacing: AppSpacing.medium,
          children: items
              .map(
                (item) => SizedBox(
                  width: cardWidth,
                  child: _InfoCard(item: item),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _CoachPricingSection extends StatelessWidget {
  final CoachProfileSummary summary;

  const _CoachPricingSection({required this.summary});

  @override
  Widget build(BuildContext context) {
    final items = [
      if (summary.nutritionPrice != null)
        _InfoItem(
          title: 'خطة التغذية',
          value: _formatPrice(summary.nutritionPrice!),
          icon: Icons.restaurant,
        ),
      if (summary.workoutPrice != null)
        _InfoItem(
          title: 'خطة التمرين',
          value: _formatPrice(summary.workoutPrice!),
          icon: Icons.fitness_center,
        ),
      if (summary.fullPackagePrice != null)
        _InfoItem(
          title: 'الباقة الكاملة',
          value: _formatPrice(summary.fullPackagePrice!),
          icon: Icons.workspace_premium,
        ),
    ];

    if (items.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'التسعير',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: AppSpacing.small),
        LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth;
            final twoColumns = maxWidth >= 520;
            final cardWidth = twoColumns
                ? (maxWidth - AppSpacing.medium) / 2
                : maxWidth;

            return Wrap(
              spacing: AppSpacing.medium,
              runSpacing: AppSpacing.medium,
              children: items
                  .map(
                    (item) => SizedBox(
                      width: cardWidth,
                      child: _InfoCard(item: item),
                    ),
                  )
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  String _formatPrice(double price) {
    return '${price.toStringAsFixed(2)} د.إ (مرة واحدة)';
  }
}

class _CoachDescriptionCard extends StatelessWidget {
  final String description;

  const _CoachDescriptionCard({required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'نبذة عني',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.start,
          ),
        ],
      ),
    );
  }
}

class _InfoItem {
  final String title;
  final String value;
  final IconData icon;

  const _InfoItem({
    required this.title,
    required this.value,
    required this.icon,
  });
}

class _InfoCard extends StatelessWidget {
  final _InfoItem item;

  const _InfoCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.medium),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(10),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.small),
            decoration: BoxDecoration(
              color: colorScheme.primary.withAlpha(26),
              shape: BoxShape.circle,
            ),
            child: Icon(item.icon, color: colorScheme.primary),
          ),
          const SizedBox(width: AppSpacing.small),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withAlpha(160),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.value,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _computeInitials(String name) {
  if (name.trim().isEmpty) return '?';
  final parts = name.trim().split(' ');
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}
