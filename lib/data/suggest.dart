import '../models/ai_plan.dart';

/// A suggestion built from the answers on the plan page. The same shape the
/// coach would return, so the workout builder does not care which one it got.
List<AiMove> suggestWorkout({
  required String focus,
  required String experience,
  required String goal,
  required int daysPerWeek,
}) {
  final heavy = goal == 'Build muscle';
  final sets = experience == 'Advanced' ? 4 : (experience == 'Intermediate' ? 3 : 2);

  final core = <AiMove>[
    AiMove(name: 'Regular push-ups', sets: sets, reps: heavy ? '12' : '10', rest: 30),
    AiMove(name: 'Squats', sets: sets, reps: '20', rest: 30),
    AiMove(name: 'Crunches', sets: sets, reps: '25', rest: 30),
  ];

  final upper = <AiMove>[
    AiMove(name: 'Regular push-ups', sets: sets, reps: '12', rest: 30),
    AiMove(name: 'Pike push-ups', sets: sets, reps: '8', rest: 30),
    AiMove(name: 'Rhomboid pulls', sets: sets, reps: '15', rest: 30),
  ];

  final lower = <AiMove>[
    AiMove(name: 'Squats', sets: sets, reps: '20', rest: 30),
    AiMove(name: 'Reverse lunges', sets: sets, reps: '12 each', rest: 30),
    AiMove(name: 'Glute bridge', sets: sets, reps: '15', rest: 30),
  ];

  final cardio = <AiMove>[
    AiMove(name: 'High knees', sets: 3, reps: '40 sec', seconds: 40, rest: 20),
    AiMove(name: 'Mountain climbers', sets: 3, reps: '30 sec', seconds: 30, rest: 20),
    AiMove(name: 'Jumping jacks', sets: 3, reps: '40 sec', seconds: 40, rest: 20),
  ];

  final full = <AiMove>[
    AiMove(name: 'Regular push-ups', sets: sets, reps: '10', rest: 30),
    AiMove(name: 'Squats', sets: sets, reps: '20', rest: 30),
    AiMove(name: 'Crunches', sets: sets, reps: '25', rest: 30),
    AiMove(name: 'Plank', sets: 2, reps: '40 sec', seconds: 40, rest: 30),
  ];

  return switch (focus) {
    'Upper' => upper,
    'Lower' => lower,
    'Core' => core,
    'Cardio' => cardio,
    _ => daysPerWeek >= 5 ? full : core,
  };
}
