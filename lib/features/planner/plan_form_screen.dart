import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/ui/api_error_text.dart';
import '../recipes/recipe.dart';
import 'meal_slot.dart';
import 'planned_meal.dart';
import 'planner_model.dart';

class PlanFormScreen extends StatefulWidget {
  const PlanFormScreen({super.key, required this.recipe, this.original});
  final Recipe recipe;
  final PlannedMeal? original;

  @override
  State<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends State<PlanFormScreen> {
  final _form = GlobalKey<FormState>();
  late final _servings = TextEditingController(
    text: '${widget.original?.servings ?? 2}',
  );
  late final _notes = TextEditingController(text: widget.original?.notes ?? '');
  late DateTime _day =
      widget.original?.day ?? DateUtils.dateOnly(DateTime.now());
  late MealSlot _slot = widget.original?.slot ?? MealSlot.dinner;
  bool _dirty = false;
  bool _leaving = false;
  bool _confirming = false;
  bool _submitting = false;

  @override
  void dispose() {
    _servings.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(_day.year - 2),
      lastDate: DateTime(_day.year + 3),
    );
    if (date == null || !mounted) return;
    setState(() {
      _day = date;
      _dirty = true;
    });
  }

  Future<void> _confirmBack() async {
    if (_confirming || _submitting) return;
    _confirming = true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Discard changes?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep editing'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Discard'),
          ),
        ],
      ),
    );
    _confirming = false;
    if (mounted && discard == true) Navigator.pop(context);
  }

  Future<void> _save() async {
    final servings = int.tryParse(_servings.text.trim());
    if (_submitting ||
        _form.currentState?.validate() != true ||
        servings == null) {
      return;
    }
    setState(() => _submitting = true);
    try {
      final saved = await context.read<PlannerModel>().save(
        PlannedMeal(
          id: widget.original?.id,
          recipe: widget.recipe,
          day: _day,
          slot: _slot,
          servings: servings,
          notes: _notes.text.trim(),
          cooked: widget.original?.cooked ?? false,
        ),
      );
      if (!mounted || saved == null) return;
      _leaving = true;
      Navigator.pop(context, saved);
    } on ApiException catch (failure) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(apiErrorText(failure))));
      }
    } finally {
      if (mounted && !_leaving) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<PlannerModel, bool>(
      (model) => model.loading || model.saving,
    );
    return PopScope<PlannedMeal>(
      canPop: !_dirty && !_submitting,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop && !_leaving) await _confirmBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.original == null ? 'Plan a meal' : 'Edit meal'),
        ),
        body: Form(
          key: _form,
          onChanged: _markDirty,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: _fields(busy),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(bool busy) => [
    Text(widget.recipe.name, style: Theme.of(context).textTheme.headlineSmall),
    const SizedBox(height: 16),
    InkWell(
      onTap: busy ? null : _pickDate,
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Date',
          suffixIcon: Icon(Icons.event),
        ),
        child: Text(MaterialLocalizations.of(context).formatFullDate(_day)),
      ),
    ),
    const SizedBox(height: 16),
    DropdownButtonFormField<MealSlot>(
      initialValue: _slot,
      decoration: const InputDecoration(labelText: 'Meal'),
      items: [
        for (final slot in MealSlot.values)
          DropdownMenuItem(value: slot, child: Text(slot.label)),
      ],
      onChanged: busy
          ? null
          : (value) {
              if (value != null) {
                setState(() {
                  _slot = value;
                  _dirty = true;
                });
              }
            },
    ),
    const SizedBox(height: 16),
    TextFormField(
      controller: _servings,
      enabled: !busy,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Servings'),
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      validator: (value) {
        final number = int.tryParse(value?.trim() ?? '');
        return number == null || number < 1 || number > 20
            ? 'Enter 1 to 20 servings.'
            : null;
      },
    ),
    const SizedBox(height: 16),
    TextFormField(
      controller: _notes,
      enabled: !busy,
      maxLength: 200,
      textInputAction: TextInputAction.done,
      decoration: const InputDecoration(labelText: 'Notes (optional)'),
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
    ),
    const SizedBox(height: 16),
    FilledButton(
      onPressed: busy ? null : _save,
      child: _submitting
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Save to plan'),
    ),
  ];
}
