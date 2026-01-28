import 'package:app/data/models/coach_plan.dart';
import 'package:app/data/services/meal_service.dart';
import 'package:app/data/services/workout_service.dart';
// Removed in-flow creation modals — selection is dropdown-only now.
import 'package:app/blocs/coach_purchase/coach_purchase_cubit.dart';
import 'package:app/blocs/coach_purchase/coach_purchase_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CreatePlanScreen extends StatefulWidget {
  final String? clientName;
  final String? purchaseId;
  final int? traineePlanId;

  const CreatePlanScreen({
    super.key,
    this.clientName,
    this.purchaseId,
    this.traineePlanId,
  });

  @override
  State<CreatePlanScreen> createState() => _CreatePlanScreenState();
}

class _SelectableItem<T> {
  final T id;
  final String label;

  const _SelectableItem({required this.id, required this.label});
}

class _CreatePlanScreenState extends State<CreatePlanScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  // Manual ID entry removed — selection is dropdown-only.
  String _type = 'workout';
  bool _isSubmitting = false;
  String? _loadError;
  bool _isLoadingResources = false;
  String? _resourcesError;

  final MealService _mealService = MealService();
  final WorkoutService _workoutService = WorkoutService();

  List<_SelectableItem<int>> _workoutOptions = const [];
  List<_SelectableItem<int>> _mealOptions = const [];
  List<int> _selectedWorkoutIds = [];
  List<int> _selectedMealIds = [];
  final GlobalKey<FormFieldState<int>> _workoutDropdownKey =
      GlobalKey<FormFieldState<int>>();
  final GlobalKey<FormFieldState<int>> _mealDropdownKey =
      GlobalKey<FormFieldState<int>>();

  @override
  void initState() {
    super.initState();
    _loadSupportData();
  }

  // Helper to update plan `type` and reset related selections/inputs.
  void _onTypeChanged(String next) {
    setState(() {
      _type = next;
      if (_type == 'nutrition') {
        _selectedWorkoutIds = [];
        _workoutDropdownKey.currentState?.reset();
      } else if (_type == 'workout') {
        _selectedMealIds = [];
        _mealDropdownKey.currentState?.reset();
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    // no manual controllers to dispose
    super.dispose();
  }

  Future<void> _loadSupportData() async {
    setState(() {
      _isLoadingResources = true;
      _resourcesError = null;
    });

    try {
      final meals = await _mealService.fetchMeals(
        queryParameters: {'per_page': 100},
      );
      final workouts = await _workoutService.fetchWorkouts(
        queryParameters: {'per_page': 100},
      );

      final mealIds = <int>{};
      final mealItems = <_SelectableItem<int>>[];
      for (final m in meals) {
        final id = int.tryParse(m.id.toString());
        if (id != null && mealIds.add(id)) {
          mealItems.add(_SelectableItem(id: id, label: m.name));
        }
      }
      mealItems.sort((a, b) => a.label.compareTo(b.label));

      final workoutItems = workouts
          .map((w) => _SelectableItem(id: w.id, label: w.name))
          .toList();
      workoutItems.sort((a, b) => a.label.compareTo(b.label));

      if (!mounted) return;
      setState(() {
        _mealOptions = mealItems;
        _workoutOptions = workoutItems;
        _isLoadingResources = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _resourcesError = e.toString();
        _isLoadingResources = false;
      });
    }
  }

  String _workoutLabel(int id) {
    return _workoutOptions
        .firstWhere(
          (item) => item.id == id,
          orElse: () => _SelectableItem(id: id, label: 'تمرين $id'),
        )
        .label;
  }

  String _mealLabel(int id) {
    return _mealOptions
        .firstWhere(
          (item) => item.id == id,
          orElse: () => _SelectableItem(id: id, label: 'وجبة $id'),
        )
        .label;
  }

  Widget _buildWorkoutSelector() {
    final available = _workoutOptions
        .where((item) => !_selectedWorkoutIds.contains(item.id))
        .toList(growable: false);

    Widget summary;
    if (_selectedWorkoutIds.isEmpty) {
      summary = Text(
        available.isEmpty
            ? 'لا توجد تمارين متاحة حاليًا'
            : 'لم يتم اختيار تمارين بعد',
        style: Theme.of(context).textTheme.bodySmall,
      );
    } else {
      summary = Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _selectedWorkoutIds
            .map(
              (id) => Chip(
                label: Text(_workoutLabel(id)),
                onDeleted: () {
                  setState(() {
                    _selectedWorkoutIds = _selectedWorkoutIds
                        .where((v) => v != id)
                        .toList(growable: false);
                  });
                  _workoutDropdownKey.currentState?.reset();
                },
              ),
            )
            .toList(growable: false),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                key: _workoutDropdownKey,
                initialValue: null,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'التدريبات',
                  helperText: 'اختر تمرينًا لإضافته للخطة',
                ),
                items: available
                    .map(
                      (item) => DropdownMenuItem<int>(
                        value: item.id,
                        child: Text(item.label),
                      ),
                    )
                    .toList(growable: false),
                onChanged: available.isEmpty
                    ? null
                    : (value) {
                        if (value == null) return;
                        setState(
                          () => _selectedWorkoutIds = [
                            ..._selectedWorkoutIds,
                            value,
                          ],
                        );
                        _workoutDropdownKey.currentState?.reset();
                      },
                hint: const Text('اختر تمرين'),
                disabledHint: const Text('لا يوجد تمارين للاختيار'),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        const SizedBox(height: 8),
        summary,
        if (available.isEmpty && _selectedWorkoutIds.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'تم اختيار جميع التمارين المتاحة',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  Widget _buildMealSelector() {
    final available = _mealOptions
        .where((item) => !_selectedMealIds.contains(item.id))
        .toList(growable: false);

    Widget summary;
    if (_selectedMealIds.isEmpty) {
      summary = Text(
        available.isEmpty
            ? 'لا توجد وجبات متاحة حاليًا'
            : 'لم يتم اختيار وجبات بعد',
        style: Theme.of(context).textTheme.bodySmall,
      );
    } else {
      summary = Wrap(
        spacing: 8,
        runSpacing: 8,
        children: _selectedMealIds
            .map(
              (id) => Chip(
                label: Text(_mealLabel(id)),
                onDeleted: () {
                  setState(
                    () => _selectedMealIds = _selectedMealIds
                        .where((v) => v != id)
                        .toList(growable: false),
                  );
                  _mealDropdownKey.currentState?.reset();
                },
              ),
            )
            .toList(growable: false),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                key: _mealDropdownKey,
                initialValue: null,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'الوجبات',
                  helperText: 'اختر وجبة لإضافتها للخطة',
                ),
                items: available
                    .map(
                      (item) => DropdownMenuItem<int>(
                        value: item.id,
                        child: Text(item.label),
                      ),
                    )
                    .toList(growable: false),
                onChanged: available.isEmpty
                    ? null
                    : (value) {
                        if (value == null) return;
                        setState(
                          () => _selectedMealIds = [..._selectedMealIds, value],
                        );
                        _mealDropdownKey.currentState?.reset();
                      },
                hint: const Text('اختر وجبة'),
                disabledHint: const Text('لا توجد وجبات للاختيار'),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        const SizedBox(height: 8),
        summary,
        if (available.isEmpty && _selectedMealIds.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'تم اختيار جميع الوجبات المتاحة',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
      ],
    );
  }

  // Manual ID parsing removed — selection is dropdown-only now.

  Future<void> _submit() async {
    final cubit = context.read<CoachPurchaseCubit>();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final workoutIds = _type == 'nutrition'
        ? const <int>[]
        : List<int>.from(_selectedWorkoutIds);

    final mealIds = _type == 'workout'
        ? const <int>[]
        : List<int>.from(_selectedMealIds);

    final plan = CoachPlan(
      type: _type,
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      workoutIds: workoutIds,
      mealIds: mealIds,
      traineePlanId: widget.traineePlanId,
    );

    setState(() => _isSubmitting = true);
    try {
      if (widget.purchaseId != null) {
        await cubit.createPlanAndComplete(
          purchaseId: widget.purchaseId!,
          planDraft: plan,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('تم إنشاء الخطة وتعيينها')),
        );
        Navigator.pop(context);
        return;
      }

      final created = await cubit.createPlan(plan);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم إنشاء الخطة')));
      Navigator.pop(context, created);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('حاول مرة أخرى لاحقا')));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CoachPurchaseCubit, CoachPurchaseState>(
      builder: (context, state) {
        // If no clientName and no purchaseId, show pre-selection of pending purchases.
        if (widget.clientName == null && widget.purchaseId == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('إنشاء خطة'), centerTitle: true),
            body: Builder(
              builder: (context) {
                if (_loadError != null) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('حاول مرة أخرى لاحقا'),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _loadSupportData,
                            child: const Text('إعادة المحاولة'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (state.isLoadingPurchases) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state.purchases.isEmpty) {
                  return const Center(child: Text('لا توجد طلبات معلقة'));
                }

                return Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('اختر عميل لتعيين الخطة'),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.builder(
                          itemCount: state.purchases.length,
                          itemBuilder: (context, index) {
                            final p = state.purchases[index];
                            return ListTile(
                              title: Text(p.traineeName ?? 'عميل ${p.id}'),
                              subtitle: Text('حالة: ${p.status}'),
                              trailing: ElevatedButton(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => CreatePlanScreen(
                                        clientName: p.traineeName,
                                        purchaseId: p.id,
                                      ),
                                    ),
                                  );
                                },
                                child: const Text('ابدأ الخطة'),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        }

        final appBar = AppBar(
          title: Text(
            widget.clientName == null
                ? 'إنشاء خطة'
                : 'إنشاء خطة لـ ${widget.clientName}',
          ),
          centerTitle: true,
        );
        final showResourceErrorBanner = _resourcesError != null;

        return Scaffold(
          appBar: appBar,
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showResourceErrorBanner)
                    Card(
                      color: Theme.of(context).colorScheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'تعذر تحميل قائمة التمارين أو الوجبات',
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onErrorContainer,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _resourcesError!,
                              style: TextStyle(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onErrorContainer,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                onPressed: _loadSupportData,
                                icon: const Icon(Icons.refresh),
                                label: const Text('إعادة المحاولة'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  DropdownButtonFormField<String>(
                    initialValue: _type,
                    decoration: const InputDecoration(labelText: 'نوع الخطة'),
                    items: const [
                      DropdownMenuItem(value: 'workout', child: Text('تمارين')),
                      DropdownMenuItem(
                        value: 'nutrition',
                        child: Text('تغذية'),
                      ),
                      DropdownMenuItem(
                        value: 'full_package',
                        child: Text('شاملة'),
                      ),
                    ],
                    onChanged: (value) => _onTypeChanged(value ?? 'workout'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(labelText: 'عنوان الخطة'),
                    validator: (value) =>
                        (value == null || value.trim().isEmpty)
                        ? 'مطلوب'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(labelText: 'وصف مختصر'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  if (_isLoadingResources)
                    const Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: LinearProgressIndicator(minHeight: 4),
                    ),
                  if (_type != 'nutrition') ...[
                    _buildWorkoutSelector(),
                    if (_workoutOptions.isEmpty) const SizedBox(height: 8),
                    // manual workout ID entry removed; selection is dropdown-only
                    const SizedBox(height: 12),
                  ],
                  if (_type != 'workout') ...[
                    _buildMealSelector(),
                    if (_mealOptions.isEmpty) const SizedBox(height: 8),
                    // manual meal ID entry removed; selection is dropdown-only
                    const SizedBox(height: 12),
                  ],
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : () => _submit(),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              widget.purchaseId != null
                                  ? 'إنشاء وتعيين الخطة'
                                  : 'إنشاء الخطة',
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
