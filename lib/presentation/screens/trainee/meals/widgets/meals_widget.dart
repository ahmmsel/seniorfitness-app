import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/meal.dart';
import 'package:app/data/services/meal_service.dart';
import 'package:app/presentation/screens/trainee/meals/widgets/meal_row_widget.dart';
import 'package:flutter/material.dart';

class MealsWidget extends StatefulWidget {
  final Map<String, dynamic>? queryParameters;

  const MealsWidget({super.key, this.queryParameters});

  @override
  State<MealsWidget> createState() => _MealsWidgetState();
}

class _MealsWidgetState extends State<MealsWidget> {
  final MealService _mealService = MealService();
  late Future<List<Meal>> _mealsFuture;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  void _loadMeals() {
    setState(() {
      _mealsFuture = _mealService.fetchMeals(
        queryParameters: widget.queryParameters,
      );
    });
  }

  Future<void> _onRefresh() async {
    setState(() {
      _mealsFuture = _mealService.fetchMeals(
        queryParameters: widget.queryParameters,
      );
    });
    await _mealsFuture;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return FutureBuilder<List<Meal>>(
          future: _mealsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return _buildLoadingState();
            }

            if (snapshot.hasError) {
              return _buildErrorState(snapshot.error.toString());
            }

            final meals = snapshot.data ?? [];

            if (meals.isEmpty) {
              return _buildEmptyState();
            }

            return _buildMealsList(meals, constraints.maxHeight);
          },
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(AppSpacing.large),
        child: CircularProgressIndicator(),
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return RefreshIndicator(
      onRefresh: _onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverFillRemaining(
            hasScrollBody: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.medium),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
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
                    error,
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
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
      ),
    );
  }

  Widget _buildMealsList(List<Meal> meals, double maxHeight) {
    // If maxHeight is infinite (inside SingleChildScrollView), use shrinkWrap
    final bool isInfinite = maxHeight.isInfinite;

    final listView = ListView.separated(
      shrinkWrap: isInfinite,
      physics: isInfinite
          ? const NeverScrollableScrollPhysics()
          : const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(AppSpacing.medium),
      itemCount: meals.length + 1,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.small),
      itemBuilder: (context, index) {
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
                  '${meals.length} وجبة',
                  style: TextStyle(
                    fontSize: AppText.body,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          );
        }
        return MealRowWidget(meal: meals[index - 1]);
      },
    );

    if (isInfinite) {
      // In SingleChildScrollView, just return the shrinkWrapped list
      return listView;
    } else {
      // In bounded context (full screen), use SizedBox with RefreshIndicator
      return SizedBox(
        height: maxHeight,
        child: RefreshIndicator(onRefresh: _onRefresh, child: listView),
      );
    }
  }
}
