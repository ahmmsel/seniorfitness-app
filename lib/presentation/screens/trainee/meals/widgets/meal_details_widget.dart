import 'package:flutter/material.dart';
import 'package:app/core/constants/app_colors.dart';
import 'package:app/core/constants/app_spacing.dart';
import 'package:app/core/constants/app_text.dart';
import 'package:app/data/models/meal.dart';
import 'package:app/data/services/meal_service.dart';

class MealDetailsWidget extends StatefulWidget {
  final String mealId;

  const MealDetailsWidget({super.key, required this.mealId});

  @override
  State<MealDetailsWidget> createState() => _MealDetailsWidgetState();
}

class _MealDetailsWidgetState extends State<MealDetailsWidget> {
  final MealService _mealService = MealService();
  late Future<Meal> _mealFuture;

  @override
  void initState() {
    super.initState();
    _loadMeal();
  }

  void _loadMeal() {
    setState(() {
      _mealFuture = _mealService.fetchMeal(widget.mealId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        title: const Text('تفاصيل الوجبة'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.black,
      ),
      body: FutureBuilder<Meal>(
        future: _mealFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return _buildErrorState(snapshot.error.toString());
          }

          if (!snapshot.hasData) {
            return _buildEmptyState();
          }

          final meal = snapshot.data!;
          return _buildMealDetails(meal);
        },
      ),
    );
  }

  Widget _buildErrorState(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: AppSpacing.medium),
            Text(
              'حدث خطأ أثناء تحميل الوجبة',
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
              onPressed: _loadMeal,
              icon: const Icon(Icons.refresh),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'لا توجد بيانات للوجبة',
        style: TextStyle(fontSize: AppText.h3),
      ),
    );
  }

  Widget _buildMealDetails(Meal meal) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildMealImage(meal),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.medium),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.name,
                  style: const TextStyle(
                    fontSize: AppText.h1,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.small),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.small,
                    vertical: AppSpacing.tiny,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    meal.type,
                    style: const TextStyle(
                      fontSize: AppText.body,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
                if (meal.description != null &&
                    meal.description!.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.medium),
                  Text(
                    meal.description!,
                    style: TextStyle(
                      fontSize: AppText.body,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey.shade300,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.medium),
                _buildNutritionCard(meal),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMealImage(Meal meal) {
    return meal.imageUrl != null
        ? Image.network(
            meal.imageUrl!,
            width: double.infinity,
            height: 320.0,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) return child;
              return Container(
                height: 320,
                width: double.infinity,
                color: Colors.grey.shade800,
                child: Center(
                  child: CircularProgressIndicator(
                    value: loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                              loadingProgress.expectedTotalBytes!
                        : null,
                  ),
                ),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return Container(
                height: 320,
                width: double.infinity,
                color: Colors.grey.shade800,
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.broken_image, size: 80, color: Colors.white),
                    SizedBox(height: AppSpacing.small),
                    Text(
                      'فشل تحميل الصورة',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: AppText.body,
                      ),
                    ),
                  ],
                ),
              );
            },
          )
        : Container(
            height: 320,
            width: double.infinity,
            color: Colors.grey.shade800,
            child: const Icon(Icons.restaurant, size: 80, color: Colors.white),
          );
  }

  Widget _buildNutritionCard(Meal meal) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.dinner_dining, size: 24, color: AppColors.primary),
                const SizedBox(width: AppSpacing.small),
                const Text(
                  'القيم الغذائية',
                  style: TextStyle(
                    fontSize: AppText.h3,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.medium),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNutritionItem(
                  icon: Icons.local_fire_department,
                  label: 'السعرات',
                  value: meal.calories,
                ),
                _buildNutritionItem(
                  icon: Icons.fitness_center,
                  label: 'البروتين',
                  value: '${meal.protein}g',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.medium),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNutritionItem(
                  icon: Icons.grain,
                  label: 'الكربوهيدرات',
                  value: '${meal.carbs}g',
                ),
                _buildNutritionItem(
                  icon: Icons.water_drop,
                  label: 'الدهون',
                  value: '${meal.fats}g',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Expanded(
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.primary),
          const SizedBox(width: AppSpacing.small),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: AppText.small,
                  color: Colors.grey.shade400,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: AppText.medium,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
