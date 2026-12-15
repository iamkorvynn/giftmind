import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/person.dart';
import '../models/relationship_type.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';
import '../utils/validators.dart';
import '../widgets/app_motion.dart';

/// Add or edit a person matching the Stitch Person Form design while keeping
/// off-screen fields mounted in a SingleChildScrollView for validation.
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
  int _selectedSwatchIndex = 0;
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
      if (existing.name.isNotEmpty) {
        _selectedSwatchIndex =
            existing.name.codeUnitAt(0) % AppColors.avatarTints.length;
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

  String _previewInitials(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return trimmed.substring(0, trimmed.length >= 2 ? 2 : 1).toUpperCase();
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
    final (avatarBg, avatarFg) = AppColors.avatarTints[_selectedSwatchIndex];
    final textPrimary = AppColors.adaptiveTextPrimary(context);
    final textSecondary = AppColors.adaptiveTextSecondary(context);
    final animate = AppMotion.enabled(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Person' : 'Add Person'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StaggeredEntrance(
                index: 0,
                child: Column(
                  children: [
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _nameController,
                      builder: (context, value, _) {
                        return AnimatedContainer(
                          duration: animate ? AppMotion.micro : Duration.zero,
                          width: 88,
                          height: 88,
                          decoration: BoxDecoration(
                            color: avatarBg,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary.withValues(alpha: 0.25),
                              width: 2.5,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primary.withValues(alpha: 0.08),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            _previewInitials(value.text),
                            style: TextStyle(
                              color: avatarFg,
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        for (var i = 0; i < AppColors.avatarTints.length; i++)
                          GestureDetector(
                            onTap: () =>
                                setState(() => _selectedSwatchIndex = i),
                            child: AnimatedContainer(
                              duration: animate
                                  ? AppMotion.micro
                                  : Duration.zero,
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.avatarTints[i].$1,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _selectedSwatchIndex == i
                                      ? AppColors.primary
                                      : AppColors.adaptiveBorder(context),
                                  width: _selectedSwatchIndex == i ? 2.5 : 1,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              StaggeredEntrance(
                index: 1,
                child: TextFormField(
                  key: const ValueKey('person_name_field'),
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Name *',
                    hintText: 'e.g. Maya Lin',
                    prefixIcon: Icon(PhosphorIconsRegular.user, size: 20),
                  ),
                  validator: (v) =>
                      Validators.requiredText(v, fieldName: 'Name'),
                ),
              ),
              const SizedBox(height: 16),
              StaggeredEntrance(
                index: 2,
                child: InkWell(
                  key: const ValueKey('person_birthday_picker'),
                  borderRadius: BorderRadius.circular(20),
                  onTap: _pickBirthday,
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
                              PhosphorIconsFill.cake,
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
                                  'Birthday *',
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
                                  DateTimeUtils.formatFullDate(_birthday),
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: textPrimary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              DateTimeUtils.formatMonthDay(_birthday),
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Relationship',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: textPrimary,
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
                    prefixIcon: Icon(PhosphorIconsRegular.tag, size: 20),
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
                  prefixIcon:
                      const Icon(PhosphorIconsRegular.wallet, size: 20),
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
                  hintText: 'Gift preferences, sizes, favorite colors...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const ValueKey('person_save_button'),
                onPressed: _isSaving ? null : _save,
                icon: const Icon(PhosphorIconsBold.check, size: 18),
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
