import 'package:material_ui/material_ui.dart';

import '../models/person.dart';
import '../models/relationship_type.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';
import '../utils/validators.dart';

/// Add or edit a person using a SingleChildScrollView + Column form so
/// off-screen fields always remain mounted and validated on save.
class PersonFormScreen extends StatefulWidget {
  const PersonFormScreen({
    super.key,
    required this.controller,
    this.existingPerson,
  });

  final AppController controller;
  final Person? existingPerson;

  bool get isEditing => existingPerson != null;

  @override
  State<PersonFormScreen> createState() => _PersonFormScreenState();
}

class _PersonFormScreenState extends State<PersonFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _customRelController;
  late final TextEditingController _budgetController;
  late final TextEditingController _notesController;

  late DateTime _birthday;
  late String _selectedRelationshipOption;
  bool _isSaving = false;

  static const _customOptionKey = '__custom__';

  @override
  void initState() {
    super.initState();
    final existing = widget.existingPerson;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _budgetController = TextEditingController(
      text: (existing != null && existing.plannedBudget > 0)
          ? existing.plannedBudget.toStringAsFixed(2)
          : '',
    );
    _notesController = TextEditingController(text: existing?.notes ?? '');

    if (existing != null) {
      _birthday = DateTimeUtils.localDateFromUtcMillis(existing.birthdayMillis);
      if (RelationshipPreset.isPreset(existing.relationship)) {
        _selectedRelationshipOption =
            RelationshipPreset.normalize(existing.relationship);
        _customRelController = TextEditingController();
      } else {
        _selectedRelationshipOption = _customOptionKey;
        _customRelController =
            TextEditingController(text: existing.relationship);
      }
    } else {
      final now = DateTime.now();
      _birthday = DateTime(now.year - 25, now.month, now.day);
      _selectedRelationshipOption = RelationshipPreset.friend.label;
      _customRelController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _customRelController.dispose();
    _budgetController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthday() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthday,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year + 1, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() => _birthday = DateTime(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _isSaving = true);

    final relationship = _selectedRelationshipOption == _customOptionKey
        ? RelationshipPreset.normalize(_customRelController.text)
        : _selectedRelationshipOption;
    final budget =
        CurrencyUtils.parseOptionalNonNegative(_budgetController.text) ?? 0.0;
    final birthdayMillis = DateTimeUtils.utcMillisFromLocalDate(_birthday);

    try {
      if (widget.isEditing) {
        final updated = widget.existingPerson!.copyWith(
          name: _nameController.text.trim(),
          birthdayMillis: birthdayMillis,
          relationship: relationship,
          plannedBudget: budget,
          notes: _notesController.text.trim(),
        );
        await widget.controller.updatePerson(updated);
      } else {
        await widget.controller.addPerson(
          name: _nameController.text.trim(),
          birthdayMillis: birthdayMillis,
          relationship: relationship,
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

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Person' : 'Add Person'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const ValueKey('person_name_field'),
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Name *',
                  hintText: 'e.g. Maya Lin',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) =>
                    Validators.requiredText(v, fieldName: 'Name'),
              ),
              const SizedBox(height: 16),
              InkWell(
                key: const ValueKey('person_birthday_picker'),
                borderRadius: BorderRadius.circular(12),
                onTap: _pickBirthday,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Birthday *',
                    prefixIcon: Icon(Icons.cake_outlined),
                    suffixIcon: Icon(Icons.calendar_today_outlined),
                  ),
                  child: Text(
                    DateTimeUtils.formatFullDate(_birthday),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Relationship',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final preset in RelationshipPreset.presetLabels)
                    ChoiceChip(
                      label: Text(preset),
                      selected: _selectedRelationshipOption == preset,
                      onSelected: (_) {
                        setState(() => _selectedRelationshipOption = preset);
                      },
                    ),
                  ChoiceChip(
                    key: const ValueKey('custom_relationship_chip'),
                    label: const Text('Custom'),
                    selected: _selectedRelationshipOption == _customOptionKey,
                    onSelected: (_) {
                      setState(
                        () => _selectedRelationshipOption = _customOptionKey,
                      );
                    },
                  ),
                ],
              ),
              if (_selectedRelationshipOption == _customOptionKey) ...[
                const SizedBox(height: 12),
                TextFormField(
                  key: const ValueKey('custom_relationship_field'),
                  controller: _customRelController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Custom relationship label *',
                    hintText: 'e.g. Mentor, Neighbor, Cousin',
                    prefixIcon: Icon(Icons.label_outline),
                  ),
                  validator: (v) => Validators.requiredText(
                    v,
                    fieldName: 'Custom relationship',
                  ),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('person_budget_field'),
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
                key: const ValueKey('person_notes_field'),
                controller: _notesController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Sizes, favorite colors, hobbies...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const ValueKey('person_save_button'),
                onPressed: _isSaving ? null : _save,
                icon: const Icon(Icons.check),
                label: Text(
                  _isSaving
                      ? 'Saving...'
                      : (widget.isEditing ? 'Save Changes' : 'Add Person'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
