/// One thing on the list.
class Quest {
  const Quest({
    required this.id,
    required this.title,
    required this.difficulty,
    required this.target,
    this.cleared = false,
    this.image,
    this.description = '',
    this.category = 'Mind',
    this.frequency = 'Every day',
    this.gateId = '',
  });

  final String id;
  final String title;
  final String difficulty; // E D C B A S
  final int target;
  final bool cleared;

  /// A bundled picture, or a photo the person picked from their phone.
  final String? image;
  final String description;
  final String category;

  /// Every day, or a set number of times a week.
  final String frequency;

  /// The road this quest came from, when it was added from a dungeon.
  final String gateId;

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

  Quest copyWith({
    bool? cleared,
    String? title,
    String? difficulty,
    int? target,
    String? image,
    String? frequency,
    String? gateId,
  }) =>
      Quest(
        id: id,
        title: title ?? this.title,
        difficulty: difficulty ?? this.difficulty,
        target: target ?? this.target,
        cleared: cleared ?? this.cleared,
        image: image ?? this.image,
        description: description ?? this.description,
        category: category ?? this.category,
        frequency: frequency ?? this.frequency,
        gateId: gateId ?? this.gateId,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'difficulty': difficulty,
        'target': target,
        'cleared': cleared,
        'image': image,
        'description': description,
        'category': category,
        'frequency': frequency,
        'gateId': gateId,
      };

  factory Quest.fromJson(Map<String, dynamic> json) => Quest(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        difficulty: json['difficulty'] as String? ?? 'D',
        target: (json['target'] as num?)?.toInt() ?? 1,
        cleared: json['cleared'] as bool? ?? false,
        image: json['image'] as String?,
        description: json['description'] as String? ?? '',
        category: json['category'] as String? ?? 'Mind',
        frequency: json['frequency'] as String? ?? 'Every day',
        gateId: json['gateId'] as String? ?? '',
      );
}

const starterQuests = <Quest>[
  Quest(id: 'q1', title: 'Deep Work', difficulty: 'B', target: 90, image: 'assets/quests/deep-work.webp'),
  Quest(id: 'q2', title: 'Water', difficulty: 'D', target: 4, image: 'assets/quests/water.webp'),
  Quest(id: 'q3', title: 'Eat healthy', difficulty: 'D', target: 3, image: 'assets/quests/eat-healthy.webp'),
  Quest(id: 'q4', title: 'Meditation', difficulty: 'C', target: 10, image: 'assets/quests/meditation.webp'),
  Quest(id: 'q5', title: 'Sleep by 11', difficulty: 'B', target: 8, image: 'assets/quests/sleep.webp'),
  Quest(id: 'q6', title: 'No distractions', difficulty: 'C', target: 1, image: 'assets/quests/no-distractions.webp'),
  Quest(id: 'q7', title: 'Read at night', difficulty: 'C', target: 20, image: 'assets/quests/read-at-night.webp'),
  Quest(id: 'q8', title: '10,000 steps', difficulty: 'D', target: 10000, image: 'assets/quests/steps.webp'),
];
