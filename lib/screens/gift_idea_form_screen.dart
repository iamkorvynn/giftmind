import 'package:material_ui/material_ui.dart';

import '../models/gift_idea.dart';
import '../models/gift_status.dart';
import '../models/occasion.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/currency_utils.dart';
import '../utils/date_time_utils.dart';
import '../utils/validators.dart';

/// Add or edit a gift idea using a SingleChildScrollView + Column form.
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
    final personOccasions = widget.controller.occasionsForPerson(widget.personId);
    final validOccasionIds = personOccasions.map((o) => o.id).toSet();
    final safeOccasionId =
        (_occasionId != null && validOccasionIds.contains(_occasionId))
            ? _occasionId
            : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit Gift Idea' : 'Add Gift Idea'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                key: const ValueKey('gift_title_field'),
                controller: _titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Gift title *',
                  hintText: 'e.g. Pour-over Coffee Kettle',
                  prefixIcon: Icon(Icons.card_giftcard_outlined),
                ),
                validator: (v) =>
                    Validators.requiredText(v, fieldName: 'Gift title'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('gift_price_field'),
                controller: _priceController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Estimated price ($currency)',
                  hintText: 'Leave blank for no price',
                  prefixIcon: const Icon(Icons.payments_outlined),
                ),
                validator: (v) =>
                    Validators.optionalNonNegativeAmount(v, fieldName: 'Price'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const ValueKey('gift_store_field'),
                controller: _storeController,
                decoration: const InputDecoration(
                  labelText: 'Store or link (optional)',
                  hintText: 'e.g. Local Bookstore or https://...',
                  prefixIcon: Icon(Icons.storefront_outlined),
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<int?>(
                key: const ValueKey('gift_occasion_dropdown'),
                initialValue: safeOccasionId,
                decoration: const InputDecoration(
                  labelText: 'Occasion (optional)',
                  prefixIcon: Icon(Icons.event_outlined),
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
              Text(
                'Status',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<GiftStatus>(
                segments: [
                  for (final st in GiftStatus.values)
                    ButtonSegment<GiftStatus>(
                      value: st,
                      label: Text(st.label),
                    ),
                ],
                selected: {_status},
                onSelectionChanged: (selection) {
                  setState(() => _status = selection.first);
                },
              ),
              if (_status == GiftStatus.given) ...[
                const SizedBox(height: 16),
                InkWell(
                  key: const ValueKey('gift_given_date_picker'),
                  borderRadius: BorderRadius.circular(12),
                  onTap: _pickGivenDate,
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Date given',
                      prefixIcon: Icon(Icons.event_available_outlined),
                      suffixIcon: Icon(Icons.calendar_today_outlined),
                    ),
                    child: Text(DateTimeUtils.formatFullDate(_givenDate)),
                  ),
                ),
              ],
              const SizedBox(height: 16),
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
                icon: const Icon(Icons.check),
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
