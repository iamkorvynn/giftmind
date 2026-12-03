import 'package:material_ui/material_ui.dart';

import '../models/person.dart';
import '../state/app_controller.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/person_card.dart';
import 'person_detail_screen.dart';
import 'person_form_screen.dart';

/// Searchable and relationship-filterable directory of tracked people.
class PeopleListScreen extends StatelessWidget {
  const PeopleListScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  Future<void> _openAddPerson(BuildContext context) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => PersonFormScreen(controller: controller),
      ),
    );
  }

  Future<void> _openPersonDetail(BuildContext context, Person person) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PersonDetailScreen(
          controller: controller,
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
      await controller.deletePerson(person.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final people = controller.filteredPeople;
        final relationships = controller.availableRelationships;
        final selectedRel = controller.peopleRelationshipFilter;
        final currency = controller.settings.currencySymbol;

        return Scaffold(
          appBar: AppBar(
            title: const Text('People'),
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const ValueKey('add_person_fab'),
            heroTag: 'people_add_person_fab',
            onPressed: () => _openAddPerson(context),
            icon: const Icon(Icons.person_add_alt_1),
            label: const Text('Add Person'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  key: const ValueKey('people_search_field'),
                  decoration: const InputDecoration(
                    hintText: 'Search people by name...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: controller.setPeopleSearchQuery,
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
                          controller.setPeopleRelationshipFilter(null),
                    ),
                    const SizedBox(width: 8),
                    for (final rel in relationships) ...[
                      FilterChip(
                        label: Text(rel),
                        selected: selectedRel?.toLowerCase() == rel.toLowerCase(),
                        onSelected: (_) => controller.setPeopleRelationshipFilter(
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
              Expanded(
                child: people.isEmpty
                    ? ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          EmptyStateCard(
                            icon: Icons.people_outline,
                            title: controller.people.isEmpty
                                ? 'No people added yet'
                                : 'No people match your filter',
                            subtitle: controller.people.isEmpty
                                ? 'Add friends, family, or colleagues to track birthdays and gift ideas.'
                                : 'Try another name or clear the relationship filter.',
                            actionLabel: controller.people.isEmpty
                                ? 'Add First Person'
                                : null,
                            onAction: controller.people.isEmpty
                                ? () => _openAddPerson(context)
                                : null,
                          ),
                        ],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                        itemCount: people.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final person = people[index];
                          return PersonCard(
                            person: person,
                            budgetSummary: controller.budgetForPerson(person),
                            currencySymbol: currency,
                            nextBirthday:
                                controller.nextBirthdayForPerson(person.id!),
                            onTap: () => _openPersonDetail(context, person),
                            onDelete: () => _confirmDelete(context, person),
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
