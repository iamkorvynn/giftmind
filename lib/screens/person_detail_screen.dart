import 'package:material_ui/material_ui.dart';

import '../models/gift_idea.dart';
import '../models/gift_status.dart';
import '../models/occasion.dart';
import '../models/person.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/date_time_utils.dart';
import '../widgets/budget_progress_card.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/gift_idea_card.dart';
import '../widgets/relationship_chip.dart';
import '../widgets/section_header.dart';
import 'gift_idea_form_screen.dart';
import 'occasion_form_screen.dart';
import 'person_form_screen.dart';

/// Displays a person's profile, birthday countdown, person & occasion budgets,
/// occasions list, and searchable/filterable gift ideas.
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
      MaterialPageRoute<bool>(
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
      MaterialPageRoute<bool>(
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
      MaterialPageRoute<bool>(
        builder: (_) => OccasionFormScreen(
          controller: widget.controller,
          initialPersonId: widget.personId,
          existingOccasion: existing,
        ),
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

        return Scaffold(
          appBar: AppBar(
            title: Text(person.name),
            actions: [
              IconButton(
                tooltip: 'Edit person',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () => _editPerson(person),
              ),
              IconButton(
                tooltip: 'Delete person',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _deletePerson(person),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'person_detail_add_gift_fab',
            onPressed: () => _openGiftForm(),
            icon: const Icon(Icons.add),
            label: const Text('Add Gift Idea'),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 88),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.primaryContainer,
                        child: Text(
                          person.initials,
                          style: const TextStyle(
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w800,
                            fontSize: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    person.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge
                                        ?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                ),
                                RelationshipChip(label: person.relationship),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Birthday: $birthDateText',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: AppColors.textSecondary),
                            ),
                            if (nextBday != null) ...[
                              const SizedBox(height: 2),
                              Text(
                                '${nextBday.countdownLabel}${nextBday.turningAge != null && nextBday.turningAge! > 0 ? ' • Turning ${nextBday.turningAge}' : ''}',
                                style: const TextStyle(
                                  color: AppColors.primaryDark,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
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
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notes',
                          style: Theme.of(context)
                              .textTheme
                              .labelLarge
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 4),
                        Text(person.notes),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              BudgetProgressCard(
                title: 'Overall Budget for ${person.name}',
                summary: personBudget,
                currencySymbol: currency,
                onEditBudget: () => _editPerson(person),
              ),
              const SizedBox(height: 20),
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
              const SizedBox(height: 16),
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
                  prefixIcon: Icon(Icons.search),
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
                  icon: Icons.card_giftcard_outlined,
                  title: 'No matching gift ideas',
                  subtitle: _giftSearchQuery.isNotEmpty ||
                          _giftStatusFilter != null
                      ? 'Try clearing your search or status filter.'
                      : 'Tap "Add Gift Idea" to start planning gifts for ${person.name}.',
                  actionLabel: 'Add Gift Idea',
                  onAction: () => _openGiftForm(),
                )
              else
                for (final gift in filteredGifts) ...[
                  GiftIdeaCard(
                    gift: gift,
                    currencySymbol: currency,
                    occasionTitle:
                        widget.controller.occasionById(gift.occasionId)?.title,
                    onTap: () => _openGiftForm(existing: gift),
                    onAdvanceStatus: () =>
                        widget.controller.advanceGiftStatus(gift),
                    onDelete: () => _deleteGift(gift),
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: ListTile(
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
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: onEdit,
                ),
                if (onDelete != null)
                  IconButton(
                    tooltip: 'Delete occasion',
                    icon: const Icon(Icons.delete_outline, size: 20),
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
