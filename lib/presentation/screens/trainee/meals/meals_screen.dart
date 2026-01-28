import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/meal.dart';
import 'package:app/data/services/meal_service.dart';
import 'package:app/presentation/screens/trainee/meals/widgets/meal_row_widget.dart';
import 'package:flutter/material.dart';

class MealsScreen extends StatefulWidget {
  const MealsScreen({super.key});

  @override
  State<MealsScreen> createState() => _MealsScreenState();
}

class _MealsScreenState extends State<MealsScreen> {
  final MealService _mealService = MealService();
  final ScrollController _scrollController = ScrollController();

  List<Meal> _meals = [];
  int _currentPage = 1;
  bool _isLoading = false;
  bool _hasMoreData = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMeals();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        !_isLoading &&
        _hasMoreData) {
      _loadMoreMeals();
    }
  }

  Future<void> _loadMeals() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _currentPage = 1;
      _meals = [];
      _hasMoreData = true;
    });

    try {
      final meals = await _mealService.fetchMeals(
        queryParameters: {'page': _currentPage, 'per_page': 10},
      );

      setState(() {
        _meals = meals;
        _hasMoreData = meals.length >= 10;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreMeals() async {
    if (_isLoading || !_hasMoreData) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final newMeals = await _mealService.fetchMeals(
        queryParameters: {'page': _currentPage + 1, 'per_page': 10},
      );

      setState(() {
        _currentPage++;
        _meals.addAll(newMeals);
        _hasMoreData = newMeals.length >= 10;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('فشل تحميل المزيد: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _onRefresh() async {
    await _loadMeals();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screenWidth = constraints.maxWidth;
          final maxWidth = screenWidth > 800 ? 800.0 : double.infinity;

          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: RefreshIndicator(
                onRefresh: _onRefresh,
                child: _buildBody(),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody() {
    // Initial loading
    if (_isLoading && _meals.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(AppSpacing.large),
          child: CircularProgressIndicator(),
        ),
      );
    }

    // Error state
    if (_error != null && _meals.isEmpty) {
      return _buildErrorState();
    }

    // Empty state
    if (_meals.isEmpty) {
      return _buildEmptyState();
    }

    // Meals list with pagination
    return ListView.separated(
      controller: _scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.medium),
      itemCount: _meals.length + 2, // +1 for header, +1 for loading indicator
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.small),
      itemBuilder: (context, index) {
        // Header
        if (index == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.small),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'الوجبات',
                  style: TextStyle(
                    fontSize: AppText.h2,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${_meals.length} وجبة',
                  style: TextStyle(
                    fontSize: AppText.body,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          );
        }

        // Loading indicator at the bottom
        if (index == _meals.length + 1) {
          if (_isLoading) {
            return const Padding(
              padding: EdgeInsets.all(AppSpacing.medium),
              child: Center(child: CircularProgressIndicator()),
            );
          } else if (!_hasMoreData && _meals.isNotEmpty) {
            return Padding(
              padding: const EdgeInsets.all(AppSpacing.medium),
              child: Center(
                child: Text(
                  'تم عرض جميع الوجبات',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: AppText.small,
                  ),
                ),
              ),
            );
          }
          return const SizedBox.shrink();
        }

        // Meal items
        return MealRowWidget(meal: _meals[index - 1]);
      },
    );
  }

  Widget _buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.medium),
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 100),
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'حدث خطأ أثناء تحميل الوجبات',
              style: TextStyle(
                fontSize: AppText.h3,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              _error ?? '',
              style: const TextStyle(
                fontSize: AppText.body,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.medium),
            ElevatedButton.icon(
              onPressed: _loadMeals,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.medium),
      children: [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 100),
            Icon(Icons.restaurant_menu, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'لا توجد وجبات حالياً',
              style: TextStyle(
                fontSize: AppText.h3,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              'اسحب للأسفل لتحديث',
              style: TextStyle(
                fontSize: AppText.body,
                color: Colors.grey.shade500,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
