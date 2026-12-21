/// One movement in a session.
class Move {
  const Move({required this.name, required this.reps, this.seconds = 40, this.rest = 20});

  final String name;
  final String reps;
  final int seconds;
  final int rest;

  Map<String, dynamic> toJson() => {'name': name, 'reps': reps, 'seconds': seconds, 'rest': rest};

  factory Move.fromJson(Map<String, dynamic> json) => Move(
        name: json['name'] as String? ?? '',
        reps: json['reps'] as String? ?? '',
        seconds: (json['seconds'] as num?)?.toInt() ?? 40,
        rest: (json['rest'] as num?)?.toInt() ?? 20,
      );
}

/// One day of a plan.
class PlanDay {
  const PlanDay({required this.title, required this.moves});

  final String title;
  final List<Move> moves;

  int get minutes => (moves.fold<int>(0, (sum, move) => sum + move.seconds + move.rest) / 60).ceil();
}

/// A road of training days.
class Plan {
  const Plan({
    required this.id,
    required this.name,
    required this.rank,
    required this.days,
    required this.line,
    this.image,
  });

  final String id;
  final String name;
  final String rank;
  final List<PlanDay> days;
  final String line;

  /// The cover that sits on the plan card.
  final String? image;
}

/// What has been finished, by plan.
class PlanProgress {
  const PlanProgress({required this.done, required this.lastDay});

  final int done;
  final String lastDay;

  Map<String, dynamic> toJson() => {'done': done, 'lastDay': lastDay};

  factory PlanProgress.fromJson(Map<String, dynamic> json) => PlanProgress(
        done: (json['done'] as num?)?.toInt() ?? 0,
        lastDay: json['lastDay'] as String? ?? '',
      );
}


/// One finished session, for the history list.
class WorkoutEntry {
  const WorkoutEntry({
    required this.planId,
    required this.name,
    required this.dayIndex,
    required this.minutes,
    required this.dayKey,
  });

  final String planId;
  final String name;
  final int dayIndex;
  final int minutes;
  final String dayKey;

  Map<String, dynamic> toJson() => {
        'planId': planId,
        'name': name,
        'dayIndex': dayIndex,
        'minutes': minutes,
        'dayKey': dayKey,
      };

  factory WorkoutEntry.fromJson(Map<String, dynamic> json) => WorkoutEntry(
        planId: json['planId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        dayIndex: (json['dayIndex'] as num?)?.toInt() ?? 0,
        minutes: (json['minutes'] as num?)?.toInt() ?? 0,
        dayKey: json['dayKey'] as String? ?? '',
      );
}
