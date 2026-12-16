import '../models/food.dart';

/// The coach without a model: every line here can be traced to a number the app
/// already knows.
class Coaching {
  const Coaching({required this.headline, required this.line, required this.moves});

  final String headline;
  final String line;
  final List<({String title, String why})> moves;
}

class CoachRules {
  static Coaching build({
    required String name,
    required int streak,
    required int level,
    required int cleared,
    required int total,
    required Totals food,
    required int workouts,
    required int caloriesTarget,
  }) {
    final moves = <({String title, String why})>[];

    if (food.kcal == 0) {
      moves.add((
        title: 'Log the first meal',
        why: 'Nothing is in the kitchen yet, so the day has no floor under it.',
      ));
    } else if (food.kcal > caloriesTarget) {
      moves.add((
        title: 'Stop eating at the next line',
        why: '${food.kcal} kcal is already over $caloriesTarget. A walk and water is the rest.',
      ));
    } else {
      moves.add((
        title: 'Hold this plate',
        why: '${food.kcal} of $caloriesTarget kcal, ${food.protein.toStringAsFixed(0)} g protein.',
      ));
    }

    if (workouts == 0) {
      moves.add((
        title: 'One session, any plan',
        why: 'Nothing has been trained yet. The shortest day is twenty minutes.',
      ));
    } else if (cleared < total) {
      moves.add((
        title: '${total - cleared} quests left',
        why: 'The day is not kept until the list is crossed.',
      ));
    } else {
      moves.add((
        title: 'Add one hard set',
        why: '$workouts sessions behind you. Raise the weight by a bag.',
      ));
    }

    moves.add((
      title: cleared >= total ? 'The day is kept' : 'Close the list',
      why: cleared >= total
          ? 'Everything is crossed. Close the app and go live a little.'
          : '$cleared of $total done. Finish before midnight.',
    ));

    final headline = streak >= 21
        ? 'The habit is set'
        : streak >= 7
            ? 'A week or more'
            : streak > 0
                ? 'Still early'
                : 'Day one again';

    final line = streak == 0
        ? 'The streak is at zero. One quest today starts it again.'
        : food.kcal == 0
            ? 'Nothing logged today. Eat, then start.'
            : '$cleared of $total done, level $level, $streak days running. Keep the shape.';

    return Coaching(headline: headline, line: line, moves: moves.take(3).toList(growable: false));
  }
}
