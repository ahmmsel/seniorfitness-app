import 'package:app/data/models/coach_analytics.dart';
import 'package:app/data/services/coach_service.dart';
import 'package:app/presentation/screens/coach/profile/coach_portfolio_screen.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final CoachService _coachService = CoachService();
  CoachAnalytics? _analytics;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final analytics = await _coachService.fetchCoachAnalytics();
      if (!mounted) return;
      setState(() {
        _analytics = analytics;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'تعذر تحميل بيانات التحليلات، حاول مجددًا.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadAnalytics,
        child: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (_isLoading) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(
            height: 320,
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    if (_errorMessage != null) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          _ErrorCard(message: _errorMessage!, onRetry: _loadAnalytics),
        ],
      );
    }

    final analytics = _analytics ?? CoachAnalytics.empty();
    final theme = Theme.of(context);

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'لوحة التحكم',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _StatGrid(analytics: analytics),
          const SizedBox(height: 24),
          Text(
            'آخر المشتريات',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _RecentPurchasesSection(purchases: analytics.recentPurchases),
          const SizedBox(height: 24),
          Text(
            'المحفظة',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _PortfolioCard(theme: theme),
        ],
      ),
    );
  }
}

class _PortfolioCard extends StatelessWidget {
  final ThemeData theme;

  const _PortfolioCard({required this.theme});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CoachPortfolioScreen()),
      ),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(12),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withAlpha(26),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.workspace_premium,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'التحولات والشهادات',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'إدارة صور التحول وشهاداتك في ملفك',
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}

class _StatGrid extends StatelessWidget {
  final CoachAnalytics analytics;

  const _StatGrid({required this.analytics});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final stats = [
      _StatItem(
        title: 'إجمالي الخطط',
        value: analytics.totalPlans.toString(),
        subtitle: 'جميع الخطط النشطة والمفعلة',
        icon: Icons.assignment,
      ),
      _StatItem(
        title: 'المتدربون المميزون',
        value: analytics.uniqueTrainees.toString(),
        subtitle: 'عدد المتدربين المختلفين',
        icon: Icons.group,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 500;
        final columns = isNarrow ? 1 : 2;
        final cardWidth = isNarrow
            ? constraints.maxWidth
            : (constraints.maxWidth - 12) / columns;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: stats
              .map(
                (item) => SizedBox(
                  width: cardWidth,
                  child: _StatCard(item: item, theme: theme),
                ),
              )
              .toList(),
        );
      },
    );
  }
}

class _StatItem {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;

  const _StatItem({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
  });
}

class _StatCard extends StatelessWidget {
  final _StatItem item;
  final ThemeData theme;

  const _StatCard({required this.item, required this.theme});

  @override
  Widget build(BuildContext context) {
    final colorScheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: colorScheme.primary.withAlpha(26),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(item.icon, color: colorScheme.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withAlpha(180),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.value,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(item.subtitle, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RecentPurchasesSection extends StatelessWidget {
  final List<RecentPurchase> purchases;

  const _RecentPurchasesSection({required this.purchases});

  @override
  Widget build(BuildContext context) {
    if (purchases.isEmpty) {
      final colorScheme = Theme.of(context).colorScheme;
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colorScheme.outline.withAlpha(60)),
        ),
        child: Text(
          'لا توجد مشتريات حديثة',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      );
    }

    return Column(
      children: purchases
          .map((purchase) => _RecentPurchaseTile(purchase: purchase))
          .toList(),
    );
  }
}

class _RecentPurchaseTile extends StatelessWidget {
  final RecentPurchase purchase;
  static final DateFormat _purchaseFormat = DateFormat('yyyy/MM/dd – HH:mm');

  const _RecentPurchaseTile({required this.purchase});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String name = purchase.traineeName?.isNotEmpty == true
        ? purchase.traineeName!
        : 'متدرب رقم ${purchase.traineeId}';
    final subtitleParts = <String>[];
    if (purchase.planType != null && purchase.planType!.isNotEmpty) {
      subtitleParts.add('خطة: ${_planTypeLabel(purchase.planType)}');
    }
    if (purchase.purchasedAt != null) {
      subtitleParts.add(
        _purchaseFormat.format(purchase.purchasedAt!.toLocal()),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primary.withAlpha(26),
          child: Icon(Icons.shopping_bag, color: theme.colorScheme.primary),
        ),
        title: Text(name),
        subtitle: subtitleParts.isNotEmpty
            ? Text(subtitleParts.join(' • '))
            : null,
        trailing: Text('#${purchase.id}'),
      ),
    );
  }

  String _planTypeLabel(String? type) {
    if (type == null) return 'غير محددة';
    switch (type) {
      case 'full_package':
        return 'باقة كاملة';
      case 'workout':
        return 'تمارين/برنامج تدريب';
      case 'nutration':
        // spelled "nutration" in API; map to Arabic for nutrition
        return 'تغذية/نظام غذائي';
      default:
        // Fallback: use the raw value but nicer
        return type.replaceAll('_', ' ');
    }
  }
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final Future<void> Function() onRetry;

  const _ErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'حدث خطأ',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onErrorContainer,
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => onRetry(),
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}
