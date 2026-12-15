import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/gift_idea.dart';
import '../models/gift_status.dart';
import '../models/occasion.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';
import '../utils/validators.dart';
import '../widgets/app_motion.dart';

/// Add or edit a gift idea with the interactive 3-step Idea -> Bought -> Given
/// visual journey selector matching the Stitch Gift Idea Form design.
class GiftIdeaFormScreen extends StatefulWidget {
  const GiftIdeaFormScreen({
    super.key,
    required this.controller,
    required this.personId,
    this.existingGift,
    this.initialOccasionId,
  });

  final AppController controller;
  final int personId;
  final GiftIdea? existingGift;
  final int? initialOccasionId;

  bool get isEditing => existingGift != null;

  @override
  State<GiftIdeaFormScreen> createState() => _GiftIdeaFormScreenState();
}

class _GiftIdeaFormScreenState extends State<GiftIdeaFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _priceController;
  late final TextEditingController _storeController;
  late final TextEditingController _notesController;

  late GiftStatus _status;
  int? _occasionId;
  late DateTime _givenDate;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingGift;
    _titleController = TextEditingController(text: existing?.title ?? '');
    _priceController = TextEditingController(
      text: (existing != null && existing.estimatedPrice > 0)
          ? existing.estimatedPrice.toStringAsFixed(2)
          : '',
    );
    _storeController =
        TextEditingController(text: existing?.storeOrLink ?? '');
    _notesController = TextEditingController(text: existing?.notes ?? '');

    _status = existing?.status ?? GiftStatus.idea;
    _occasionId = existing?.occasionId ?? widget.initialOccasionId;
    _givenDate = existing?.givenAtMillis != null
        ? DateTimeUtils.localDateFromUtcMillis(existing!.givenAtMillis!)
        : DateTimeUtils.dateOnlyLocal(DateTime.now());
  }

  @override
  void dispose() {
    _titleController.dispose();
    _priceController.dispose();
    _storeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickGivenDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _givenDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5, 12, 31),
    );
    if (picked != null && mounted) {
      setState(() => _givenDate = DateTime(picked.year, picked.month, picked.day));
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() => _isSaving = true);

    final price =
        CurrencyUtils.parseOptionalNonNegative(_priceController.text) ?? 0.0;
    final givenAtMillis = _status == GiftStatus.given
        ? DateTimeUtils.utcMillisFromLocalDate(_givenDate)
        : null;

    try {
      if (widget.isEditing) {
        final updated = widget.existingGift!.copyWith(
          title: _titleController.text.trim(),
          estimatedPrice: price,
          storeOrLink: _storeController.text.trim(),
          occasionId: _occasionId,
          clearOccasionId: _occasionId == null,
          status: _status,
          givenAtMillis: givenAtMillis,
          clearGivenAt: _status != GiftStatus.given,
          notes: _notesController.text.trim(),
        );
        await widget.controller.updateGiftIdea(updated);
      } else {
        await widget.controller.addGiftIdea(
          personId: widget.personId,
          occasionId: _occasionId,
          title: _titleController.text.trim(),
          estimatedPrice: price,
          storeOrLink: _storeController.text.trim(),
          status: _status,
          givenAtMillis: givenAtMillis,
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
    final person = widget.controller.personById(widget.personId);
    final personOccasions = widget.controller.occasionsForPerson(widget.personId);
    final validOccasionIds = personOccasions.map((o) => o.id).toSet();
    final safeOccasionId =
        (_occasionId != null && validOccasionIds.contains(_occasionId))
            ? _occasionId
            : null;
    final textPrimary = AppColors.adaptiveTextPrimary(context);
    final textSecondary = AppColors.adaptiveTextSecondary(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Gift Idea' : 'Add Gift Idea'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (person != null) ...[
                StaggeredEntrance(
                  index: 0,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor:
                                AppColors.avatarTintFor(person.name).$1,
                            child: Text(
                              person.initials,
                              style: TextStyle(
                                color: AppColors.avatarTintFor(person.name).$2,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'GIFT FOR',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 0.8,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  person.name,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: textPrimary,
                                      ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              person.relationship,
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSecondaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                key: const ValueKey('gift_title_field'),
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Gift title *',
                  hintText: 'e.g. Pour-over Coffee Kettle',
                  prefixIcon: Icon(PhosphorIconsRegular.gift, size: 20),
                ),
                validator: (v) =>
                    Validators.requiredText(v, fieldName: 'Gift title'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('gift_price_field'),
                controller: _priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Estimated price ($currency)',
                  hintText: 'Leave blank for no price',
                  prefixIcon:
                      const Icon(PhosphorIconsRegular.currencyDollar, size: 20),
                ),
                validator: (v) =>
                    Validators.optionalNonNegativeAmount(v, fieldName: 'Price'),
              ),
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('gift_store_field'),
                controller: _storeController,
                decoration: const InputDecoration(
                  labelText: 'Store or link (optional)',
                  hintText: 'e.g. Local Bookstore or https://...',
                  prefixIcon: Icon(PhosphorIconsRegular.link, size: 20),
                ),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<int?>(
                key: const ValueKey('gift_occasion_dropdown'),
                initialValue: safeOccasionId,
                decoration: const InputDecoration(
                  labelText: 'Occasion (optional)',
                  prefixIcon: Icon(PhosphorIconsRegular.calendarHeart, size: 20),
                ),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('General / No specific occasion'),
                  ),
                  for (final occ in personOccasions)
                    DropdownMenuItem<int?>(
                      value: occ.id,
                      child: Text(_occasionLabel(occ)),
                    ),
                ],
                onChanged: (value) => setState(() => _occasionId = value),
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'GIFT STATUS JOURNEY',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.7,
                                  color: textSecondary,
                                ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: switch (_status) {
                                GiftStatus.idea => AppColors.ideaContainer,
                                GiftStatus.bought => AppColors.boughtContainer,
                                GiftStatus.given => AppColors.givenContainer,
                              },
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              _status.label,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: switch (_status) {
                                  GiftStatus.idea => AppColors.ideaBadge,
                                  GiftStatus.bought => AppColors.boughtBadge,
                                  GiftStatus.given => AppColors.givenBadge,
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _StatusJourneyStepper(
                        selected: _status,
                        onSelect: (st) => setState(() => _status = st),
                      ),
                    ],
                  ),
                ),
              ),
              if (_status == GiftStatus.given) ...[
                const SizedBox(height: 14),
                InkWell(
                  key: const ValueKey('gift_given_date_picker'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: _pickGivenDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date given',
                      prefixIcon:
                          Icon(PhosphorIconsRegular.calendarCheck, size: 20),
                      suffixIcon:
                          Icon(PhosphorIconsRegular.calendar, size: 18),
                    ),
                    child: Text(DateTimeUtils.formatFullDate(_givenDate)),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              TextFormField(
                key: const ValueKey('gift_notes_field'),
                controller: _notesController,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Notes (optional)',
                  hintText: 'Color, size, wrapping idea...',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const ValueKey('gift_save_button'),
                onPressed: _isSaving ? null : _save,
                icon: const Icon(PhosphorIconsBold.check, size: 18),
                label: Text(
                  _isSaving
                      ? 'Saving...'
                      : (widget.isEditing ? 'Save Changes' : 'Add Gift Idea'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _occasionLabel(Occasion occ) {
    final date = DateTimeUtils.localDateFromUtcMillis(occ.dateMillis);
    return '${occ.title} (${DateTimeUtils.formatMonthDay(date)})';
  }
}

class _StatusJourneyStepper extends StatelessWidget {
  const _StatusJourneyStepper({
    required this.selected,
    required this.onSelect,
  });

  final GiftStatus selected;
  final ValueChanged<GiftStatus> onSelect;

  @override
  Widget build(BuildContext context) {
    final animate = AppMotion.enabled(context);
    final trackColor = AppColors.adaptiveSurfaceLow(context);
    final progressFactor = switch (selected) {
      GiftStatus.idea => 0.0,
      GiftStatus.bought => 0.5,
      GiftStatus.given => 1.0,
    };

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 20, left: 36, right: 36),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: Container(
              height: 4,
              color: trackColor,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: animate ? AppMotion.transition : Duration.zero,
                      curve: AppMotion.easeOut,
                      width: constraints.maxWidth * progressFactor,
                      height: 4,
                      color: AppColors.primary,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final step in GiftStatus.values)
              Expanded(
                child: _JourneyNodeButton(
                  status: step,
                  isActive: selected == step,
                  isCompleted: step.index < selected.index,
                  animate: animate,
                  onTap: () => onSelect(step),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _JourneyNodeButton extends StatelessWidget {
  const _JourneyNodeButton({
    required this.status,
    required this.isActive,
    required this.isCompleted,
    required this.animate,
    required this.onTap,
  });

  final GiftStatus status;
  final bool isActive;
  final bool isCompleted;
  final bool animate;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (accent, softBg, regularIcon, filledIcon) = switch (status) {
      GiftStatus.idea => (
          AppColors.ideaBadge,
          AppColors.ideaContainer,
          PhosphorIconsRegular.lightbulb,
          PhosphorIconsFill.lightbulb,
        ),
      GiftStatus.bought => (
          AppColors.boughtBadge,
          AppColors.boughtContainer,
          PhosphorIconsRegular.shoppingBag,
          PhosphorIconsFill.shoppingBag,
        ),
      GiftStatus.given => (
          AppColors.givenBadge,
          AppColors.givenContainer,
          PhosphorIconsRegular.gift,
          PhosphorIconsFill.gift,
        ),
    };

    final activeOrDone = isActive || isCompleted;

    return ScaleTap(
      onTap: onTap,
      scaleDown: 0.94,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: animate ? AppMotion.micro : Duration.zero,
            curve: AppMotion.springOut,
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: activeOrDone ? accent : AppColors.adaptiveSurfaceLow(context),
              shape: BoxShape.circle,
              border: Border.all(
                color: isActive
                    ? softBg
                    : AppColors.adaptiveBorder(context),
                width: isActive ? 4 : 1,
              ),
            ),
            child: Icon(
              activeOrDone ? filledIcon : regularIcon,
              size: 20,
              color: activeOrDone
                  ? Colors.white
                  : AppColors.adaptiveTextSecondary(context),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isActive ? FontWeight.w800 : FontWeight.w600,
              color: isActive
                  ? accent
                  : AppColors.adaptiveTextSecondary(context),
            ),
          ),
        ],
      ),
    );
  }
}
