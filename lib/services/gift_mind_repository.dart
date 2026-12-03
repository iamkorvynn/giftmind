import '../data/database_helper.dart';
import '../data/gift_idea_dao.dart';
import '../data/occasion_dao.dart';
import '../data/person_dao.dart';
import '../data/settings_dao.dart';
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
import '../utils/budget_calculator.dart';
import '../utils/date_time_utils.dart';
import '../utils/stats_calculator.dart';
import '../utils/upcoming_calculator.dart';
import 'notification_client.dart';
import 'reminder_service.dart';

/// Coordinates SQLite persistence, auto-birthday occasions, budgets, stats,
/// and local reminder scheduling.
class GiftMindRepository {
  GiftMindRepository({
    required DatabaseHelper dbHelper,
    required PersonDao personDao,
    required OccasionDao occasionDao,
    required GiftIdeaDao giftIdeaDao,
    required SettingsDao settingsDao,
    required ReminderService reminderService,
  })  : _dbHelper = dbHelper,
        _personDao = personDao,
        _occasionDao = occasionDao,
        _giftIdeaDao = giftIdeaDao,
        _settingsDao = settingsDao,
        _reminderService = reminderService;

  factory GiftMindRepository.create({
    DatabaseHelper? dbHelper,
    NotificationClient? notificationClient,
  }) {
    final helper = dbHelper ?? DatabaseHelper();
    return GiftMindRepository(
      dbHelper: helper,
      personDao: PersonDao(helper),
      occasionDao: OccasionDao(helper),
      giftIdeaDao: GiftIdeaDao(helper),
      settingsDao: SettingsDao(helper),
      reminderService: ReminderService(
        notificationClient ?? NoopNotificationClient(),
      ),
    );
  }

  final DatabaseHelper _dbHelper;
  final PersonDao _personDao;
  final OccasionDao _occasionDao;
  final GiftIdeaDao _giftIdeaDao;
  final SettingsDao _settingsDao;
  final ReminderService _reminderService;

  // ---------------------------------------------------------------------------
  // People
  // ---------------------------------------------------------------------------

  Future<Person> addPerson({
    required String name,
    required int birthdayMillis,
    required String relationship,
    String notes = '',
    double plannedBudget = 0.0,
    double birthdayOccasionBudget = 0.0,
    int? nowMillis,
  }) async {
    final timestamp = nowMillis ?? DateTimeUtils.nowUtcMillis();
    final safeBudget = plannedBudget < 0 ? 0.0 : plannedBudget;
    final safeOccBudget =
        birthdayOccasionBudget < 0 ? 0.0 : birthdayOccasionBudget;

    final db = await _dbHelper.database;
    final inserted = await db.transaction((txn) async {
      final person = await _personDao.insert(
        Person(
          name: name.trim(),
          birthdayMillis: birthdayMillis,
          relationship: RelationshipPreset.normalize(relationship),
          notes: notes.trim(),
          plannedBudget: safeBudget,
          createdAtMillis: timestamp,
        ),
        executor: txn,
      );

      await _occasionDao.insert(
        Occasion(
          personId: person.id,
          title: 'Birthday',
          type: OccasionType.birthday,
          dateMillis: birthdayMillis,
          plannedBudget: safeOccBudget,
          isAutoBirthday: true,
          createdAtMillis: timestamp,
        ),
        executor: txn,
      );

      return person;
    });

    await syncReminders();
    return inserted;
  }

