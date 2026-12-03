import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';
import '../models/budget_summary.dart';
import '../models/gift_idea.dart';
import '../models/gift_stats.dart';
import '../models/gift_status.dart';
import '../models/occasion.dart';
import '../models/occasion_type.dart';
import '../models/person.dart';
import '../models/relationship_type.dart';
import '../models/upcoming_occasion_item.dart';
import '../services/gift_mind_repository.dart';
import '../utils/app_constants.dart';
import '../utils/budget_calculator.dart';
import '../utils/upcoming_calculator.dart';

/// Reactive application state controller backed by [GiftMindRepository].
class AppController extends ChangeNotifier {
  AppController({
    required this._repository,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final GiftMindRepository _repository;
  final DateTime Function() _clock;

  bool _isLoading = false;
  bool _initialized = false;
  List<Person> _people = const [];
  List<Occasion> _occasions = const [];
  List<GiftIdea> _gifts = const [];
  List<UpcomingOccasionItem> _upcomingOccasions = const [];
  GiftStats _stats = GiftStats.empty;
  AppSettings _settings = const AppSettings();

  String _peopleSearchQuery = '';
  String? _peopleRelationshipFilter;
  OccasionType? _upcomingTypeFilter;

  bool get isLoading => _isLoading;
  bool get initialized => _initialized;
  List<Person> get people => _people;
  List<Occasion> get occasions => _occasions;
  List<GiftIdea> get gifts => _gifts;
  List<UpcomingOccasionItem> get upcomingOccasions => _upcomingOccasions;
  GiftStats get stats => _stats;
  AppSettings get settings => _settings;

  String get peopleSearchQuery => _peopleSearchQuery;
  String? get peopleRelationshipFilter => _peopleRelationshipFilter;
  OccasionType? get upcomingTypeFilter => _upcomingTypeFilter;

  /// All relationship labels available for filtering (presets + custom labels).
  List<String> get availableRelationships {
    final labels = <String>{...RelationshipPreset.presetLabels};
    for (final person in _people) {
      if (person.relationship.trim().isNotEmpty) {
        labels.add(person.relationship);
      }
    }
    return labels.toList();
  }

  /// People filtered by current search query and relationship chip.
  List<Person> get filteredPeople {
    final query = _peopleSearchQuery.trim().toLowerCase();
    final rel = _peopleRelationshipFilter?.trim().toLowerCase();
    return _people.where((p) {
      if (query.isNotEmpty && !p.name.toLowerCase().contains(query)) {
        return false;
      }
      if (rel != null && rel.isNotEmpty && p.relationship.toLowerCase() != rel) {
        return false;
      }
      return true;
    }).toList();
  }

  /// Upcoming occasions filtered by [upcomingTypeFilter].
  List<UpcomingOccasionItem> get filteredUpcomingOccasions {
    final filter = _upcomingTypeFilter;
    if (filter == null) return _upcomingOccasions;
    return _upcomingOccasions
        .where((item) => item.occasion.type == filter)
        .toList();
  }

  List<UpcomingOccasionItem> get upcoming7Days => UpcomingCalculator.withinDays(
        filteredUpcomingOccasions,
        AppConstants.shortUpcomingWindowDays,
      );

  List<UpcomingOccasionItem> get upcoming30Days => UpcomingCalculator.withinDays(
        filteredUpcomingOccasions,
        AppConstants.mediumUpcomingWindowDays,
      );

  Person? personById(int? id) {
    if (id == null) return null;
    for (final person in _people) {
      if (person.id == id) return person;
    }
    return null;
  }

  Occasion? occasionById(int? id) {
    if (id == null) return null;
    for (final occ in _occasions) {
      if (occ.id == id) return occ;
    }
    return null;
  }

  List<Occasion> occasionsForPerson(int personId) {
    return _occasions.where((o) => o.personId == personId).toList();
  }

  List<GiftIdea> giftsForPerson(
    int personId, {
    String searchQuery = '',
    GiftStatus? statusFilter,
  }) {
    final q = searchQuery.trim().toLowerCase();
    return _gifts.where((g) {
      if (g.personId != personId) return false;
      if (statusFilter != null && g.status != statusFilter) return false;
      if (q.isNotEmpty) {
        final matches = g.title.toLowerCase().contains(q) ||
            g.storeOrLink.toLowerCase().contains(q) ||
            g.notes.toLowerCase().contains(q);
        if (!matches) return false;
      }
      return true;
    }).toList();
  }

  List<GiftIdea> searchAllGifts(String query, {GiftStatus? statusFilter}) {
    final q = query.trim().toLowerCase();
    return _gifts.where((g) {
      if (statusFilter != null && g.status != statusFilter) return false;
      if (q.isNotEmpty) {
        final person = personById(g.personId);
        final matches = g.title.toLowerCase().contains(q) ||
            g.storeOrLink.toLowerCase().contains(q) ||
            g.notes.toLowerCase().contains(q) ||
            (person != null && person.name.toLowerCase().contains(q));
        if (!matches) return false;
      }
      return true;
    }).toList();
  }

  BudgetSummary budgetForPerson(Person person) =>
      BudgetCalculator.forPerson(person, _gifts);

  BudgetSummary budgetForOccasion(Occasion occasion) =>
      BudgetCalculator.forOccasion(occasion, _gifts);

  /// Finds the upcoming item matching [person]'s auto-birthday, if present.
  UpcomingOccasionItem? nextBirthdayForPerson(int personId) {
    for (final item in _upcomingOccasions) {
      if (item.occasion.personId == personId && item.occasion.isAutoBirthday) {
        return item;
      }
    }
    return null;
  }

  Future<void> initialize() async {
    await refreshAll();
    _initialized = true;
    notifyListeners();
  }

  Future<void> refreshAll() async {
    _isLoading = true;
    notifyListeners();

    final now = _clock();
    final people = await _repository.getPeople();
    final occasions = await _repository.getOccasions();
    final gifts = await _repository.getGiftIdeas();
    final settings = await _repository.getSettings();
    final upcoming = await _repository.getUpcomingOccasions(referenceLocal: now);
    final stats = await _repository.getStats(referenceLocal: now);

    _people = people;
    _occasions = occasions;
    _gifts = gifts;
    _settings = settings;
    _upcomingOccasions = upcoming;
    _stats = stats;
    _isLoading = false;
    notifyListeners();
  }

  void setPeopleSearchQuery(String query) {
    _peopleSearchQuery = query;
    notifyListeners();
  }

  void setPeopleRelationshipFilter(String? relationship) {
    _peopleRelationshipFilter = relationship;
    notifyListeners();
  }

  void setUpcomingTypeFilter(OccasionType? type) {
    _upcomingTypeFilter = type;
    notifyListeners();
  }

  Future<Person> addPerson({
    required String name,
    required int birthdayMillis,
    required String relationship,
    String notes = '',
    double plannedBudget = 0.0,
    double birthdayOccasionBudget = 0.0,
  }) async {
    final created = await _repository.addPerson(
      name: name,
      birthdayMillis: birthdayMillis,
      relationship: relationship,
      notes: notes,
      plannedBudget: plannedBudget,
      birthdayOccasionBudget: birthdayOccasionBudget,
    );
    await refreshAll();
    return created;
  }

  Future<void> updatePerson(Person person) async {
    await _repository.updatePerson(person);
    await refreshAll();
  }

  Future<void> deletePerson(int personId) async {
    await _repository.deletePerson(personId);
    await refreshAll();
  }

  Future<GiftIdea> addGiftIdea({
    required int personId,
    int? occasionId,
    required String title,
    double estimatedPrice = 0.0,
    String storeOrLink = '',
    GiftStatus status = GiftStatus.idea,
    int? givenAtMillis,
    String notes = '',
  }) async {
    final created = await _repository.addGiftIdea(
      personId: personId,
      occasionId: occasionId,
      title: title,
      estimatedPrice: estimatedPrice,
      storeOrLink: storeOrLink,
      status: status,
      givenAtMillis: givenAtMillis,
      notes: notes,
    );
    await refreshAll();
    return created;
  }

  Future<void> updateGiftIdea(GiftIdea gift) async {
    await _repository.updateGiftIdea(gift);
    await refreshAll();
  }

  Future<void> advanceGiftStatus(GiftIdea gift) async {
    await _repository.advanceGiftStatus(gift);
    await refreshAll();
  }

  Future<void> deleteGiftIdea(int giftId) async {
    await _repository.deleteGiftIdea(giftId);
    await refreshAll();
  }

  Future<Occasion> addOccasion({
    int? personId,
    required String title,
    required OccasionType type,
    required int dateMillis,
    double plannedBudget = 0.0,
    String notes = '',
  }) async {
    final created = await _repository.addOccasion(
      personId: personId,
      title: title,
      type: type,
      dateMillis: dateMillis,
      plannedBudget: plannedBudget,
      notes: notes,
    );
    await refreshAll();
    return created;
  }

  Future<void> updateOccasion(Occasion occasion) async {
    await _repository.updateOccasion(occasion);
    await refreshAll();
  }

  Future<void> deleteOccasion(int occasionId) async {
    await _repository.deleteOccasion(occasionId);
    await refreshAll();
  }

  Future<void> updateSettings(AppSettings settings) async {
    await _repository.saveSettings(settings);
    await refreshAll();
  }

  Future<bool> requestNotificationPermissions() =>
      _repository.requestNotificationPermissions();

  Future<void> clearAllData() async {
    await _repository.clearAllData();
    _peopleSearchQuery = '';
    _peopleRelationshipFilter = null;
    _upcomingTypeFilter = null;
    await refreshAll();
  }
}
