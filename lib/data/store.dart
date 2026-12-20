import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/gate.dart';
import '../models/quest.dart';

/// Everything the app knows, in one place, saved as it changes.
///
/// One [ChangeNotifier] for the whole record keeps rebuilds cheap: a screen
/// listens only to what it draws.
class Store extends ChangeNotifier {
  Store._(this._prefs);

  static const _keyProfile = 'solorise-profile';
  static const _keyQuests = 'solorise-quests';
  static const _keyStats = 'solorise-stats';
  static const _keyGates = 'solorise-gates';

  final SharedPreferences _prefs;

  String name = '';
  String avatar = '01';
  int age = 21;
  int heightCm = 172;
  int weightKg = 70;
  String experience = 'Beginner';
  int daysPerWeek = 3;
  String focus = 'Full body';
  String gender = 'Male';
  String motivation = 'Health and energy';
  String goal = 'Keep fit';
  bool planReady = false;
  int freezers = 1;
  int penalties = 0;
  int level = 1;
  int xp = 0;
  int streak = 0;
  /// yyyy-mm-dd of the last day the quests were all kept.
  String lastActiveDay = '';
  /// The streak that was running when it broke, for the fresh-start screen.
  int previousStreak = 0;
  /// yyyy-mm-dd the fresh-start screen was last shown.
  String freshStartSeen = '';
  int longest = 0;
  int days = 0;
  int gates = 0;
  int questsTotal = 0;
  List<Quest> quests = const [];
  List<Gate> gatesList = const [];

  bool get ready => name.isNotEmpty;
  int get cleared => quests.where((q) => q.cleared).length;
  int get total => quests.length;
  double get dayProgress => total == 0 ? 0 : cleared / total;

  static Future<Store> open() async {
    final prefs = await SharedPreferences.getInstance();
    final store = Store._(prefs);
    store._load();
    return store;
  }

  void _load() {
    name = _prefs.getString(_keyProfile) ?? '';
    avatar = _prefs.getString('solorise-avatar') ?? '01';
    age = _prefs.getInt('solorise-age') ?? 21;
    heightCm = _prefs.getInt('solorise-height') ?? 172;
    weightKg = _prefs.getInt('solorise-weight') ?? 70;
    experience = _prefs.getString('solorise-experience') ?? 'Beginner';
    daysPerWeek = _prefs.getInt('solorise-days') ?? 3;
    focus = _prefs.getString('solorise-focus') ?? 'Full body';
    gender = _prefs.getString('solorise-gender') ?? 'Male';
    motivation = _prefs.getString('solorise-motivation') ?? 'Health and energy';
    goal = _prefs.getString('solorise-goal') ?? 'Keep fit';
    planReady = _prefs.getBool('solorise-plan-ready') ?? false;
    freezers = _prefs.getInt('solorise-freezers') ?? 1;
    penalties = _prefs.getInt('solorise-penalties') ?? 0;

    final rawQuests = _prefs.getString(_keyQuests);
    if (rawQuests == null || rawQuests.isEmpty) {
      quests = List<Quest>.from(starterQuests);
    } else {
      try {
        final list = jsonDecode(rawQuests) as List<dynamic>;
        quests = list
            .map((item) => Quest.fromJson(item as Map<String, dynamic>))
            .where((quest) => quest.title.trim().isNotEmpty)
            .toList(growable: false);
      } catch (_) {
        quests = List<Quest>.from(starterQuests);
      }
    }

    final rawGates = _prefs.getString(_keyGates);
    if (rawGates != null && rawGates.isNotEmpty) {
      try {
        final list = jsonDecode(rawGates) as List<dynamic>;
        gatesList = list
            .map((item) => Gate.fromJson(item as Map<String, dynamic>))
            .toList(growable: false);
      } catch (_) {
        gatesList = const [];
      }
    } else {
      gatesList = const [];
    }

    final rawStats = _prefs.getString(_keyStats);
    if (rawStats != null && rawStats.isNotEmpty) {
      try {
        final map = jsonDecode(rawStats) as Map<String, dynamic>;
        level = (map['level'] as num?)?.toInt() ?? 1;
        xp = (map['xp'] as num?)?.toInt() ?? 0;
        streak = (map['streak'] as num?)?.toInt() ?? 0;
        lastActiveDay = map['lastActiveDay'] as String? ?? '';
        previousStreak = (map['previousStreak'] as num?)?.toInt() ?? 0;
        freshStartSeen = map['freshStartSeen'] as String? ?? '';
        longest = (map['longest'] as num?)?.toInt() ?? 0;
        days = (map['days'] as num?)?.toInt() ?? 0;
        gates = (map['gates'] as num?)?.toInt() ?? 0;
        questsTotal = (map['quests'] as num?)?.toInt() ?? 0;
      } catch (_) {
        // a broken record is not a reason to lose the day
      }
    }
  }

