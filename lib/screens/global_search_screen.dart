import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/gift_idea.dart';
import '../models/gift_status.dart';
import '../state/app_controller.dart';
import '../theme/app_colors.dart';
import '../utils/date_time_utils.dart';
import '../widgets/app_motion.dart';
import '../widgets/empty_state_card.dart';
import '../widgets/gift_idea_card.dart';
import '../widgets/occasion_tile.dart';
import '../widgets/person_card.dart';
import '../widgets/section_header.dart';
import 'gift_idea_form_screen.dart';
import 'occasion_form_screen.dart';
import 'person_detail_screen.dart';

/// Unified search screen across people, gift ideas (with 3-step tracker),
/// and occasions, matching the Stitch Global Search design.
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
  final TextEditingController _searchController = TextEditingController();
  final List<String> _recentQueries = [];
  String _query = '';
  GiftStatus? _statusFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _recordRecentQuery(String value) {
    final trimmed = value.trim();
    if (trimmed.length < 2) return;
    setState(() {
      _recentQueries.removeWhere(
        (q) => q.toLowerCase() == trimmed.toLowerCase(),
      );
      _recentQueries.insert(0, trimmed);
      if (_recentQueries.length > 5) {
        _recentQueries.removeLast();
      }
    });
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

        final matchingOccasions = q.isEmpty
            ? widget.controller.upcomingOccasions
            : widget.controller.upcomingOccasions
                .where(
                  (item) =>
                      item.displayTitle.toLowerCase().contains(q) ||
                      item.occasion.type.label.toLowerCase().contains(q),
                )
                .toList();

        final currency = widget.controller.settings.currencySymbol;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Search'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                child: TextField(
                  key: const ValueKey('global_search_field'),
                  controller: _searchController,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search people, gifts, occasions...',
                    prefixIcon: const Icon(
                      PhosphorIconsRegular.magnifyingGlass,
                      size: 20,
                    ),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear search',
                            icon: const Icon(PhosphorIconsRegular.x, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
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
                  onSubmitted: _recordRecentQuery,
                  onChanged: (v) => setState(() => _query = v),
                ),
              ),
              if (_recentQueries.isNotEmpty && _query.isEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent searches',
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color:
                                      AppColors.adaptiveTextSecondary(context),
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                          TextButton(
                            onPressed: () =>
                                setState(() => _recentQueries.clear()),
                            child: const Text('Clear'),
                          ),
                        ],
                      ),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final recent in _recentQueries) ...[
                              ActionChip(
                                avatar: const Icon(
                                  PhosphorIconsRegular.clockCounterClockwise,
                                  size: 15,
                                ),
                                label: Text(recent),
                                onPressed: () {
                                  _searchController.text = recent;
                                  setState(() => _query = recent);
                                },
                              ),
                              const SizedBox(width: 8),
                            ],
                          ],
                        ),
                      ),
                    ],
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
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                  children: [
                    if (matchingPeople.isEmpty &&
                        matchingGifts.isEmpty &&
                        matchingOccasions.isEmpty)
                      const EmptyStateCard(
                        icon: PhosphorIconsRegular.magnifyingGlassMinus,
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
                        for (var i = 0; i < matchingPeople.length; i++) ...[
                          StaggeredEntrance(
                            index: i,
                            child: PersonCard(
                              person: matchingPeople[i],
                              budgetSummary: widget.controller
                                  .budgetForPerson(matchingPeople[i]),
                              currencySymbol: currency,
                              nextBirthday: widget.controller
                                  .nextBirthdayForPerson(matchingPeople[i].id!),
                              onTap: () {
                                Navigator.of(context).push(
                                  AppPageRoute<void>(
                                    builder: (_) => PersonDetailScreen(
                                      controller: widget.controller,
                                      personId: matchingPeople[i].id!,
                                    ),
                                  ),
                                );
                              },
                            ),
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
                        for (var i = 0; i < matchingGifts.length; i++) ...[
                          StaggeredEntrance(
                            index: i,
                            child: GiftIdeaCard(
                              gift: matchingGifts[i],
                              currencySymbol: currency,
                              personName: widget.controller
                                  .personById(matchingGifts[i].personId)
                                  ?.name,
                              occasionTitle: widget.controller
                                  .occasionById(matchingGifts[i].occasionId)
                                  ?.title,
                              onTap: () {
                                Navigator.of(context).push(
                                  AppPageRoute<bool>(
                                    builder: (_) => GiftIdeaFormScreen(
                                      controller: widget.controller,
                                      personId: matchingGifts[i].personId,
                                      existingGift: matchingGifts[i],
                                    ),
                                  ),
                                );
                              },
                              onSelectStatus: (status) =>
                                  _selectGiftStatus(matchingGifts[i], status),
                              onAdvanceStatus: () => widget.controller
                                  .advanceGiftStatus(matchingGifts[i]),
                            ),
                          ),
                          const SizedBox(height: 8),
                        ],
                        const SizedBox(height: 12),
                      ],
                      if (matchingOccasions.isNotEmpty) ...[
                        SectionHeader(
                          title: 'Occasions (${matchingOccasions.length})',
                        ),
                        const SizedBox(height: 8),
                        for (var i = 0;
                            i < matchingOccasions.length;
                            i++) ...[
                          StaggeredEntrance(
                            index: i,
                            child: OccasionTile(
                              item: matchingOccasions[i],
                              onTap: () {
                                final item = matchingOccasions[i];
                                if (item.person != null &&
                                    item.occasion.isAutoBirthday) {
                                  Navigator.of(context).push(
                                    AppPageRoute<void>(
                                      builder: (_) => PersonDetailScreen(
                                        controller: widget.controller,
                                        personId: item.person!.id!,
                                      ),
                                    ),
                                  );
                                } else {
                                  Navigator.of(context).push(
                                    AppPageRoute<bool>(
                                      builder: (_) => OccasionFormScreen(
                                        controller: widget.controller,
                                        existingOccasion: item.occasion,
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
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
