import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/gift_idea.dart';
import '../models/gift_status.dart';
import '../models/occasion.dart';
import '../models/occasion_type.dart';
import '../models/person.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/date_time_utils.dart';
import '../widgets/app_motion.dart';
import '../widgets/budget_progress_card.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/gift_idea_card.dart';
import '../widgets/relationship_chip.dart';
import '../widgets/section_header.dart';
import 'gift_idea_form_screen.dart';
import 'occasion_form_screen.dart';
import 'person_form_screen.dart';

/// Displays a person's celebratory profile header, birthday countdown,
/// person & occasion budgets, occasions list, and interactive gift ideas.
class PersonDetailScreen extends StatefulWidget {
  const PersonDetailScreen({
    super.key,
    required this.controller,
    required this.personId,
  });

  final AppController controller;
  final int personId;

  @override
  State<PersonDetailScreen> createState() => _PersonDetailScreenState();
}

class _PersonDetailScreenState extends State<PersonDetailScreen> {
  String _giftSearchQuery = '';
  GiftStatus? _giftStatusFilter;

  Future<void> _editPerson(Person person) async {
    await Navigator.of(context).push(
      AppPageRoute<bool>(
        builder: (_) => PersonFormScreen(
          controller: widget.controller,
          existingPerson: person,
        ),
      ),
    );
  }