  Future<void> saveName(String value) async {
    name = value.trim();
    await _prefs.setString(_keyProfile, name);
    notifyListeners();
  }

  Future<void> saveBody({
    required int age,
    required int heightCm,
    required int weightKg,
    required String experience,
    required int daysPerWeek,
    required String focus,
  }) async {
    this.age = age;
    this.heightCm = heightCm;
    this.weightKg = weightKg;
    this.experience = experience;
    this.daysPerWeek = daysPerWeek;
    this.focus = focus;
    notifyListeners();
    await _prefs.setInt('solorise-age', age);
    await _prefs.setInt('solorise-height', heightCm);
    await _prefs.setInt('solorise-weight', weightKg);
    await _prefs.setString('solorise-experience', experience);
    await _prefs.setInt('solorise-days', daysPerWeek);
    await _prefs.setString('solorise-focus', focus);
  }

  Future<void> saveProfileAnswers({
    required String gender,
    required String motivation,
  }) async {
    this.gender = gender;
    this.motivation = motivation;
    notifyListeners();
    await _prefs.setString('solorise-gender', gender);
    await _prefs.setString('solorise-motivation', motivation);
  }

  Future<void> makePlan({
    required String experience,
    required int daysPerWeek,
    required String focus,
    required int age,
    required int heightCm,
    required int weightKg,
    required String goal,
  }) async {
    this.experience = experience;
    this.daysPerWeek = daysPerWeek;
    this.focus = focus;
    this.age = age;
    this.heightCm = heightCm;
    this.weightKg = weightKg;
    this.goal = goal;
    planReady = true;
    notifyListeners();
    await _prefs.setInt('solorise-age', age);
    await _prefs.setInt('solorise-height', heightCm);
    await _prefs.setInt('solorise-weight', weightKg);
    await _prefs.setString('solorise-goal', goal);
    await _prefs.setString('solorise-experience', experience);
    await _prefs.setInt('solorise-days', daysPerWeek);
    await _prefs.setString('solorise-focus', focus);
    await _prefs.setBool('solorise-plan-ready', true);
  }

  Future<void> saveAvatar(String value) async {
    avatar = value;
    await _prefs.setString('solorise-avatar', value);
    notifyListeners();
  }

  Future<void> toggle(String id) async {
    quests = quests
        .map((quest) => quest.id == id ? quest.copyWith(cleared: !quest.cleared) : quest)
        .toList(growable: false);

    final done = quests.firstWhere((quest) => quest.id == id);
    if (done.cleared) {
      questsTotal += 1;
      xp += done.xp;
      while (xp >= 1000) {
        xp -= 1000;
        level += 1;
      }
      if (cleared == total) {
        final today = _todayKey();
        if (lastActiveDay != today) {
          streak += 1;
          lastActiveDay = today;
          if (streak > longest) longest = streak;
          days += 1;
        }
      }
    } else {
      xp = (xp - done.xp).clamp(0, 100000);
    }

    notifyListeners();
    await _persist();
  }

  Future<void> addQuest(
    String title,
    String difficulty,
    int target, {
    String description = '',
    String category = 'Mind',
    String frequency = 'Every day',
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    quests = [
      ...quests,
      Quest(
        id: 'q-${DateTime.now().microsecondsSinceEpoch}',
        title: trimmed,
        description: description,
        category: category,
        frequency: frequency,
        difficulty: difficulty,
        target: target,
      ),
    ];
    notifyListeners();
    await _persist();
  }

  /// Drag a quest up or down on the home page.
  Future<void> reorderQuests(int oldIndex, int newIndex) async {
    if (newIndex > oldIndex) newIndex -= 1;
    final list = List<Quest>.from(quests);
    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);
    quests = list;
    notifyListeners();
    await _persist();
  }

  Future<void> updateQuest(
    String id, {
    String? title,
    String? difficulty,
    int? target,
    String? image,
    String? frequency,
    String? description,
  }) async {
    quests = quests.map((quest) {
      if (quest.id != id) return quest;
      return Quest(
        id: quest.id,
        title: title?.trim().isNotEmpty == true ? title!.trim() : quest.title,
        difficulty: difficulty ?? quest.difficulty,
        target: target ?? quest.target,
        cleared: quest.cleared,
        image: image ?? quest.image,
        frequency: frequency ?? quest.frequency,
        description: description ?? quest.description,
      );
    }).toList(growable: false);
    notifyListeners();
    await _persist();
  }

  Future<void> removeQuest(String id) async {
    quests = quests.where((quest) => quest.id != id).toList(growable: false);
    notifyListeners();
    await _persist();
  }

  static String _todayKey() {
    final now = DateTime.now();
    return '${now.year}-${now.month}-${now.day}';
  }

