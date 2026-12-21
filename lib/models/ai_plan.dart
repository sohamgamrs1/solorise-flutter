/// One line of a suggested workout: what to do, how many sets, how many reps.
class AiMove {
  const AiMove({
    required this.name,
    required this.sets,
    required this.reps,
    this.seconds = 40,
    this.rest = 30,
  });

  final String name;
  final int sets;
  final String reps;
  final int seconds;
  final int rest;

  Map<String, dynamic> toJson() => {
        'name': name,
        'sets': sets,
        'reps': reps,
        'seconds': seconds,
        'rest': rest,
      };

  factory AiMove.fromJson(Map<String, dynamic> json) => AiMove(
        name: json['name'] as String? ?? '',
        sets: (json['sets'] as num?)?.toInt() ?? 3,
        reps: json['reps'] as String? ?? '10',
        seconds: (json['seconds'] as num?)?.toInt() ?? 40,
        rest: (json['rest'] as num?)?.toInt() ?? 30,
      );
}