  Future<void> _deletePerson(Person person) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Delete ${person.name}?',
      message:
          'This will also delete all of ${person.name}\'s gift ideas and occasions.',
    );
    if (!confirmed || !mounted) return;
    await widget.controller.deletePerson(person.id!);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _openGiftForm({GiftIdea? existing, int? occasionId}) async {
    await Navigator.of(context).push(
      AppPageRoute<bool>(
        builder: (_) => GiftIdeaFormScreen(
          controller: widget.controller,
          personId: widget.personId,
          existingGift: existing,
          initialOccasionId: occasionId,
        ),
      ),
    );
  }

  Future<void> _openOccasionForm({Occasion? existing}) async {
    await Navigator.of(context).push(
      AppPageRoute<bool>(
        builder: (_) => OccasionFormScreen(
          controller: widget.controller,
          initialPersonId: widget.personId,
          existingOccasion: existing,
        ),
      ),
    );
  }

  Future<void> _selectGiftStatus(GiftIdea gift, GiftStatus target) async {
    if (gift.status == target) return;
    final givenAt = target == GiftStatus.given
        ? (gift.givenAtMillis ??
            DateTimeUtils.utcMillisFromLocalDate(
              DateTimeUtils.dateOnlyLocal(DateTime.now()),
            ))
        : null;
    await widget.controller.updateGiftIdea(
      gift.copyWith(
        status: target,
        givenAtMillis: givenAt,
        clearGivenAt: target != GiftStatus.given,
      ),
    );
  }

  Future<void> _deleteGift(GiftIdea gift) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Delete gift idea?',
      message: 'Remove "${gift.title}" from gift ideas?',
    );
    if (confirmed && gift.id != null) {
      await widget.controller.deleteGiftIdea(gift.id!);
    }
  }

  Future<void> _deleteOccasion(Occasion occasion) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Delete occasion?',
      message: 'Remove "${occasion.title}"?',
    );
    if (confirmed && occasion.id != null) {
      await widget.controller.deleteOccasion(occasion.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final person = widget.controller.personById(widget.personId);
        if (person == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Person')),
            body: const Center(child: Text('Person no longer exists.')),
          );
        }

        final currency = widget.controller.settings.currencySymbol;
        final personBudget = widget.controller.budgetForPerson(person);
        final nextBday = widget.controller.nextBirthdayForPerson(person.id!);
        final occasions = widget.controller.occasionsForPerson(person.id!);
        final filteredGifts = widget.controller.giftsForPerson(
          person.id!,
          searchQuery: _giftSearchQuery,
          statusFilter: _giftStatusFilter,
        );

        final birthDateText = DateTimeUtils.formatFullDateFromMillis(
          person.birthdayMillis,
        );
        final (avatarBg, avatarFg) = AppColors.avatarTintFor(person.name);
        final isDark = AppColors.isDark(context);
        final textPrimary = AppColors.adaptiveTextPrimary(context);
        final textSecondary = AppColors.adaptiveTextSecondary(context);

        return Scaffold(
          appBar: AppBar(
            title: Text(person.name),
            actions: [
              IconButton(
                tooltip: 'Edit person',
                icon: const Icon(PhosphorIconsRegular.pencilSimple),
                onPressed: () => _editPerson(person),
              ),
              IconButton(
                tooltip: 'Delete person',
                icon: const Icon(PhosphorIconsRegular.trash),
                onPressed: () => _deletePerson(person),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'person_detail_add_gift_fab',
            onPressed: () => _openGiftForm(),
            icon: const Icon(PhosphorIconsRegular.plus, size: 20),
            label: const Text('Add Gift Idea'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 108),
            children: [
              StaggeredEntrance(
                index: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: isDark
                          ? [
                              AppColors.darkSurface,
                              AppColors.darkPrimaryContainer
                                  .withValues(alpha: 0.45),
                            ]
                          : [
                              Colors.white,
                              AppColors.primaryContainer.withValues(alpha: 0.45),
                              AppColors.secondaryContainer
                                  .withValues(alpha: 0.35),
                            ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.adaptiveBorder(context)),
                  ),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: CelebratoryConfettiDots(
                          colors: [
                            AppColors.primary,
                            AppColors.secondary,
                            AppColors.tertiary,
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Hero(
                                  tag:
                                      'person_avatar_${person.id ?? person.name}',
                                  child: Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: avatarBg,
                                      border: Border.all(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.3),
                                        width: 2,
                                      ),
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      person.initials,
                                      style: TextStyle(
                                        color: avatarFg,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 22,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        person.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                              color: textPrimary,
                                            ),
                                      ),
                                      const SizedBox(height: 6),
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 4,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          RelationshipChip(
                                            label: person.relationship,
                                          ),
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              const Icon(
                                                PhosphorIconsFill.cake,
                                                size: 14,
                                                color: AppColors.primary,
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                birthDateText,
                                                style: Theme.of(context)
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: textSecondary,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            if (nextBday != null) ...[
                              const SizedBox(height: 14),
                              Divider(
                                height: 1,
                                color: AppColors.adaptiveBorder(context),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    nextBday.turningAge != null &&
                                            nextBday.turningAge! > 0
                                        ? 'Birthday Countdown • Turning ${nextBday.turningAge}'
                                        : 'Birthday Countdown',
                                    style: TextStyle(
                                      color: textSecondary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          PhosphorIconsFill.confetti,
                                          size: 13,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          nextBday.countdownLabel,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.w700,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (person.notes.isNotEmpty) ...[
                const SizedBox(height: 12),
                StaggeredEntrance(
                  index: 1,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                PhosphorIconsRegular.notePencil,
                                size: 16,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'Notes',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelLarge
                                    ?.copyWith(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            person.notes,
                            style: TextStyle(color: textSecondary, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              StaggeredEntrance(
                index: 2,
                child: BudgetProgressCard(
                  title: 'Overall Budget for ${person.name}',
                  summary: personBudget,
                  currencySymbol: currency,
                  onEditBudget: () => _editPerson(person),
                ),
              ),
              const SizedBox(height: 22),
              SectionHeader(
                title: 'Occasions & Budgets',
                actionLabel: 'Add Occasion',
                onAction: () => _openOccasionForm(),
              ),
              const SizedBox(height: 8),
              for (final occ in occasions) ...[
                _PersonOccasionCard(
                  occasion: occ,
                  controller: widget.controller,
                  currencySymbol: currency,
                  onEdit: () => _openOccasionForm(existing: occ),
                  onDelete:
                      occ.isAutoBirthday ? null : () => _deleteOccasion(occ),
                ),
                const SizedBox(height: 8),
              ],
              const SizedBox(height: 18),
              SectionHeader(
                title: 'Gift Ideas',
                subtitle:
                    '${personBudget.ideaCount} ideas • ${personBudget.boughtCount} bought • ${personBudget.givenCount} given',
              ),
              const SizedBox(height: 10),
              TextField(
                key: const ValueKey('person_gift_search_field'),
                decoration: const InputDecoration(
                  hintText: 'Search gift ideas, stores, notes...',
                  prefixIcon: Icon(
                    PhosphorIconsRegular.magnifyingGlass,
                    size: 20,
                  ),
                ),
                onChanged: (v) => setState(() => _giftSearchQuery = v),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: _giftStatusFilter == null,
                      onSelected: (_) =>
                          setState(() => _giftStatusFilter = null),
                    ),
                    const SizedBox(width: 8),
                    for (final status in GiftStatus.values) ...[
                      FilterChip(
                        label: Text(status.label),
                        selected: _giftStatusFilter == status,
                        onSelected: (_) => setState(
                          () => _giftStatusFilter =
                              _giftStatusFilter == status ? null : status,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (filteredGifts.isEmpty)
                EmptyStateCard(
                  icon: PhosphorIconsRegular.gift,
                  title: 'No matching gift ideas',
                  subtitle: _giftSearchQuery.isNotEmpty ||
                          _giftStatusFilter != null
                      ? 'Try clearing your search or status filter.'
                      : 'Tap "Add Gift Idea" to start planning gifts for ${person.name}.',
                  actionLabel: 'Add Gift Idea',
                  onAction: () => _openGiftForm(),
                )
              else
                for (var i = 0; i < filteredGifts.length; i++) ...[
                  StaggeredEntrance(
                    index: i,
                    child: GiftIdeaCard(
                      gift: filteredGifts[i],
                      currencySymbol: currency,
                      occasionTitle: widget.controller
                          .occasionById(filteredGifts[i].occasionId)
                          ?.title,
                      onTap: () => _openGiftForm(existing: filteredGifts[i]),
                      onSelectStatus: (status) =>
                          _selectGiftStatus(filteredGifts[i], status),
                      onAdvanceStatus: () =>
                          widget.controller.advanceGiftStatus(filteredGifts[i]),
                      onDelete: () => _deleteGift(filteredGifts[i]),
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
            ],
          ),
        );
      },
    );
  }
}

class _PersonOccasionCard extends StatelessWidget {
  const _PersonOccasionCard({
    required this.occasion,
    required this.controller,
    required this.currencySymbol,
    required this.onEdit,
    this.onDelete,
  });

  final Occasion occasion;
  final AppController controller;
  final String currencySymbol;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final summary = controller.budgetForOccasion(occasion);
    final dateText = DateTimeUtils.formatMonthDay(
      DateTimeUtils.localDateFromUtcMillis(occasion.dateMillis),
    );
    final (icon, iconColor, bg) = switch (occasion.type) {
      OccasionType.birthday => (
          PhosphorIconsFill.cake,
          AppColors.primaryDark,
          AppColors.primaryContainer,
        ),
      OccasionType.anniversary => (
          PhosphorIconsFill.heart,
          AppColors.secondary,
          AppColors.secondaryContainer,
        ),
      OccasionType.custom => (
          PhosphorIconsFill.confetti,
          AppColors.tertiary,
          AppColors.tertiaryContainer,
        ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: ListTile(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: bg,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 19, color: iconColor),
            ),
            title: Text(
              occasion.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text('${occasion.type.label} • $dateText'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Edit occasion',
                  icon: const Icon(PhosphorIconsRegular.pencilSimple, size: 19),
                  onPressed: onEdit,
                ),
                if (onDelete != null)
                  IconButton(
                    tooltip: 'Delete occasion',
                    icon: const Icon(PhosphorIconsRegular.trash, size: 19),
                    onPressed: onDelete,
                  ),
              ],
            ),
          ),
        ),
        if (summary.hasBudget || summary.spent > 0) ...[
          const SizedBox(height: 6),
          BudgetProgressCard(
            title: '${occasion.title} Budget',
            summary: summary,
            currencySymbol: currencySymbol,
            onEditBudget: onEdit,
          ),
        ],
      ],
    );
  }
}
