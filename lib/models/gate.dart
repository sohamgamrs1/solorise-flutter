/// A road of days with a boss at the end — and the quests that keep it.
class Gate {
  const Gate({
    required this.id,
    required this.title,
    required this.line,
    required this.days,
    required this.done,
    this.rank = 'D',
    this.image,
    this.tasks = const [],
    this.closed = false,
  });

  final String id;
  final String title;
  final String line;
  final int days;
  final int done;
  final String rank;
  final String? image;
  final List<String> tasks;
  final bool closed;

  double get progress => days == 0 ? 0 : (done / days).clamp(0, 1);
  bool get bossOpen => done >= days;

  Gate copyWith({int? done, bool? closed}) => Gate(
        id: id,
        title: title,
        line: line,
        days: days,
        done: done ?? this.done,
        rank: rank,
        image: image,
        tasks: tasks,
        closed: closed ?? this.closed,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'line': line,
        'days': days,
        'done': done,
        'rank': rank,
        'image': image,
        'tasks': tasks,
        'closed': closed,
      };

  factory Gate.fromJson(Map<String, dynamic> json) => Gate(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        line: json['line'] as String? ?? '',
        days: (json['days'] as num?)?.toInt() ?? 21,
        done: (json['done'] as num?)?.toInt() ?? 0,
        rank: json['rank'] as String? ?? 'D',
        image: json['image'] as String?,
        tasks: (json['tasks'] as List<dynamic>? ?? const [])
            .map((item) => item.toString())
            .toList(growable: false),
        closed: json['closed'] as bool? ?? false,
      );
}

/// The gates the app opens with: real roads, with their quests.
const starterGates = <Gate>[
  Gate(
    id: 'g-no-sugar',
    title: 'No sugar',
    line: 'Twenty-one days without the sweet stuff. The boss is day twenty-one.',
    days: 21,
    done: 0,
    rank: 'C',
    image: 'assets/quests/eat-healthy.webp',
    tasks: ['No sugar in tea', 'No dessert', 'Fruit only after dinner'],
  ),
  Gate(
    id: 'g-deep-work',
    title: 'Deep work',
    line: 'Ninety minutes, five days a week, for two weeks.',
    days: 14,
    done: 0,
    rank: 'B',
    image: 'assets/quests/deep-work.webp',
    tasks: ['90 minutes deep work', 'Phone in another room'],
  ),
  Gate(
    id: 'g-first-light',
    title: 'First light',
    line: 'Up before six, seven days running.',
    days: 7,
    done: 0,
    rank: 'D',
    image: 'assets/quests/wake-up.webp',
    tasks: ['Wake at 5:30', 'No snooze'],
  ),
  Gate(
    id: 'g-quiet-mind',
    title: 'Quiet mind',
    line: 'Ten minutes of sitting, every day, for a month.',
    days: 30,
    done: 0,
    rank: 'A',
    image: 'assets/quests/meditation.webp',
    tasks: ['10 minutes meditation', 'No phone for the first hour'],
  ),
];
