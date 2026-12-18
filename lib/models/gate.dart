/// A dungeon: a named road of days, with a weight, a reward and its own quests.
class Gate {
  const Gate({
    required this.id,
    required this.title,
    required this.line,
    required this.days,
    required this.done,
    this.rank = 'E',
    this.image,
    this.tasks = const [],
    this.closed = false,
    this.category = 'Mind',
    this.xp = 0,
    this.benefits = const [],
    this.accepted = false,
  });

  final String id;
  final String title;
  final String line;
  final int days;
  final int done;

  /// The weight: E is light, S is the heaviest road.
  final String rank;
  final String? image;
  final List<String> tasks;
  final bool closed;
  final String category;
  final int xp;
  final List<String> benefits;

  /// Accepted roads sit under "My gates"; the rest wait in Explore.
  final bool accepted;

  double get progress => days == 0 ? 0 : (done / days).clamp(0, 1);
  bool get bossOpen => done >= days;

  Gate copyWith({int? done, bool? closed, bool? accepted}) => Gate(
        id: id,
        title: title,
        line: line,
        days: days,
        done: done ?? this.done,
        rank: rank,
        image: image,
        tasks: tasks,
        closed: closed ?? this.closed,
        category: category,
        xp: xp,
        benefits: benefits,
        accepted: accepted ?? this.accepted,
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
        'category': category,
        'xp': xp,
        'benefits': benefits,
        'accepted': accepted,
      };

  factory Gate.fromJson(Map<String, dynamic> json) => Gate(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        line: json['line'] as String? ?? '',
        days: (json['days'] as num?)?.toInt() ?? 21,
        done: (json['done'] as num?)?.toInt() ?? 0,
        rank: json['rank'] as String? ?? 'E',
        image: json['image'] as String?,
        tasks: (json['tasks'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
        closed: json['closed'] as bool? ?? false,
        category: json['category'] as String? ?? 'Mind',
        xp: (json['xp'] as num?)?.toInt() ?? 0,
        benefits: (json['benefits'] as List<dynamic>? ?? const []).map((e) => e.toString()).toList(),
        accepted: json['accepted'] as bool? ?? false,
      );
}
