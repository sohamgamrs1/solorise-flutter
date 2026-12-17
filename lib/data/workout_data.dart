import '../models/workout.dart';

/// Seven plans, cut to the ones that matter here: a start, a middle, a top.
const plans = <Plan>[
  Plan(
    id: 'easy-starter',
    name: 'Easy Starter',
    rank: 'E',
    line: 'Three days a week. Twenty minutes. No equipment.',
    image: 'assets/plans/abs-beginner.webp',
    days: [
      PlanDay(title: 'Full body, first steps', moves: [
        Move(name: 'March in place', reps: '40 sec', seconds: 40, rest: 20),
        Move(name: 'Squat', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Wall push-up', reps: '10', seconds: 40, rest: 20),
        Move(name: 'Glute bridge', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Plank', reps: '20 sec', seconds: 20, rest: 30),
      ]),
      PlanDay(title: 'Legs and breath', moves: [
        Move(name: 'March in place', reps: '40 sec'),
        Move(name: 'Chair sit-stand', reps: '12'),
        Move(name: 'Calf raise', reps: '15'),
        Move(name: 'Dead bug', reps: '10'),
      ]),
      PlanDay(title: 'Upper and core', moves: [
        Move(name: 'Arm circles', reps: '30 sec'),
        Move(name: 'Knee push-up', reps: '8'),
        Move(name: 'Superman hold', reps: '20 sec', seconds: 20),
        Move(name: 'Bird dog', reps: '10'),
      ]),
    ],
  ),
  Plan(
    id: 'build-muscle',
    name: 'Build Muscle',
    rank: 'C',
    line: 'Four days. Push, pull, legs, repeat. A backpack is enough.',
    image: 'assets/plans/shoulder-back.webp',
    days: [
      PlanDay(title: 'Push', moves: [
        Move(name: 'Push-up', reps: '12', seconds: 45, rest: 25),
        Move(name: 'Pike push-up', reps: '8', seconds: 45, rest: 25),
        Move(name: 'Bench dip', reps: '10', seconds: 45, rest: 25),
        Move(name: 'Shoulder tap', reps: '20', seconds: 40, rest: 20),
      ]),
      PlanDay(title: 'Pull', moves: [
        Move(name: 'Towel row', reps: '12', seconds: 45, rest: 25),
        Move(name: 'Backpack row', reps: '10', seconds: 45, rest: 25),
        Move(name: 'Superman', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Bicep curl (bag)', reps: '12', seconds: 45, rest: 25),
      ]),
      PlanDay(title: 'Legs', moves: [
        Move(name: 'Squat', reps: '15', seconds: 45, rest: 25),
        Move(name: 'Reverse lunge', reps: '10 each', seconds: 50, rest: 25),
        Move(name: 'Romanian deadlift (bag)', reps: '12', seconds: 45, rest: 25),
        Move(name: 'Wall sit', reps: '40 sec', seconds: 40, rest: 25),
      ]),
      PlanDay(title: 'Core and carry', moves: [
        Move(name: 'Plank', reps: '45 sec', seconds: 45, rest: 20),
        Move(name: 'Side plank', reps: '30 sec each', seconds: 60, rest: 20),
        Move(name: 'Farmer carry', reps: '40 sec', seconds: 40, rest: 20),
      ]),
    ],
  ),
  Plan(
    id: 'hard-beast',
    name: 'Hard Beast',
    rank: 'A',
    line: 'Six days. Short rests. You will not enjoy day four.',
    image: 'assets/plans/hiit-burner.webp',
    days: [
      PlanDay(title: 'Full body, heavy', moves: [
        Move(name: 'Jump squat', reps: '15', seconds: 45, rest: 15),
        Move(name: 'Decline push-up', reps: '15', seconds: 45, rest: 15),
        Move(name: 'Jump lunge', reps: '12', seconds: 45, rest: 15),
        Move(name: 'Burpee', reps: '10', seconds: 45, rest: 15),
        Move(name: 'Hollow hold', reps: '40 sec', seconds: 40, rest: 20),
      ]),
      PlanDay(title: 'Push, harder', moves: [
        Move(name: 'Archer push-up', reps: '8 each', seconds: 50, rest: 20),
        Move(name: 'Handstand hold (wall)', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Diamond push-up', reps: '12', seconds: 45, rest: 20),
      ]),
      PlanDay(title: 'Legs, harder', moves: [
        Move(name: 'Bulgarian split squat', reps: '10 each', seconds: 60, rest: 20),
        Move(name: 'Nordic curl (assisted)', reps: '8', seconds: 50, rest: 25),
        Move(name: 'Single-leg bridge', reps: '12 each', seconds: 50, rest: 20),
      ]),
    ],
  ),
];

Plan planById(String id) => plans.firstWhere((plan) => plan.id == id, orElse: () => plans.first);


/// A cover for a day card: the plan's own picture first, then the set.
const _dayCovers = <String>[
  'assets/plans/abs-advanced.webp',
  'assets/plans/chest-advanced.webp',
  'assets/plans/leg-advanced.webp',
  'assets/plans/booty-shaping.webp',
  'assets/plans/dumbbell-back.webp',
  'assets/plans/bodyweight-burner.webp',
  'assets/plans/mobility-neck.webp',
];

String dayCover(Plan plan, int index) {
  if (index == 0 && plan.image != null) return plan.image!;
  return _dayCovers[(index + plan.id.length) % _dayCovers.length];
}
