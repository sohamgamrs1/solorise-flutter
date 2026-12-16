/// A road of days with a boss at the end.
class Gate {
  const Gate({
    required this.id,
    required this.title,
    required this.days,
    required this.done,
    this.closed = false,
  });

  final String id;
  final String title;
  final int days;
  final int done;
  final bool closed;

  double get progress => days == 0 ? 0 : (done / days).clamp(0, 1);
  bool get bossOpen => done >= days;

  Gate copyWith({int? done, bool? closed}) => Gate(
        id: id,
        title: title,
        days: days,
        done: done ?? this.done,
        closed: closed ?? this.closed,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'days': days,
        'done': done,
        'closed': closed,
      };

  factory Gate.fromJson(Map<String, dynamic> json) => Gate(
        id: json['id'] as String? ?? '',
        title: json['title'] as String? ?? '',
        days: (json['days'] as num?)?.toInt() ?? 21,
        done: (json['done'] as num?)?.toInt() ?? 0,
        closed: json['closed'] as bool? ?? false,
      );
}
