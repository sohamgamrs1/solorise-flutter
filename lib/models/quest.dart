/// One thing on the list.
class Quest {
  const Quest({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.target,
    this.cleared = false,
  });

  final String id;
  final String title;
  final String difficulty; // E D C B A S
  final int target;
  final bool cleared;

  int get xp {
    switch (difficulty) {
      case 'S':
        return 400;
      case 'A':
        return 200;
      case 'B':
        return 100;
      case 'C':
        return 50;
      default:
        return 25;
    }
  }

  Quest copyWith({bool? cleared}) => Quest(
        id: id,
        title: title,
        difficulty: difficulty,
        target: target,
        cleared: cleared ?? this.cleared,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'difficulty': difficulty,
        'target': target,
        'cleared': cleared,
      };

  factory Quest.fromJson(Map<String, dynamic> json) => Quest(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        difficulty: json['difficulty'] as String? ?? 'D',
        target: (json['target'] as num?)?.toInt() ?? 1,
        cleared: json['cleared'] as bool? ?? false,
      );
}

const starterQuests = <Quest>[
  Quest(id: 'q1', title: 'Deep Work', difficulty: 'B', target: 90),
  Quest(id: 'q2', title: 'Water', difficulty: 'D', target: 4),
  Quest(id: 'q3', title: 'Eat healthy', difficulty: 'D', target: 3),
  Quest(id: 'q4', title: 'Meditation', difficulty: 'C', target: 10),
  Quest(id: 'q5', title: 'Sleep by 11', difficulty: 'B', target: 8),
  Quest(id: 'q6', title: 'No distractions', difficulty: 'C', target: 1),
];
