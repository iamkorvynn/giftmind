import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/person.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/app_motion.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/person_card.dart';
import 'person_detail_screen.dart';
import 'person_form_screen.dart';

enum _PeopleSortMode { upcoming, name }

/// Searchable, sortable, and relationship-filterable directory of tracked people.
class PeopleListScreen extends StatefulWidget {
  const PeopleListScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<PeopleListScreen> createState() => _PeopleListScreenState();
}

class _PeopleListScreenState extends State<PeopleListScreen> {
  _PeopleSortMode _sortMode = _PeopleSortMode.upcoming;

  Future<void> _openAddPerson(BuildContext context) async {
    await Navigator.of(context).push(
      AppPageRoute<bool>(
        builder: (_) => PersonFormScreen(controller: widget.controller),
      ),
    );
  }

  Future<void> _openPersonDetail(BuildContext context, Person person) async {
    await Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (_) => PersonDetailScreen(
          controller: widget.controller,
          personId: person.id!,
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, Person person) async {
    final confirmed = await showConfirmDeleteDialog(
      context,
      title: 'Delete ${person.name}?',
      message:
          'This removes ${person.name}, their gift ideas, and their occasions.',
    );
    if (confirmed && person.id != null) {
      await widget.controller.deletePerson(person.id!);
    }
  }

  List<Person> _sortedPeople(List<Person> input) {
    final list = List<Person>.from(input);
    if (_sortMode == _PeopleSortMode.name) {
      list.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return list;
    }
    list.sort((a, b) {
      final aDays = a.id != null
          ? (widget.controller.nextBirthdayForPerson(a.id!)?.daysUntil ?? 999)
          : 999;
      final bDays = b.id != null
          ? (widget.controller.nextBirthdayForPerson(b.id!)?.daysUntil ?? 999)
          : 999;
      final cmp = aDays.compareTo(bDays);
      if (cmp != 0) return cmp;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final people = _sortedPeople(widget.controller.filteredPeople);
        final relationships = widget.controller.availableRelationships;
        final selectedRel = widget.controller.peopleRelationshipFilter;
        final currency = widget.controller.settings.currencySymbol;
        final textSecondary = AppColors.adaptiveTextSecondary(context);

        return Scaffold(
          appBar: AppBar(
            title: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: AppColors.primaryContainer,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    PhosphorIconsFill.users,
                    color: AppColors.primary,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                const Text('People'),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const ValueKey('add_person_fab'),
            heroTag: 'people_add_person_fab',
            onPressed: () => _openAddPerson(context),
            icon: const Icon(PhosphorIconsRegular.userPlus, size: 20),
            label: const Text('Add Person'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  key: const ValueKey('people_search_field'),
                  decoration: InputDecoration(
                    hintText: 'Search people by name...',
                    prefixIcon: const Icon(
                      PhosphorIconsRegular.magnifyingGlass,
                      size: 20,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: BorderSide(
                        color: AppColors.adaptiveBorder(context),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(999),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.8,
                      ),
                    ),
                  ),
                  onChanged: widget.controller.setPeopleSearchQuery,
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All'),
                      selected: selectedRel == null,
                      onSelected: (_) =>
                          widget.controller.setPeopleRelationshipFilter(null),
                    ),
                    const SizedBox(width: 8),
                    for (final rel in relationships) ...[
                      FilterChip(
                        label: Text(rel),
                        selected:
                            selectedRel?.toLowerCase() == rel.toLowerCase(),
                        onSelected: (_) =>
                            widget.controller.setPeopleRelationshipFilter(
                          selectedRel?.toLowerCase() == rel.toLowerCase()
                              ? null
                              : rel,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 4),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    ActionChip(
                      key: const ValueKey('people_sort_chip'),
                      avatar: const Icon(
                        PhosphorIconsRegular.sortAscending,
                        size: 16,
                        color: AppColors.primary,
                      ),
                      label: Text(
                        _sortMode == _PeopleSortMode.upcoming
                            ? 'Sort: Upcoming'
                            : 'Sort: Name (A–Z)',
                      ),
                      onPressed: () {
                        setState(() {
                          _sortMode = _sortMode == _PeopleSortMode.upcoming
                              ? _PeopleSortMode.name
                              : _PeopleSortMode.upcoming;
                        });
                      },
                    ),
                    Text(
                      '${people.length} ${people.length == 1 ? 'person' : 'people'}',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: people.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          StaggeredEntrance(
                            child: EmptyStateCard(
                              icon: PhosphorIconsRegular.usersThree,
                              title: widget.controller.people.isEmpty
                                  ? 'No people added yet'
                                  : 'No people match your filter',
                              subtitle: widget.controller.people.isEmpty
                                  ? 'Add friends, family, or colleagues to track birthdays and gift ideas.'
                                  : 'Try another name or clear the relationship filter.',
                              actionLabel: widget.controller.people.isEmpty
                                  ? 'Add First Person'
                                  : null,
                              onAction: widget.controller.people.isEmpty
                                  ? () => _openAddPerson(context)
                                  : null,
                            ),
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 104),
                        itemCount: people.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final person = people[index];
                          return StaggeredEntrance(
                            index: index,
                            child: PersonCard(
                              person: person,
                              budgetSummary:
                                  widget.controller.budgetForPerson(person),
                              currencySymbol: currency,
                              nextBirthday: person.id != null
                                  ? widget.controller
                                      .nextBirthdayForPerson(person.id!)
                                  : null,
                              onTap: () => _openPersonDetail(context, person),
                              onDelete: () => _confirmDelete(context, person),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
