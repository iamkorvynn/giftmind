import 'package:material_ui/material_ui.dart';

import '../models/occasion.dart';
import '../models/occasion_type.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';
import '../utils/validators.dart';

/// Add or edit an occasion (birthday, anniversary, or custom),
/// linked to a person or standalone.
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

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Occasion' : 'Add Occasion'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const ValueKey('occasion_title_field'),
                controller: _titleController,
                readOnly: _isAutoBirthday,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Occasion title *',
                  hintText: 'e.g. Wedding Anniversary, Graduation',
                  prefixIcon: Icon(Icons.celebration_outlined),
                ),
                validator: (v) =>
                    Validators.requiredText(v, fieldName: 'Occasion title'),
              ),
              const SizedBox(height: 18),
              Text(
                'Occasion type',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<OccasionType>(
                segments: [
                  for (final type in OccasionType.values)
                    ButtonSegment<OccasionType>(
                      value: type,
                      label: Text(type.label),
                    ),
                ],
                selected: {_type},
                onSelectionChanged: _isAutoBirthday
                    ? null
                    : (selection) {
                        setState(() => _type = selection.first);
                      },
              ),
              const SizedBox(height: 16),
              InkWell(
                key: const ValueKey('occasion_date_picker'),
                borderRadius: BorderRadius.circular(12),
                onTap: _isAutoBirthday ? null : _pickDate,
                child: InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Date (repeats yearly) *',
                    prefixIcon: const Icon(Icons.event_outlined),
                    suffixIcon: _isAutoBirthday
                        ? null
                        : const Icon(Icons.calendar_today_outlined),
                    helperText: _isAutoBirthday
                        ? 'Synced with person birthday'
                        : null,
                  ),
                  child: Text(DateTimeUtils.formatFullDate(_date)),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int?>(
                key: const ValueKey('occasion_person_dropdown'),
                initialValue: safePersonId,
                decoration: const InputDecoration(
                  labelText: 'Person (optional)',
                  prefixIcon: Icon(Icons.person_outline),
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
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('occasion_budget_field'),
                controller: _budgetController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Planned budget ($currency)',
                  hintText: '0.00',
                  prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                ),
                validator: (v) => Validators.optionalNonNegativeAmount(
                  v,
                  fieldName: 'Planned budget',
                ),
              ),
              const SizedBox(height: 16),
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
                icon: const Icon(Icons.check),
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
