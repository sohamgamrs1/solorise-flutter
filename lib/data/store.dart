import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/ai_plan.dart';
import '../models/workout.dart';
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

  /// yyyy-mm-dd -> true when every quest that day was kept.
  Map<String, bool> dayLog = {};
  /// yyyy-mm-dd of the day the XP Rush was joined.
  String xpRushDay = '';
  /// Milestones already paid out (7, 30, 100).
  List<int> rewardsClaimed = [];
  /// Weekly mirror photographs.
  List<String> mirrorPhotos = [];
  /// The workout the plan page suggested, once it has been added.
  List<AiMove> aiPlan = [];
  /// A workout built by hand in the builder.
  List<AiMove> customPlan = [];
  /// The picture for your own workout, if you picked one.
  String? customPlanImage;
  /// How the quest list is shown and ordered (0 as entered, 1 most xp, 2 A-Z).
  int questSort = 0;
  int questShow = 0;
  bool notificationsOn = false;
  /// The weekly target and the day the week starts on.
  int weeklyGoal = 5;
  String firstDayOfWeek = 'Monday';
  /// The tracks you added for training, newest last.
  List<Map<String, String>> musicTracks = [];
  /// Exercises you made up, each with the area it trains.
  List<Map<String, String>> customExercises = [];
  /// Edited days, keyed 'planId:dayIndex'.
  Map<String, List<Move>> dayOverrides = {};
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
        final log = map['dayLog'];
        if (log is Map) {
          dayLog = log.map((key, value) => MapEntry(key.toString(), value == true));
        }
        xpRushDay = map['xpRushDay'] as String? ?? '';
        rewardsClaimed = (map['rewardsClaimed'] as List<dynamic>? ?? const [])
            .map((item) => (item as num).toInt())
            .toList();
        mirrorPhotos = (map['mirrorPhotos'] as List<dynamic>? ?? const [])
            .map((item) => item.toString())
            .toList();
        aiPlan = (map['aiPlan'] as List<dynamic>? ?? const [])
            .map((item) => AiMove.fromJson(item as Map<String, dynamic>))
            .toList();
        customPlan = (map['customPlan'] as List<dynamic>? ?? const [])
            .map((item) => AiMove.fromJson(item as Map<String, dynamic>))
            .toList();
        customPlanImage = map['customPlanImage'] as String?;
        questSort = (map['questSort'] as num?)?.toInt() ?? 0;
        questShow = (map['questShow'] as num?)?.toInt() ?? 0;
        notificationsOn = map['notificationsOn'] as bool? ?? false;
        final tracks = map['musicTracks'];
        if (tracks is List) {
          musicTracks = tracks
              .map((item) => Map<String, String>.from(item as Map))
              .toList(growable: false);
        }
        final mine = map['customExercises'];
        if (mine is List) {
          customExercises = mine
              .map((item) => Map<String, String>.from(item as Map))
              .toList(growable: false);
        }
        weeklyGoal = (map['weeklyGoal'] as num?)?.toInt() ?? 5;
        firstDayOfWeek = map['firstDayOfWeek'] as String? ?? 'Monday';
        final overrides = map['dayOverrides'];
        if (overrides is Map) {
          dayOverrides = overrides.map((key, value) => MapEntry(
                key.toString(),
                (value as List<dynamic>)
                    .map((item) => Move.fromJson(item as Map<String, dynamic>))
                    .toList(growable: false),
              ));
        }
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
        dayLog[today] = true;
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
    String gateId = '',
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
        gateId: gateId,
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

  Future<String> addGate(
    String title,
    int days, {
    String line = '',
    String rank = 'D',
    String? image,
    List<String> tasks = const [],
    int xp = 0,
  }) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty) return '';
    final id = 'g-${DateTime.now().microsecondsSinceEpoch}';
    gatesList = [
      ...gatesList,
      Gate(
        id: id,
        title: trimmed,
        line: line,
        days: days,
        done: 0,
        rank: rank,
        image: image,
        tasks: tasks,
        xp: xp,
        accepted: true,
      ),
    ];
    notifyListeners();
    await _persist();
    return id;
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

  Future<void> updateGate(
    String id, {
    String? title,
    int? days,
    String? line,
    String? rank,
    String? image,
    bool clearImage = false,
  }) async {
    gatesList = gatesList.map((gate) {
      if (gate.id != id) return gate;
      // every other field is carried over, so an edit never loses the road
      return Gate(
        id: gate.id,
        title: title != null && title.trim().isNotEmpty ? title.trim() : gate.title,
        line: line ?? gate.line,
        days: days != null && days > 0 ? days : gate.days,
        rank: rank ?? gate.rank,
        image: clearImage ? null : (image ?? gate.image),
        tasks: gate.tasks,
        done: gate.done,
        closed: gate.closed,
        category: gate.category,
        xp: gate.xp,
        benefits: gate.benefits,
        accepted: gate.accepted,
      );
    }).toList(growable: false);
    notifyListeners();
    await _persist();
  }

  Future<void> removeGate(String id) async {
    gatesList = gatesList.where((gate) => gate.id != id).toList(growable: false);
    notifyListeners();
    await _persist();
  }

  static String _weekKey() {
    final now = DateTime.now();
    final first = now.subtract(Duration(days: now.weekday - 1));
    return '${first.year}-${first.month}-${first.day}';
  }

  bool get xpRushJoined => xpRushDay == _weekKey();

  /// Joining the weekly rush pays fifty once.
  Future<void> joinXpRush() async {
    if (xpRushJoined) return;
    xpRushDay = _weekKey();
    xp += 50;
    while (xp >= 1000) {
      xp -= 1000;
      level += 1;
    }
    notifyListeners();
    await _persist();
  }

  /// Day 7, 30 and 100 hand out a reward, once each.
  int? get nextReward {
    for (final milestone in [7, 30, 100]) {
      if (streak >= milestone && !rewardsClaimed.contains(milestone)) return milestone;
    }
    return null;
  }

  Future<int?> claimReward() async {
    final milestone = nextReward;
    if (milestone == null) return null;
    rewardsClaimed = [...rewardsClaimed, milestone];
    final bonus = milestone * 10;
    xp += bonus;
    freezers += 1;
    while (xp >= 1000) {
      xp -= 1000;
      level += 1;
    }
    notifyListeners();
    await _persist();
    return bonus;
  }

  /// The days that were missed, newest first.
  List<String> get missedDays {
    if (dayLog.isEmpty) return const [];
    final today = DateTime.now();
    final missed = <String>[];
    for (var i = 1; i <= 30; i++) {
      final day = today.subtract(Duration(days: i));
      final key = '${day.year}-${day.month}-${day.day}';
      if (dayLog.containsKey(key) && dayLog[key] == false) missed.add(key);
    }
    return missed;
  }

  List<Move>? dayMoves(String planId, int dayIndex) => dayOverrides['$planId:$dayIndex'];

  Future<void> saveDayMoves(String planId, int dayIndex, List<Move> moves) async {
    dayOverrides = {...dayOverrides, '$planId:$dayIndex': moves};
    notifyListeners();
    await _persist();
  }

  Future<void> resetDay(String planId, int dayIndex) async {
    final next = Map<String, List<Move>>.from(dayOverrides);
    next.remove('$planId:$dayIndex');
    dayOverrides = next;
    notifyListeners();
    await _persist();
  }

  Future<void> saveWeeklyGoal({int? days, String? firstDay}) async {
    if (days != null) {
      weeklyGoal = days.clamp(1, 7);
      // one number, one truth: the plan reads the same value
      daysPerWeek = weeklyGoal;
    }
    if (firstDay != null) firstDayOfWeek = firstDay;
    notifyListeners();
    await _persist();
  }

  Future<void> setNotifications(bool value) async {
    notificationsOn = value;
    notifyListeners();
    await _persist();
  }

  Future<void> setQuestView({int? sort, int? show}) async {
    if (sort != null) questSort = sort;
    if (show != null) questShow = show;
    notifyListeners();
    await _persist();
  }

  Future<void> addMusicTrack(String path, String name) async {
    musicTracks = [...musicTracks, {'path': path, 'name': name}];
    notifyListeners();
    await _persist();
  }

  Future<void> removeMusicTrack(String path) async {
    musicTracks = musicTracks.where((item) => item['path'] != path).toList(growable: false);
    notifyListeners();
    await _persist();
  }

  Future<void> addCustomExercise(String name, String area) async {
    customExercises = [
      ...customExercises,
      {'name': name.trim(), 'area': area},
    ];
    notifyListeners();
    await _persist();
  }

  Future<void> removeCustomExercise(String name) async {
    customExercises = customExercises.where((item) => item['name'] != name).toList(growable: false);
    notifyListeners();
    await _persist();
  }

  Future<void> saveCustomPlanImage(String? path) async {
    customPlanImage = path;
    notifyListeners();
    await _persist();
  }

  Future<void> saveCustomPlan(List<AiMove> moves) async {
    customPlan = moves;
    notifyListeners();
    await _persist();
  }

  /// A new day starts with every quest open again. The record of yesterday
  /// stays in [dayLog]; only the ticks are cleared.
  Future<void> rollOverDay() async {
    final today = _todayKey();
    if (lastActiveDay == today) return;
    if (!quests.any((quest) => quest.cleared)) return;
    quests = quests
        .map((quest) => quest.copyWith(cleared: false))
        .toList(growable: false);
    notifyListeners();
    await _persist();
  }

  /// A gap of more than one day ends the streak, whatever the counters say.
  Future<void> reconcileStreak() async {
    if (lastActiveDay.isEmpty) return;
    final today = DateTime.now();
    final parts = lastActiveDay.split('-').map(int.parse).toList();
    final last = DateTime(parts[0], parts[1], parts[2]);
    final gap = DateTime(today.year, today.month, today.day).difference(last).inDays;
    if (gap > 1 && streak > 0) {
      previousStreak = streak;
      streak = 0;
      notifyListeners();
      await _persist();
    }
  }

  /// Any day between the last kept one and today that has no record is a miss.
  Future<void> sweepMissedDays() async {
    if (lastActiveDay.isEmpty) return;
    final today = DateTime.now();
    final parts = lastActiveDay.split('-').map(int.parse).toList();
    var cursor = DateTime(parts[0], parts[1], parts[2]).add(const Duration(days: 1));
    var changed = false;
    while (cursor.isBefore(DateTime(today.year, today.month, today.day))) {
      final key = '${cursor.year}-${cursor.month}-${cursor.day}';
      if (dayLog[key] != true) {
        dayLog[key] = false;
        changed = true;
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    if (changed) {
      notifyListeners();
      await _persist();
    }
  }

  Future<void> saveAiPlan(List<AiMove> moves) async {
    aiPlan = moves;
    notifyListeners();
    await _persist();
  }

  Future<void> clearAiPlan() async {
    aiPlan = [];
    notifyListeners();
    await _persist();
  }

  /// A finished session keeps the day, and the streak follows the calendar.
  Future<void> recordWorkoutDay() async {
    final today = _todayKey();
    if (lastActiveDay == today) return;
    streak += 1;
    lastActiveDay = today;
    if (streak > longest) longest = streak;
    dayLog[today] = true;
    notifyListeners();
    await _persist();
  }

  /// Copies the picked photo into the app's own folder, so clearing the
  /// gallery cache cannot take it away.
  Future<void> addMirrorPhoto(String path) async {
    var stored = path;
    try {
      final folder = await getApplicationDocumentsDirectory();
      final target = File('${folder.path}/mirror-${DateTime.now().millisecondsSinceEpoch}.jpg');
      await File(path).copy(target.path);
      stored = target.path;
    } catch (_) {
      // if the copy fails the picked path is kept, better than losing the entry
    }
    mirrorPhotos = [...mirrorPhotos, stored];
    notifyListeners();
    await _persist();
  }

  static const _seal = 'solorise-backup-v1';

  /// A light obfuscation: the JSON is XOR-ed with a fixed key and base64-ed,
  /// so the file cannot be read or edited in a text editor.
  static String _sealText(String text) {
    final bytes = utf8.encode(text);
    final key = utf8.encode(_seal);
    final out = List<int>.generate(bytes.length, (i) => bytes[i] ^ key[i % key.length]);
    return 'S1:${base64Encode(out)}';
  }

  static String _openText(String text) {
    if (!text.startsWith('S1:')) return text;
    final raw = base64Decode(text.substring(3));
    final key = utf8.encode(_seal);
    final out = List<int>.generate(raw.length, (i) => raw[i] ^ key[i % key.length]);
    return utf8.decode(out);
  }

  /// The whole record as a sealed backup file.
  String exportJson() => _sealText(jsonEncode({
        'name': name,
        'avatar': avatar,
        'age': age,
        'heightCm': heightCm,
        'weightKg': weightKg,
        'gender': gender,
        'goal': goal,
        'experience': experience,
        'daysPerWeek': daysPerWeek,
        'focus': focus,
        'motivation': motivation,
        'level': level,
        'xp': xp,
        'streak': streak,
        'longest': longest,
        'cleared': cleared,
        'penalties': penalties,
        'freezers': freezers,
        'quests': quests.map((quest) => quest.toJson()).toList(),
        'gates': gatesList.map((gate) => gate.toJson()).toList(),
        'dayLog': dayLog,
      }));

  /// A real backup is sealed and carries the record's own keys.
  static bool _looksLikeBackup(String text) {
    if (!text.startsWith('S1:')) return false;
    try {
      final opened = jsonDecode(_openText(text.trim())) as Map<String, dynamic>;
      const needed = ['name', 'level', 'streak', 'quests'];
      if (!needed.every(opened.containsKey)) return false;
      final quests = opened['quests'];
      if (quests is! List) return false;
      return opened.containsKey('dayLog');
    } catch (_) {
      return false;
    }
  }

  /// Reading a backup file back in. Returns false when the text is not one.
  Future<bool> importJson(String text) async {
    if (!_looksLikeBackup(text)) return false;
    try {
      final map = jsonDecode(_openText(text.trim())) as Map<String, dynamic>;
      name = map['name'] as String? ?? name;
      avatar = map['avatar'] as String? ?? avatar;
      age = (map['age'] as num?)?.toInt() ?? age;
      heightCm = (map['heightCm'] as num?)?.toInt() ?? heightCm;
      weightKg = (map['weightKg'] as num?)?.toInt() ?? weightKg;
      gender = map['gender'] as String? ?? gender;
      goal = map['goal'] as String? ?? goal;
      experience = map['experience'] as String? ?? experience;
      daysPerWeek = (map['daysPerWeek'] as num?)?.toInt() ?? daysPerWeek;
      focus = map['focus'] as String? ?? focus;
      motivation = map['motivation'] as String? ?? motivation;
      level = (map['level'] as num?)?.toInt() ?? level;
      xp = (map['xp'] as num?)?.toInt() ?? xp;
      streak = (map['streak'] as num?)?.toInt() ?? streak;
      longest = (map['longest'] as num?)?.toInt() ?? longest;
      penalties = (map['penalties'] as num?)?.toInt() ?? penalties;
      freezers = (map['freezers'] as num?)?.toInt() ?? freezers;
      final rawQuests = map['quests'];
      if (rawQuests is List) {
        quests = rawQuests
            .map((item) => Quest.fromJson(item as Map<String, dynamic>))
            .toList(growable: false);
      }
      final rawGates = map['gates'];
      if (rawGates is List) {
        gatesList = rawGates
            .map((item) => Gate.fromJson(item as Map<String, dynamic>))
            .toList(growable: false);
      }
      final log = map['dayLog'];
      if (log is Map) {
        dayLog = log.map((key, value) => MapEntry(key.toString(), value == true));
      }
      await saveName(name);
      await _persist();
      notifyListeners();
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _persist() async {
    await _prefs.setString(
      'solorise-widget',
      jsonEncode({
        'streak': streak,
        'level': level,
        'cleared': cleared,
        'total': total,
      }),
    );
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
        'dayLog': dayLog,
        'xpRushDay': xpRushDay,
        'rewardsClaimed': rewardsClaimed,
        'mirrorPhotos': mirrorPhotos,
        'aiPlan': aiPlan.map((move) => move.toJson()).toList(),
        'customPlan': customPlan.map((move) => move.toJson()).toList(),
        'customPlanImage': customPlanImage,
        'questSort': questSort,
        'questShow': questShow,
        'notificationsOn': notificationsOn,
        'musicTracks': musicTracks,
        'customExercises': customExercises,
        'weeklyGoal': weeklyGoal,
        'firstDayOfWeek': firstDayOfWeek,
        'dayOverrides': dayOverrides.map(
          (key, value) => MapEntry(key, value.map((move) => move.toJson()).toList()),
        ),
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