  static String _yesterdayKey() {
    final day = DateTime.now().subtract(const Duration(days: 1));
    return '${day.year}-${day.month}-${day.day}';
  }

  /// True when yesterday went by without the quests being kept, and the
  /// fresh-start screen has not been shown today yet.
  bool get needsFreshStart {
    if (lastActiveDay.isEmpty) return false;
    if (lastActiveDay == _todayKey()) return false;
    if (lastActiveDay == _yesterdayKey()) return false;
    return freshStartSeen != _todayKey();
  }

  /// A new day, a clean slate: the streak restarts at one and the showing-up
  /// bonus is paid once.
  Future<void> claimFreshStart() async {
    previousStreak = streak;
    streak = 1;
    lastActiveDay = _todayKey();
    freshStartSeen = _todayKey();
    xp += 10;
    while (xp >= 1000) {
      xp -= 1000;
      level += 1;
    }
    notifyListeners();
    await _persist();
  }

  /// A quest missed: a freezer saves the streak, otherwise the record takes a
  /// penalty. Freezers arrive as rewards, so they are worth keeping.
  Future<bool> missQuest(String id) async {
    final saved = freezers > 0;
    if (saved) {
      freezers -= 1;
      await _prefs.setInt('solorise-freezers', freezers);
    } else {
      penalties += 1;
      await _prefs.setInt('solorise-penalties', penalties);
      xp = (xp - 50).clamp(0, 1 << 30);
      await _persist();
    }
    notifyListeners();
    return saved;
  }

  /// Buying a freezer with XP. Returns false when the record cannot pay.
  Future<bool> buyFreezer({int cost = 250}) async {
    if (xp < cost) return false;
    xp -= cost;
    freezers += 1;
    await _prefs.setInt('solorise-freezers', freezers);
    await _persist();
    notifyListeners();
    return true;
  }

  bool canAfford(int cost) => xp >= cost;

  Future<void> addFreezer() async {
    freezers += 1;
    await _prefs.setInt('solorise-freezers', freezers);
    notifyListeners();
  }

  /// Taking up a road from Explore: it moves into My gates and its quests join
  /// the home page.
  Future<void> acceptDungeon(Gate gate) async {
    if (gatesList.any((item) => item.id == gate.id)) {
      gatesList = gatesList
          .map((item) => item.id == gate.id ? item.copyWith(accepted: true) : item)
          .toList(growable: false);
    } else {
      gatesList = [...gatesList, gate.copyWith(accepted: true)];
    }
    notifyListeners();
    await _persist();
    for (final task in gate.tasks) {
      await addQuest(task, gate.rank, 1);
    }
  }

  Future<void> addGate(
    String title,
    int days, {
    String line = '',
    String rank = 'D',
    String? image,
    List<String> tasks = const [],
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return;
    gatesList = [
      ...gatesList,
      Gate(
        id: 'g-${DateTime.now().microsecondsSinceEpoch}',
        title: trimmed,
        line: line,
        days: days,
        done: 0,
        rank: rank,
        image: image,
        tasks: tasks,
        accepted: true,
      ),
    ];
    notifyListeners();
    await _persist();
  }

  Future<void> tickGate(String id) async {
    gatesList = gatesList.map((gate) {
      if (gate.id != id) return gate;
      if (gate.done >= gate.days) return gate.copyWith(closed: true);
      return gate.copyWith(done: gate.done + 1);
    }).toList(growable: false);

    final gate = gatesList.firstWhere((item) => item.id == id);
    if (gate.closed) {
      gates += 1;
      xp += 500;
    }
    notifyListeners();
    await _persist();
  }

  Future<void> removeGate(String id) async {
    gatesList = gatesList.where((gate) => gate.id != id).toList(growable: false);
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    await _prefs.setString(_keyQuests, jsonEncode(quests.map((q) => q.toJson()).toList()));
    await _prefs.setString(_keyGates, jsonEncode(gatesList.map((g) => g.toJson()).toList()));
    await _prefs.setString(
      _keyStats,
      jsonEncode({
        'level': level,
        'xp': xp,
        'streak': streak,
        'lastActiveDay': lastActiveDay,
        'previousStreak': previousStreak,
        'freshStartSeen': freshStartSeen,
        'longest': longest,
        'days': days,
        'gates': gates,
        'quests': questsTotal,
      }),
    );
  }
}

/// Hands the store to every screen without a package.
class StoreScope extends InheritedNotifier<Store> {
  const StoreScope({
    super.key,
    required Store store,
    required Widget child,
  }) : super(notifier: store, child: child);

  static Store of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<StoreScope>();
    assert(scope?.notifier != null, 'StoreScope is missing above this widget');
    return scope!.notifier!;
  }
}
