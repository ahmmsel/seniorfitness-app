import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/discover_coach.dart';
import 'package:app/data/services/chat_service.dart';
import 'package:app/data/services/discover_service.dart';
import 'package:app/data/services/pusher_service.dart';
import 'package:app/blocs/chat/chat_detail_bloc.dart';
import 'package:app/presentation/screens/chat/chat_detail_screen.dart';
import 'package:app/presentation/screens/trainee/discover/coach_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DiscoverCoachesScreen extends ConsumerStatefulWidget {
  const DiscoverCoachesScreen({super.key});

  @override
  ConsumerState<DiscoverCoachesScreen> createState() =>
      _DiscoverCoachesScreenState();
}

class _DiscoverCoachesScreenState extends ConsumerState<DiscoverCoachesScreen> {
  final DiscoverService _service = DiscoverService();

  DiscoverCoachesResponse? _response;
  bool _isLoading = false;
  String? _errorMessage;
  static const int _defaultPerPage = 10;

  final TextEditingController _specialtyController = TextEditingController();
  final TextEditingController _minExperienceController =
      TextEditingController();
  final TextEditingController _maxExperienceController =
      TextEditingController();
  final TextEditingController _minNutritionPriceController =
      TextEditingController();
  final TextEditingController _maxNutritionPriceController =
      TextEditingController();
  final TextEditingController _minWorkoutPriceController =
      TextEditingController();
  final TextEditingController _maxWorkoutPriceController =
      TextEditingController();
  final TextEditingController _minFullPackagePriceController =
      TextEditingController();
  final TextEditingController _maxFullPackagePriceController =
      TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCoaches();
  }

  @override
  void dispose() {
    _specialtyController.dispose();
    _minExperienceController.dispose();
    _maxExperienceController.dispose();
    _minNutritionPriceController.dispose();
    _maxNutritionPriceController.dispose();
    _minWorkoutPriceController.dispose();
    _maxWorkoutPriceController.dispose();
    _minFullPackagePriceController.dispose();
    _maxFullPackagePriceController.dispose();
    super.dispose();
  }

  int? _parseInt(String value) {
    if (value.trim().isEmpty) return null;
    return int.tryParse(value.trim());
  }

  double? _parseDouble(String value) {
    if (value.trim().isEmpty) return null;
    return double.tryParse(value.trim());
  }

  Future<void> _loadCoaches({int page = 1}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final response = await _service.discoverCoaches(
        page: page,
        perPage: _defaultPerPage,
        specialty: _specialtyController.text.trim().isEmpty
            ? null
            : _specialtyController.text.trim(),
        minExperience: _parseInt(_minExperienceController.text),
        maxExperience: _parseInt(_maxExperienceController.text),
        minNutritionPrice: _parseDouble(_minNutritionPriceController.text),
        maxNutritionPrice: _parseDouble(_maxNutritionPriceController.text),
        minWorkoutPrice: _parseDouble(_minWorkoutPriceController.text),
        maxWorkoutPrice: _parseDouble(_maxWorkoutPriceController.text),
        minFullPackagePrice: _parseDouble(_minFullPackagePriceController.text),
        maxFullPackagePrice: _parseDouble(_maxFullPackagePriceController.text),
      );

      setState(() {
        _response = response;
      });
    } catch (error) {
      setState(() {
        _errorMessage = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _clearFilters() {
    _specialtyController.clear();
    _minExperienceController.clear();
    _maxExperienceController.clear();
    _minNutritionPriceController.clear();
    _maxNutritionPriceController.clear();
    _minWorkoutPriceController.clear();
    _maxWorkoutPriceController.clear();
    _minFullPackagePriceController.clear();
    _maxFullPackagePriceController.clear();
    _loadCoaches(page: 1);
  }

  InputDecoration _inputDecoration(String label, {String? suffix}) {
    return InputDecoration(
      labelText: label,
      suffixText: suffix,
      border: const OutlineInputBorder(),
      isDense: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final response = _response;
    final total = response?.total ?? 0;
    final perPage = response?.perPage ?? _defaultPerPage;
    final totalPages = perPage == 0
        ? 1
        : (total == 0 ? 1 : (total / perPage).ceil());
    final currentPage = response?.currentPage ?? 1;

    // Responsive padding
    final screenWidth = MediaQuery.of(context).size.width;
    final horizontalPadding = screenWidth < 360 ? 12.0 : AppSpacing.medium;

    final List<Widget> children = [
      _FilterPanel(
        specialtyController: _specialtyController,
        minExperienceController: _minExperienceController,
        maxExperienceController: _maxExperienceController,
        minNutritionPriceController: _minNutritionPriceController,
        maxNutritionPriceController: _maxNutritionPriceController,
        minWorkoutPriceController: _minWorkoutPriceController,
        maxWorkoutPriceController: _maxWorkoutPriceController,
        minFullPackagePriceController: _minFullPackagePriceController,
        maxFullPackagePriceController: _maxFullPackagePriceController,
        onApply: () => _loadCoaches(page: 1),
        onClear: _clearFilters,
        inputDecorationBuilder: _inputDecoration,
      ),
      const SizedBox(height: AppSpacing.medium),
    ];

    if (_isLoading && response == null) {
      children.add(const _LoadingSection());
    } else if (_errorMessage != null) {
      children.add(
        _ErrorView(
          message: _errorMessage!,
          onRetry: () => _loadCoaches(page: currentPage),
        ),
      );
    } else if (response == null || response.coaches.isEmpty) {
      children.add(const _EmptyView());
    } else {
      for (int i = 0; i < response.coaches.length; i++) {
        children.add(_CoachCard(coach: response.coaches[i], ref: ref));
        if (i != response.coaches.length - 1) {
          children.add(const SizedBox(height: AppSpacing.medium));
        }
      }
      children
        ..add(const SizedBox(height: AppSpacing.large))
        ..add(
          _PaginationControls(
            currentPage: currentPage,
            totalPages: totalPages,
            hasNext: response.hasNextPage,
            hasPrev: response.hasPreviousPage,
            onNext: response.hasNextPage
                ? () => _loadCoaches(page: currentPage + 1)
                : null,
            onPrev: response.hasPreviousPage
                ? () => _loadCoaches(page: currentPage - 1)
                : null,
          ),
        );
    }

    children.add(const SizedBox(height: AppSpacing.large));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'اكتشف المدربين',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _loadCoaches(page: 1),
          child: LayoutBuilder(
            builder: (context, constraints) {
              // Use LayoutBuilder for better responsiveness
              return ListView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  AppSpacing.small,
                  horizontalPadding,
                  AppSpacing.large,
                ),
                physics: const AlwaysScrollableScrollPhysics(),
                children: children,
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FilterPanel extends StatelessWidget {
  const _FilterPanel({
    required this.specialtyController,
    required this.minExperienceController,
    required this.maxExperienceController,
    required this.minNutritionPriceController,
    required this.maxNutritionPriceController,
    required this.minWorkoutPriceController,
    required this.maxWorkoutPriceController,
    required this.minFullPackagePriceController,
    required this.maxFullPackagePriceController,
    required this.onApply,
    required this.onClear,
    required this.inputDecorationBuilder,
  });

  final TextEditingController specialtyController;
  final TextEditingController minExperienceController;
  final TextEditingController maxExperienceController;
  final TextEditingController minNutritionPriceController;
  final TextEditingController maxNutritionPriceController;
  final TextEditingController minWorkoutPriceController;
  final TextEditingController maxWorkoutPriceController;
  final TextEditingController minFullPackagePriceController;
  final TextEditingController maxFullPackagePriceController;
  final VoidCallback onApply;
  final VoidCallback onClear;
  final InputDecoration Function(String label, {String? suffix})
  inputDecorationBuilder;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        title: const Text('تصفية المدربين'),
        childrenPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
        children: [
          TextField(
            controller: specialtyController,
            decoration: inputDecorationBuilder('التخصص (مثال: تغذية)'),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: minExperienceController,
                  keyboardType: TextInputType.number,
                  decoration: inputDecorationBuilder(
                    'الخبرة الأدنى',
                    suffix: 'سنة',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: maxExperienceController,
                  keyboardType: TextInputType.number,
                  decoration: inputDecorationBuilder(
                    'الخبرة الأعلى',
                    suffix: 'سنة',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _PriceRow(
            label: 'خطة التغذية',
            minController: minNutritionPriceController,
            maxController: maxNutritionPriceController,
            decorationBuilder: (label) =>
                inputDecorationBuilder(label, suffix: 'د.إ'),
          ),
          const SizedBox(height: 8),
          _PriceRow(
            label: 'خطة التمارين',
            minController: minWorkoutPriceController,
            maxController: maxWorkoutPriceController,
            decorationBuilder: (label) =>
                inputDecorationBuilder(label, suffix: 'د.إ'),
          ),
          const SizedBox(height: 8),
          _PriceRow(
            label: 'الباقة الكاملة',
            minController: minFullPackagePriceController,
            maxController: maxFullPackagePriceController,
            decorationBuilder: (label) =>
                inputDecorationBuilder(label, suffix: 'د.إ'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onApply,
                  icon: const Icon(Icons.search),
                  label: const Text('تطبيق'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: onClear,
                  child: const Text('إعادة تعيين'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.minController,
    required this.maxController,
    required this.decorationBuilder,
  });

  final String label;
  final TextEditingController minController;
  final TextEditingController maxController;
  final InputDecoration Function(String label) decorationBuilder;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: minController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: decorationBuilder('السعر الأدنى'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: maxController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: decorationBuilder('السعر الأعلى'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CoachCard extends StatefulWidget {
  const _CoachCard({required this.coach, required this.ref});

  final DiscoverCoach coach;
  final WidgetRef ref;

  @override
  State<_CoachCard> createState() => _CoachCardState();
}

class _CoachCardState extends State<_CoachCard> {
  final ChatService _chatService = ChatService();
  bool _isStartingChat = false;

  String _initial(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed[0].toUpperCase();
  }

  Future<void> _handleMessageCoach() async {
    setState(() => _isStartingChat = true);

    try {
      final response = await _chatService.startChat(
        participantId: widget.coach.userId,
        participantType: 'coach',
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BlocProvider(
            create: (context) => ChatDetailBloc(
              chatService: ChatService(),
              pusherService: PusherService(),
            )..add(LoadChatMessages(response.chat.id)),
            child: ChatDetailScreen(chat: response.chat),
          ),
        ),
      );
    } on ChatServiceException catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: ${e.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isStartingChat = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenWidth = MediaQuery.of(context).size.width;
    final isSmallScreen = screenWidth < 360;

    // Responsive sizing
    final avatarRadius = isSmallScreen ? 24.0 : 30.0;
    final cardPadding = isSmallScreen ? 12.0 : AppSpacing.medium;
    final horizontalSpacing = isSmallScreen
        ? AppSpacing.small
        : AppSpacing.medium;

    return Card(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.1),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => CoachDetailScreen(coachId: widget.coach.id),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: EdgeInsets.all(cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Avatar with better styling
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        width: 2,
                      ),
                    ),
                    child: CircleAvatar(
                      radius: avatarRadius,
                      backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                      backgroundImage:
                          widget.coach.profileImageUrl != null &&
                              widget.coach.profileImageUrl!.isNotEmpty
                          ? NetworkImage(widget.coach.profileImageUrl!)
                          : null,
                      child:
                          (widget.coach.profileImageUrl == null ||
                              widget.coach.profileImageUrl!.isEmpty)
                          ? Text(
                              _initial(widget.coach.name),
                              style: TextStyle(
                                fontSize: isSmallScreen ? 16 : 20,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            )
                          : null,
                    ),
                  ),
                  SizedBox(width: horizontalSpacing),
                  // Coach info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.coach.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontSize: isSmallScreen
                                ? AppText.body
                                : AppText.medium,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (widget.coach.yearsOfExperience != null) ...[
                          const SizedBox(height: AppSpacing.tiny),
                          Row(
                            children: [
                              Icon(
                                Icons.workspace_premium,
                                size: isSmallScreen ? 12 : 14,
                                color: Colors.amber.shade700,
                              ),
                              const SizedBox(width: AppSpacing.tiny),
                              Text(
                                '${widget.coach.yearsOfExperience} سنوات خبرة',
                                style: TextStyle(
                                  fontSize: isSmallScreen
                                      ? AppText.caption
                                      : AppText.small,
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  // Message button for purchased coaches
                  if (widget.coach.hasPurchasedPlan) ...[
                    SizedBox(width: horizontalSpacing),
                    IconButton(
                      onPressed: _isStartingChat ? null : _handleMessageCoach,
                      icon: _isStartingChat
                          ? SizedBox(
                              width: isSmallScreen ? 16 : 20,
                              height: isSmallScreen ? 16 : 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: theme.colorScheme.primary,
                              ),
                            )
                          : Icon(
                              Icons.message_rounded,
                              size: isSmallScreen ? 18 : 20,
                            ),
                      tooltip: 'مراسلة المدرب',
                      style: IconButton.styleFrom(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        foregroundColor: theme.colorScheme.primary,
                        padding: EdgeInsets.all(isSmallScreen ? 8 : 10),
                      ),
                    ),
                  ],
                ],
              ),
              // View details button
              const SizedBox(height: AppSpacing.medium),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            CoachDetailScreen(coachId: widget.coach.id),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.black,
                    padding: EdgeInsets.symmetric(
                      vertical: isSmallScreen ? 10 : 12,
                      horizontal: AppSpacing.medium,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.visibility_rounded),
                  label: Text(
                    'عرض التفاصيل',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: isSmallScreen ? AppText.small : AppText.body,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaginationControls extends StatelessWidget {
  const _PaginationControls({
    required this.currentPage,
    required this.totalPages,
    required this.hasNext,
    required this.hasPrev,
    this.onNext,
    this.onPrev,
  });

  final int currentPage;
  final int totalPages;
  final bool hasNext;
  final bool hasPrev;
  final VoidCallback? onNext;
  final VoidCallback? onPrev;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          OutlinedButton.icon(
            onPressed: hasPrev ? onPrev : null,
            icon: const Icon(Icons.chevron_left),
            label: const Text('السابق'),
          ),
          const SizedBox(width: 16),
          Text('صفحة $currentPage من $totalPages'),
          const SizedBox(width: 16),
          OutlinedButton.icon(
            onPressed: hasNext ? onNext : null,
            icon: const Icon(Icons.chevron_right),
            label: const Text('التالي'),
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48.0),
      child: Column(
        children: const [
          Icon(Icons.search_off, size: 80, color: Colors.grey),
          SizedBox(height: 16),
          Text('لا توجد نتائج لعرضها حاليًا. جرّب تعديل معايير التصفية.'),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48.0, horizontal: 8.0),
      child: Column(
        children: [
          const Icon(Icons.error_outline, size: 80, color: Colors.redAccent),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Text(message, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: const Text('إعادة المحاولة'),
          ),
        ],
      ),
    );
  }
}

class _LoadingSection extends StatelessWidget {
  const _LoadingSection();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 48.0),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}
