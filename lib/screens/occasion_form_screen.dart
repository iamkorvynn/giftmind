import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/occasion.dart';
import '../models/occasion_type.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';
import '../utils/validators.dart';
import '../widgets/app_motion.dart';

/// Add or edit an occasion (birthday, anniversary, or custom),
/// matching the Stitch Occasion Form design.
class OccasionFormScreen extends StatefulWidget {
  const OccasionFormScreen({
    super.key,
    required this.controller,
    this.existingOccasion,
    this.initialPersonId,
  });

  final AppController controller;
  final Occasion? existingOccasion;
  final int? initialPersonId;

  bool get isEditing => existingOccasion != null;

  @override
  State<OccasionFormScreen> createState() => _OccasionFormScreenState();
}

class _OccasionFormScreenState extends State<OccasionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _budgetController;
  late final TextEditingController _notesController;

  late OccasionType _type;
  int? _personId;
  late DateTime _date;
  bool _isSaving = false;

  bool get _isAutoBirthday => widget.existingOccasion?.isAutoBirthday ?? false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingOccasion;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _budgetController = TextEditingController(
      text: (existing != null && existing.plannedBudget > 0)
          ? existing.plannedBudget.toStringAsFixed(2)
          : '',
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');

    _type = existing?.type ?? OccasionType.anniversary;
    _personId = existing?.personId ?? widget.initialPersonId;
    _date = existing != null
        ? DateTimeUtils.localDateFromUtcMillis(existing.dateMillis)
        : DateTimeUtils.dateOnlyLocal(DateTime.now());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _budgetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    if (_isAutoBirthday) return;
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 10, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() => _date = DateTime(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _isSaving = true);

    final budget =
        CurrencyUtils.parseOptionalNonNegative(_budgetController.text) ?? 0.0;
    final dateMillis = DateTimeUtils.utcMillisFromLocalDate(_date);

    try {
      if (widget.isEditing) {
        final updated = widget.existingOccasion!.copyWith(
          title: _titleController.text.trim(),
          type: _type,
          personId: _personId,
          clearPersonId: _personId == null,
          dateMillis: dateMillis,
          plannedBudget: budget,
          notes: _notesController.text.trim(),
        );
        await widget.controller.updateOccasion(updated);
      } else {
        await widget.controller.addOccasion(
          personId: _personId,
          title: _titleController.text.trim(),
          type: _type,
          dateMillis: dateMillis,
          plannedBudget: budget,
          notes: _notesController.text.trim(),
        );
      }
      if (mounted) {
        Navigator.of(context).pop(true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currency = widget.controller.settings.currencySymbol;
    final people = widget.controller.people;
    final validIds = people.map((p) => p.id).toSet();
    final safePersonId =
        (_personId != null && validIds.contains(_personId)) ? _personId : null;
    final textPrimary = AppColors.adaptiveTextPrimary(context);
    final textSecondary = AppColors.adaptiveTextSecondary(context);
    final animate = AppMotion.enabled(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Occasion' : 'Add Occasion'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Occasion type',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
                    ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  for (var i = 0; i < OccasionType.values.length; i++) ...[
                    if (i > 0) const SizedBox(width: 10),
                    Expanded(
                      child: _OccasionTypeTile(
                        type: OccasionType.values[i],
                        selected: _type == OccasionType.values[i],
                        enabled: !_isAutoBirthday,
                        animate: animate,
                        onTap: () =>
                            setState(() => _type = OccasionType.values[i]),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 18),
              TextFormField(
                key: const ValueKey('occasion_title_field'),
                controller: _titleController,
                readOnly: _isAutoBirthday,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Occasion title *',
                  hintText: 'e.g. Mom & Dad Anniversary',
                  prefixIcon: Icon(PhosphorIconsRegular.confetti, size: 20),
                ),
                validator: (v) =>
                    Validators.requiredText(v, fieldName: 'Occasion title'),
              ),
              const SizedBox(height: 14),
              InkWell(
                key: const ValueKey('occasion_date_picker'),
                borderRadius: BorderRadius.circular(20),
                onTap: _isAutoBirthday ? null : _pickDate,
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: const BoxDecoration(
                            color: AppColors.secondaryContainer,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            PhosphorIconsFill.calendar,
                            color: AppColors.secondary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Date (repeats yearly) *',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                DateTimeUtils.formatFullDate(_date),
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      fontWeight: FontWeight.w700,
                                      color: textPrimary,
                                    ),
                              ),
                              if (_isAutoBirthday)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    'Synced with person birthday',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (!_isAutoBirthday)
                          Icon(
                            PhosphorIconsRegular.caretRight,
                            size: 18,
                            color: textSecondary,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<int?>(
                key: const ValueKey('occasion_person_dropdown'),
                initialValue: safePersonId,
                decoration: const InputDecoration(
                  labelText: 'Person (optional)',
                  prefixIcon: Icon(PhosphorIconsRegular.user, size: 20),
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Standalone occasion'),
                  ),
                  for (final person in people)
                    DropdownMenuItem<int?>(
                      value: person.id,
                      child: Text(person.name),
                    ),
                ],
                onChanged: _isAutoBirthday
                    ? null
                    : (value) => setState(() => _personId = value),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('occasion_budget_field'),
                controller: _budgetController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Planned budget ($currency)',
                  hintText: '0.00',
                  prefixIcon:
                      const Icon(PhosphorIconsRegular.wallet, size: 20),
                ),
                validator: (v) => Validators.optionalNonNegativeAmount(
                  v,
                  fieldName: 'Planned budget',
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('occasion_notes_field'),
                controller: _notesController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Plans, venue, theme...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const ValueKey('occasion_save_button'),
                onPressed: _isSaving ? null : _save,
                icon: const Icon(PhosphorIconsBold.check, size: 18),
                label: Text(
                  _isSaving
                      ? 'Saving...'
                      : (widget.isEditing ? 'Save Changes' : 'Add Occasion'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OccasionTypeTile extends StatelessWidget {
  const _OccasionTypeTile({
    required this.type,
    required this.selected,
    required this.enabled,
    required this.animate,
    required this.onTap,
  });

  final OccasionType type;
  final bool selected;
  final bool enabled;
  final bool animate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (regularIcon, filledIcon) = switch (type) {
      OccasionType.birthday => (
          PhosphorIconsRegular.cake,
          PhosphorIconsFill.cake,
        ),
      OccasionType.anniversary => (
          PhosphorIconsRegular.heart,
          PhosphorIconsFill.heart,
        ),
      OccasionType.custom => (
          PhosphorIconsRegular.confetti,
          PhosphorIconsFill.confetti,
        ),
    };

    return ScaleTap(
      onTap: enabled ? onTap : null,
      scaleDown: 0.96,
      child: AnimatedContainer(
        duration: animate ? AppMotion.micro : Duration.zero,
        curve: AppMotion.easeOut,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primaryContainer
              : AppColors.adaptiveSurface(context),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? AppColors.primary.withValues(alpha: 0.4)
                : AppColors.adaptiveBorder(context),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primary
                    : AppColors.adaptiveSurfaceLow(context),
                shape: BoxShape.circle,
              ),
              child: Icon(
                selected ? filledIcon : regularIcon,
                size: 19,
                color: selected
                    ? Colors.white
                    : AppColors.adaptiveTextSecondary(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              type.label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected
                    ? AppColors.onPrimaryContainer
                    : AppColors.adaptiveTextSecondary(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
