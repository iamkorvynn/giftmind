import 'package:material_ui/material_ui.dart';

import '../models/gift_status.dart';
import '../state/app_controller.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/gift_idea_card.dart';
import '../widgets/person_card.dart';
import '../widgets/section_header.dart';
import 'gift_idea_form_screen.dart';
import 'person_detail_screen.dart';

/// Unified search screen across people and gift ideas with status filtering.
class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  String _query = '';
  GiftStatus? _statusFilter;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final q = _query.trim().toLowerCase();
        final matchingPeople = q.isEmpty
            ? widget.controller.people
            : widget.controller.people
                .where(
                  (p) =>
                      p.name.toLowerCase().contains(q) ||
                      p.relationship.toLowerCase().contains(q),
                )
                .toList();

        final matchingGifts = widget.controller.searchAllGifts(
          _query,
          statusFilter: _statusFilter,
        );
        final currency = widget.controller.settings.currencySymbol;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Search'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  key: const ValueKey('global_search_field'),
                  autofocus: true,
                  decoration: const InputDecoration(
                    hintText: 'Search people or gift ideas...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All gifts'),
                      selected: _statusFilter == null,
                      onSelected: (_) => setState(() => _statusFilter = null),
                    ),
                    const SizedBox(width: 8),
                    for (final status in GiftStatus.values) ...[
                      FilterChip(
                        label: Text(status.label),
                        selected: _statusFilter == status,
                        onSelected: (_) => setState(
                          () => _statusFilter =
                              _statusFilter == status ? null : status,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (matchingPeople.isEmpty && matchingGifts.isEmpty)
                      const EmptyStateCard(
                        icon: Icons.search_off_outlined,
                        title: 'No results found',
                        subtitle:
                            'Try another name, gift title, store, or status filter.',
                      )
                    else ...[
                      if (matchingPeople.isNotEmpty) ...[
                        SectionHeader(
                          title: 'People (${matchingPeople.length})',
                        ),
                        const SizedBox(height: 8),
                        for (final person in matchingPeople) ...[
                          PersonCard(
                            person: person,
                            budgetSummary:
                                widget.controller.budgetForPerson(person),
                            currencySymbol: currency,
                            nextBirthday: widget.controller
                                .nextBirthdayForPerson(person.id!),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => PersonDetailScreen(
                                    controller: widget.controller,
                                    personId: person.id!,
                                  ),
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 12),
                      ],
                      if (matchingGifts.isNotEmpty) ...[
                        SectionHeader(
                          title: 'Gift Ideas (${matchingGifts.length})',
                        ),
                        const SizedBox(height: 8),
                        for (final gift in matchingGifts) ...[
                          GiftIdeaCard(
                            gift: gift,
                            currencySymbol: currency,
                            personName: widget.controller
                                .personById(gift.personId)
                                ?.name,
                            occasionTitle: widget.controller
                                .occasionById(gift.occasionId)
                                ?.title,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute<bool>(
                                  builder: (_) => GiftIdeaFormScreen(
                                    controller: widget.controller,
                                    personId: gift.personId,
                                    existingGift: gift,
                                  ),
                                ),
                              );
                            },
                            onAdvanceStatus: () =>
                                widget.controller.advanceGiftStatus(gift),
                          ),
                          const SizedBox(height: 8),
                        ],
                      ],
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