  Future<void> updatePerson(Person person) async {
    if (person.id == null) {
      throw ArgumentError('Cannot update Person without an id');
    }
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await _personDao.update(person, executor: txn);
      final existingBday = await _occasionDao.getAutoBirthdayForPerson(
        person.id!,
        executor: txn,
      );
      if (existingBday != null) {
        await _occasionDao.update(
          existingBday.copyWith(dateMillis: person.birthdayMillis),
          executor: txn,
        );
      } else {
        await _occasionDao.insert(
          Occasion(
            personId: person.id,
            title: 'Birthday',
            type: OccasionType.birthday,
            dateMillis: person.birthdayMillis,
            isAutoBirthday: true,
            createdAtMillis: DateTimeUtils.nowUtcMillis(),
          ),
          executor: txn,
        );
      }
    });
    await syncReminders();
  }

  Future<void> deletePerson(int personId) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await _giftIdeaDao.deleteForPerson(personId, executor: txn);
      await _occasionDao.deleteForPerson(personId, executor: txn);
      await _personDao.delete(personId, executor: txn);
    });
    await syncReminders();
  }

  Future<List<Person>> getPeople({
    String? searchQuery,
    String? relationshipFilter,
  }) {
    return _personDao.getAll(
      searchQuery: searchQuery,
      relationshipFilter: relationshipFilter,
    );
  }

  Future<Person?> getPersonById(int id) => _personDao.getById(id);

  // ---------------------------------------------------------------------------
  // Gift Ideas
  // ---------------------------------------------------------------------------

  Future<GiftIdea> addGiftIdea({
    required int personId,
    int? occasionId,
    required String title,
    double estimatedPrice = 0.0,
    String storeOrLink = '',
    GiftStatus status = GiftStatus.idea,
    int? givenAtMillis,
    String notes = '',
    int? nowMillis,
  }) async {
    final timestamp = nowMillis ?? DateTimeUtils.nowUtcMillis();
    final safePrice = estimatedPrice < 0 ? 0.0 : estimatedPrice;
    final resolvedGivenAt =
        status == GiftStatus.given ? (givenAtMillis ?? timestamp) : null;

    return _giftIdeaDao.insert(
      GiftIdea(
        personId: personId,
        occasionId: occasionId,
        title: title.trim(),
        estimatedPrice: safePrice,
        storeOrLink: storeOrLink.trim(),
        status: status,
        givenAtMillis: resolvedGivenAt,
        notes: notes.trim(),
        createdAtMillis: timestamp,
      ),
    );
  }

  Future<void> updateGiftIdea(GiftIdea gift, {int? nowMillis}) async {
    final safePrice = gift.estimatedPrice < 0 ? 0.0 : gift.estimatedPrice;
    final resolvedGivenAt = gift.status == GiftStatus.given
        ? (gift.givenAtMillis ?? nowMillis ?? DateTimeUtils.nowUtcMillis())
        : null;
    await _giftIdeaDao.update(
      gift.copyWith(
        estimatedPrice: safePrice,
        givenAtMillis: resolvedGivenAt,
        clearGivenAt: gift.status != GiftStatus.given,
      ),
    );
  }

  Future<GiftIdea> advanceGiftStatus(GiftIdea gift, {int? nowMillis}) async {
    final advanced = gift.advanceStatus(nowMillis: nowMillis);
    if (advanced != gift) {
      await _giftIdeaDao.update(advanced);
    }
    return advanced;
  }

  Future<void> deleteGiftIdea(int giftId) async {
    await _giftIdeaDao.delete(giftId);
  }

  Future<List<GiftIdea>> getGiftIdeas({
    int? personId,
    int? occasionId,
    GiftStatus? statusFilter,
    String? searchQuery,
  }) {
    return _giftIdeaDao.getAll(
      personId: personId,
      occasionId: occasionId,
      statusFilter: statusFilter,
      searchQuery: searchQuery,
    );
  }

  // ---------------------------------------------------------------------------
  // Occasions
  // ---------------------------------------------------------------------------

  Future<Occasion> addOccasion({
    int? personId,
    required String title,
    required OccasionType type,
    required int dateMillis,
    double plannedBudget = 0.0,
    String notes = '',
    int? nowMillis,
  }) async {
    final inserted = await _occasionDao.insert(
      Occasion(
        personId: personId,
        title: title.trim(),
        type: type,
        dateMillis: dateMillis,
        plannedBudget: plannedBudget < 0 ? 0.0 : plannedBudget,
        isAutoBirthday: false,
        notes: notes.trim(),
        createdAtMillis: nowMillis ?? DateTimeUtils.nowUtcMillis(),
      ),
    );
    await syncReminders();
    return inserted;
  }

  Future<void> updateOccasion(Occasion occasion) async {
    await _occasionDao.update(
      occasion.copyWith(
        plannedBudget: occasion.plannedBudget < 0 ? 0.0 : occasion.plannedBudget,
      ),
    );
    await syncReminders();
  }

  Future<void> deleteOccasion(int occasionId) async {
    await _occasionDao.delete(occasionId);
    await syncReminders();
  }

  Future<List<Occasion>> getOccasions({
    OccasionType? typeFilter,
    int? personId,
  }) {
    if (personId != null) {
      return _occasionDao.getForPerson(personId);
    }
    return _occasionDao.getAll(typeFilter: typeFilter);
  }

  Future<List<UpcomingOccasionItem>> getUpcomingOccasions({
    OccasionType? typeFilter,
    DateTime? referenceLocal,
  }) async {
    final occasions = await _occasionDao.getAll(typeFilter: typeFilter);
    final people = await _personDao.getAll();
    return UpcomingCalculator.buildUpcoming(
      occasions: occasions,
      people: people,
      typeFilter: typeFilter,
      referenceLocal: referenceLocal,
    );
  }

  // ---------------------------------------------------------------------------
  // Budgets & Stats (always computed fresh from SQLite)
  // ---------------------------------------------------------------------------

  Future<BudgetSummary> getPersonBudgetSummary(int personId) async {
    final person = await _personDao.getById(personId);
    if (person == null) return BudgetSummary.empty;
    final gifts = await _giftIdeaDao.getAll(personId: personId);
    return BudgetCalculator.forPerson(person, gifts);
  }

  Future<BudgetSummary> getOccasionBudgetSummary(int occasionId) async {
    final occasion = await _occasionDao.getById(occasionId);
    if (occasion == null) return BudgetSummary.empty;
    final gifts = await _giftIdeaDao.getAll(occasionId: occasionId);
    return BudgetCalculator.forOccasion(occasion, gifts);
  }

  Future<GiftStats> getStats({DateTime? referenceLocal}) async {
    final people = await _personDao.getAll();
    final occasions = await _occasionDao.getAll();
    final gifts = await _giftIdeaDao.getAll();
    return StatsCalculator.calculate(
      people: people,
      occasions: occasions,
      gifts: gifts,
      referenceLocal: referenceLocal,
    );
  }

  // ---------------------------------------------------------------------------
  // Settings & Lifecycle
  // ---------------------------------------------------------------------------

  Future<AppSettings> getSettings() => _settingsDao.load();

  Future<void> saveSettings(AppSettings settings) async {
    await _settingsDao.save(settings);
    await syncReminders();
  }

  Future<bool> requestNotificationPermissions() =>
      _reminderService.requestPermissions();

  Future<void> syncReminders({DateTime? nowOverride}) async {
    final settings = await _settingsDao.load();
    final occasions = await _occasionDao.getAll();
    final people = await _personDao.getAll();
    await _reminderService.syncReminders(
      settings: settings,
      occasions: occasions,
      people: people,
      nowOverride: nowOverride,
    );
  }

  Future<void> clearAllData() async {
    await _dbHelper.clearAllUserData();
    await _reminderService.cancelAll();
  }
}
