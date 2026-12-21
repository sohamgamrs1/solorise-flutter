import '../models/ai_plan.dart';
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
  Plan(
    id: 'butt-beginner',
    name: 'Butt Beginner',
    rank: 'E',
    line: 'Three days. Glutes and legs, nothing fancy.',
    image: 'assets/plans/abs-beginner.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Glute bridge', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Squat', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Donkey kick', reps: '10 each', seconds: 40, rest: 20),
        Move(name: 'March in place', reps: '40 sec', seconds: 40, rest: 20),
        Move(name: 'Plank', reps: '20 sec', seconds: 20, rest: 30),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Glute bridge', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Squat', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Donkey kick', reps: '10 each', seconds: 40, rest: 20),
        Move(name: 'March in place', reps: '40 sec', seconds: 40, rest: 20),
        Move(name: 'Plank', reps: '20 sec', seconds: 20, rest: 30),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Glute bridge', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Squat', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Donkey kick', reps: '10 each', seconds: 40, rest: 20),
        Move(name: 'March in place', reps: '40 sec', seconds: 40, rest: 20),
        Move(name: 'Plank', reps: '20 sec', seconds: 20, rest: 30),
      ]),
    ],
  ),
  Plan(
    id: 'butt-intermediate',
    name: 'Butt Intermediate',
    rank: 'C',
    line: 'Four days. The hips start doing the work.',
    image: 'assets/plans/abs-advanced.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Bulgarian split squat', reps: '10 each', seconds: 45, rest: 25),
        Move(name: 'Hip thrust', reps: '15', seconds: 45, rest: 25),
        Move(name: 'Reverse lunge', reps: '12 each', seconds: 45, rest: 25),
        Move(name: 'Fire hydrant', reps: '12 each', seconds: 40, rest: 20),
        Move(name: 'Side plank', reps: '25 sec each', seconds: 30, rest: 30),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Bulgarian split squat', reps: '10 each', seconds: 45, rest: 25),
        Move(name: 'Hip thrust', reps: '15', seconds: 45, rest: 25),
        Move(name: 'Reverse lunge', reps: '12 each', seconds: 45, rest: 25),
        Move(name: 'Fire hydrant', reps: '12 each', seconds: 40, rest: 20),
        Move(name: 'Side plank', reps: '25 sec each', seconds: 30, rest: 30),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Bulgarian split squat', reps: '10 each', seconds: 45, rest: 25),
        Move(name: 'Hip thrust', reps: '15', seconds: 45, rest: 25),
        Move(name: 'Reverse lunge', reps: '12 each', seconds: 45, rest: 25),
        Move(name: 'Fire hydrant', reps: '12 each', seconds: 40, rest: 20),
        Move(name: 'Side plank', reps: '25 sec each', seconds: 30, rest: 30),
      ]),
    ],
  ),
  Plan(
    id: 'butt-advanced',
    name: 'Butt Advanced',
    rank: 'A',
    line: 'Five days. Heavy legs, honest rest.',
    image: 'assets/plans/leg-advanced.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Jump squat', reps: '15', seconds: 40, rest: 30),
        Move(name: 'Single-leg hip thrust', reps: '12 each', seconds: 45, rest: 30),
        Move(name: 'Walking lunge', reps: '20 steps', seconds: 50, rest: 30),
        Move(name: 'Curtsy lunge', reps: '12 each', seconds: 45, rest: 25),
        Move(name: 'Wall sit', reps: '45 sec', seconds: 45, rest: 30),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Jump squat', reps: '15', seconds: 40, rest: 30),
        Move(name: 'Single-leg hip thrust', reps: '12 each', seconds: 45, rest: 30),
        Move(name: 'Walking lunge', reps: '20 steps', seconds: 50, rest: 30),
        Move(name: 'Curtsy lunge', reps: '12 each', seconds: 45, rest: 25),
        Move(name: 'Wall sit', reps: '45 sec', seconds: 45, rest: 30),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Jump squat', reps: '15', seconds: 40, rest: 30),
        Move(name: 'Single-leg hip thrust', reps: '12 each', seconds: 45, rest: 30),
        Move(name: 'Walking lunge', reps: '20 steps', seconds: 50, rest: 30),
        Move(name: 'Curtsy lunge', reps: '12 each', seconds: 45, rest: 25),
        Move(name: 'Wall sit', reps: '45 sec', seconds: 45, rest: 30),
      ]),
    ],
  ),
  Plan(
    id: 'chest-advanced',
    name: 'Chest Advanced',
    rank: 'A',
    line: 'Push volume with real rest between sets.',
    image: 'assets/plans/chest-advanced.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Diamond push-up', reps: '12', seconds: 45, rest: 25),
        Move(name: 'Decline push-up', reps: '12', seconds: 45, rest: 25),
        Move(name: 'Wide push-up', reps: '15', seconds: 45, rest: 25),
        Move(name: 'Pike push-up', reps: '10', seconds: 40, rest: 25),
        Move(name: 'Plank to push-up', reps: '10', seconds: 45, rest: 25),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Diamond push-up', reps: '12', seconds: 45, rest: 25),
        Move(name: 'Decline push-up', reps: '12', seconds: 45, rest: 25),
        Move(name: 'Wide push-up', reps: '15', seconds: 45, rest: 25),
        Move(name: 'Pike push-up', reps: '10', seconds: 40, rest: 25),
        Move(name: 'Plank to push-up', reps: '10', seconds: 45, rest: 25),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Diamond push-up', reps: '12', seconds: 45, rest: 25),
        Move(name: 'Decline push-up', reps: '12', seconds: 45, rest: 25),
        Move(name: 'Wide push-up', reps: '15', seconds: 45, rest: 25),
        Move(name: 'Pike push-up', reps: '10', seconds: 40, rest: 25),
        Move(name: 'Plank to push-up', reps: '10', seconds: 45, rest: 25),
      ]),
    ],
  ),
  Plan(
    id: 'leg-advanced',
    name: 'Leg Advanced',
    rank: 'A',
    line: 'The day after this one, walk slowly.',
    image: 'assets/plans/leg-advanced.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Jump lunge', reps: '12 each', seconds: 45, rest: 30),
        Move(name: 'Pistol squat (assisted)', reps: '8 each', seconds: 45, rest: 30),
        Move(name: 'Calf raise', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Wall sit', reps: '60 sec', seconds: 60, rest: 30),
        Move(name: 'Nordic curl (assisted)', reps: '8', seconds: 45, rest: 30),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Jump lunge', reps: '12 each', seconds: 45, rest: 30),
        Move(name: 'Pistol squat (assisted)', reps: '8 each', seconds: 45, rest: 30),
        Move(name: 'Calf raise', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Wall sit', reps: '60 sec', seconds: 60, rest: 30),
        Move(name: 'Nordic curl (assisted)', reps: '8', seconds: 45, rest: 30),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Jump lunge', reps: '12 each', seconds: 45, rest: 30),
        Move(name: 'Pistol squat (assisted)', reps: '8 each', seconds: 45, rest: 30),
        Move(name: 'Calf raise', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Wall sit', reps: '60 sec', seconds: 60, rest: 30),
        Move(name: 'Nordic curl (assisted)', reps: '8', seconds: 45, rest: 30),
      ]),
    ],
  ),
  Plan(
    id: 'shoulder-back',
    name: 'Shoulder & Back',
    rank: 'B',
    line: 'Posture first, strength second.',
    image: 'assets/plans/shoulder-back.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Rhomboid pull', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Superman hold', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Pike push-up', reps: '10', seconds: 40, rest: 25),
        Move(name: 'Reverse snow angel', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Prone Y-raise', reps: '12', seconds: 40, rest: 20),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Rhomboid pull', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Superman hold', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Pike push-up', reps: '10', seconds: 40, rest: 25),
        Move(name: 'Reverse snow angel', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Prone Y-raise', reps: '12', seconds: 40, rest: 20),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Rhomboid pull', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Superman hold', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Pike push-up', reps: '10', seconds: 40, rest: 25),
        Move(name: 'Reverse snow angel', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Prone Y-raise', reps: '12', seconds: 40, rest: 20),
      ]),
    ],
  ),
  Plan(
    id: 'hiit-burner',
    name: 'HIIT Fat Burner',
    rank: 'B',
    line: 'Short, ugly, effective. Twelve minutes.',
    image: 'assets/plans/hiit-burner.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'High knees', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Burpee', reps: '10', seconds: 30, rest: 20),
        Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Skater jump', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Jumping jack', reps: '40 sec', seconds: 40, rest: 20),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'High knees', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Burpee', reps: '10', seconds: 30, rest: 20),
        Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Skater jump', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Jumping jack', reps: '40 sec', seconds: 40, rest: 20),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'High knees', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Burpee', reps: '10', seconds: 30, rest: 20),
        Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Skater jump', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Jumping jack', reps: '40 sec', seconds: 40, rest: 20),
      ]),
    ],
  ),
  Plan(
    id: 'bodyweight-burner',
    name: 'Bodyweight Burner',
    rank: 'C',
    line: 'No equipment, no excuses, twenty minutes.',
    image: 'assets/plans/bodyweight-burner.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Push-up', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Squat', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Glute bridge', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Dead bug', reps: '10 each', seconds: 40, rest: 20),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Push-up', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Squat', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Glute bridge', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Dead bug', reps: '10 each', seconds: 40, rest: 20),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Push-up', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Squat', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Glute bridge', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Dead bug', reps: '10 each', seconds: 40, rest: 20),
      ]),
    ],
  ),
  Plan(
    id: 'mobility-neck',
    name: 'Mobility & Neck',
    rank: 'E',
    line: 'Ten quiet minutes for the desk body.',
    image: 'assets/plans/mobility-neck.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Neck nod', reps: '10', seconds: 30, rest: 15),
        Move(name: 'Shoulder shrug', reps: '15', seconds: 30, rest: 15),
        Move(name: 'Torso twist', reps: '10 each', seconds: 40, rest: 15),
        Move(name: 'Cat cow', reps: '10', seconds: 40, rest: 15),
        Move(name: 'Hip hinge', reps: '12', seconds: 40, rest: 15),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Neck nod', reps: '10', seconds: 30, rest: 15),
        Move(name: 'Shoulder shrug', reps: '15', seconds: 30, rest: 15),
        Move(name: 'Torso twist', reps: '10 each', seconds: 40, rest: 15),
        Move(name: 'Cat cow', reps: '10', seconds: 40, rest: 15),
        Move(name: 'Hip hinge', reps: '12', seconds: 40, rest: 15),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Neck nod', reps: '10', seconds: 30, rest: 15),
        Move(name: 'Shoulder shrug', reps: '15', seconds: 30, rest: 15),
        Move(name: 'Torso twist', reps: '10 each', seconds: 40, rest: 15),
        Move(name: 'Cat cow', reps: '10', seconds: 40, rest: 15),
        Move(name: 'Hip hinge', reps: '12', seconds: 40, rest: 15),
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

/// The suggested workout, laid out as one set at a time: push-ups set 1, rest,
/// squats set 1, rest … and then set 2 of everything, and so on.
PlanDay aiDay(List<AiMove> moves) {
  final session = <Move>[  Plan(
    id: 'core-crusher',
    name: 'Core Crusher',
    rank: 'C',
    line: 'Three days of planks, crunches and dead bugs.',
    image: 'assets/plans/abs-advanced.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Plank', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Crunches', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Dead bug', reps: '10 each', seconds: 40, rest: 20),
        Move(name: 'Leg raises', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Side plank', reps: '20 sec each', seconds: 30, rest: 20),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Plank', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Crunches', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Dead bug', reps: '10 each', seconds: 40, rest: 20),
        Move(name: 'Leg raises', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Side plank', reps: '20 sec each', seconds: 30, rest: 20),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Plank', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Crunches', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Dead bug', reps: '10 each', seconds: 40, rest: 20),
        Move(name: 'Leg raises', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Side plank', reps: '20 sec each', seconds: 30, rest: 20),
      ]),
    ],
  ),
  Plan(
    id: 'arms-chest',
    name: 'Arms & Chest',
    rank: 'B',
    line: 'Push volume and curls, three days a week.',
    image: 'assets/plans/chest-advanced.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Push-up', reps: '12', seconds: 40, rest: 25),
        Move(name: 'Diamond push-up', reps: '10', seconds: 40, rest: 25),
        Move(name: 'Pike push-up', reps: '8', seconds: 40, rest: 25),
        Move(name: 'Arm circles', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Plank to push-up', reps: '10', seconds: 40, rest: 25),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Push-up', reps: '12', seconds: 40, rest: 25),
        Move(name: 'Diamond push-up', reps: '10', seconds: 40, rest: 25),
        Move(name: 'Pike push-up', reps: '8', seconds: 40, rest: 25),
        Move(name: 'Arm circles', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Plank to push-up', reps: '10', seconds: 40, rest: 25),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Push-up', reps: '12', seconds: 40, rest: 25),
        Move(name: 'Diamond push-up', reps: '10', seconds: 40, rest: 25),
        Move(name: 'Pike push-up', reps: '8', seconds: 40, rest: 25),
        Move(name: 'Arm circles', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Plank to push-up', reps: '10', seconds: 40, rest: 25),
      ]),
    ],
  ),
  Plan(
    id: 'back-builder',
    name: 'Back Builder',
    rank: 'B',
    line: 'Rows, pulls and holds for the back.',
    image: 'assets/plans/shoulder-back.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Rhomboid pull', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Superman hold', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Reverse snow angel', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Prone Y-raise', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Bird dog', reps: '10 each', seconds: 40, rest: 20),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Rhomboid pull', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Superman hold', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Reverse snow angel', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Prone Y-raise', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Bird dog', reps: '10 each', seconds: 40, rest: 20),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Rhomboid pull', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Superman hold', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Reverse snow angel', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Prone Y-raise', reps: '12', seconds: 40, rest: 20),
        Move(name: 'Bird dog', reps: '10 each', seconds: 40, rest: 20),
      ]),
    ],
  ),
  Plan(
    id: 'cardio-blast',
    name: 'Cardio Blast',
    rank: 'C',
    line: 'Fifteen minutes, heart rate up.',
    image: 'assets/plans/hiit-burner.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Jumping jack', reps: '40 sec', seconds: 40, rest: 20),
        Move(name: 'High knees', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Skater jump', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Burpee', reps: '8', seconds: 30, rest: 25),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Jumping jack', reps: '40 sec', seconds: 40, rest: 20),
        Move(name: 'High knees', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Skater jump', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Burpee', reps: '8', seconds: 30, rest: 25),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Jumping jack', reps: '40 sec', seconds: 40, rest: 20),
        Move(name: 'High knees', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Skater jump', reps: '30 sec', seconds: 30, rest: 20),
        Move(name: 'Burpee', reps: '8', seconds: 30, rest: 25),
      ]),
    ],
  ),
  Plan(
    id: 'morning-mobility',
    name: 'Morning Mobility',
    rank: 'E',
    line: 'Ten quiet minutes before the day.',
    image: 'assets/plans/mobility-neck.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Neck nod', reps: '10', seconds: 30, rest: 15),
        Move(name: 'Shoulder shrug', reps: '15', seconds: 30, rest: 15),
        Move(name: 'Cat cow', reps: '10', seconds: 40, rest: 15),
        Move(name: 'Torso twist', reps: '10 each', seconds: 40, rest: 15),
        Move(name: 'Hip hinge', reps: '12', seconds: 40, rest: 15),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Neck nod', reps: '10', seconds: 30, rest: 15),
        Move(name: 'Shoulder shrug', reps: '15', seconds: 30, rest: 15),
        Move(name: 'Cat cow', reps: '10', seconds: 40, rest: 15),
        Move(name: 'Torso twist', reps: '10 each', seconds: 40, rest: 15),
        Move(name: 'Hip hinge', reps: '12', seconds: 40, rest: 15),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Neck nod', reps: '10', seconds: 30, rest: 15),
        Move(name: 'Shoulder shrug', reps: '15', seconds: 30, rest: 15),
        Move(name: 'Cat cow', reps: '10', seconds: 40, rest: 15),
        Move(name: 'Torso twist', reps: '10 each', seconds: 40, rest: 15),
        Move(name: 'Hip hinge', reps: '12', seconds: 40, rest: 15),
      ]),
    ],
  ),
  Plan(
    id: 'full-strength',
    name: 'Full Body Strength',
    rank: 'A',
    line: 'Five days. Push, pull, legs, core.',
    image: 'assets/plans/leg-advanced.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Squat', reps: '20', seconds: 45, rest: 30),
        Move(name: 'Push-up', reps: '15', seconds: 45, rest: 30),
        Move(name: 'Reverse lunge', reps: '12 each', seconds: 45, rest: 30),
        Move(name: 'Plank', reps: '45 sec', seconds: 45, rest: 30),
        Move(name: 'Glute bridge', reps: '15', seconds: 45, rest: 30),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Squat', reps: '20', seconds: 45, rest: 30),
        Move(name: 'Push-up', reps: '15', seconds: 45, rest: 30),
        Move(name: 'Reverse lunge', reps: '12 each', seconds: 45, rest: 30),
        Move(name: 'Plank', reps: '45 sec', seconds: 45, rest: 30),
        Move(name: 'Glute bridge', reps: '15', seconds: 45, rest: 30),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Squat', reps: '20', seconds: 45, rest: 30),
        Move(name: 'Push-up', reps: '15', seconds: 45, rest: 30),
        Move(name: 'Reverse lunge', reps: '12 each', seconds: 45, rest: 30),
        Move(name: 'Plank', reps: '45 sec', seconds: 45, rest: 30),
        Move(name: 'Glute bridge', reps: '15', seconds: 45, rest: 30),
      ]),
    ],
  ),
  Plan(
    id: 'belly-burner',
    name: 'Belly Burner',
    rank: 'D',
    line: 'Short core sessions, four days a week.',
    image: 'assets/plans/bodyweight-burner.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Crunches', reps: '25', seconds: 40, rest: 20),
        Move(name: 'Bicycle crunch', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Leg raises', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Russian twist', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Plank', reps: '40 sec', seconds: 40, rest: 25),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Crunches', reps: '25', seconds: 40, rest: 20),
        Move(name: 'Bicycle crunch', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Leg raises', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Russian twist', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Plank', reps: '40 sec', seconds: 40, rest: 25),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Crunches', reps: '25', seconds: 40, rest: 20),
        Move(name: 'Bicycle crunch', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Leg raises', reps: '15', seconds: 40, rest: 20),
        Move(name: 'Russian twist', reps: '20', seconds: 40, rest: 20),
        Move(name: 'Plank', reps: '40 sec', seconds: 40, rest: 25),
      ]),
    ],
  ),
  Plan(
    id: 'desk-reset',
    name: 'Desk Reset',
    rank: 'E',
    line: 'For the body that sits all day.',
    image: 'assets/plans/mobility-neck.webp',
    days: [
      PlanDay(title: 'Day 1', moves: [
        Move(name: 'Neck nod', reps: '10', seconds: 30, rest: 15),
        Move(name: 'Shoulder roll', reps: '15', seconds: 30, rest: 15),
        Move(name: 'Standing hip hinge', reps: '12', seconds: 40, rest: 15),
        Move(name: 'Wall push-up', reps: '12', seconds: 40, rest: 15),
        Move(name: 'Calf raise', reps: '15', seconds: 30, rest: 15),
      ]),
      PlanDay(title: 'Day 2', moves: [
        Move(name: 'Neck nod', reps: '10', seconds: 30, rest: 15),
        Move(name: 'Shoulder roll', reps: '15', seconds: 30, rest: 15),
        Move(name: 'Standing hip hinge', reps: '12', seconds: 40, rest: 15),
        Move(name: 'Wall push-up', reps: '12', seconds: 40, rest: 15),
        Move(name: 'Calf raise', reps: '15', seconds: 30, rest: 15),
      ]),
      PlanDay(title: 'Day 3', moves: [
        Move(name: 'Neck nod', reps: '10', seconds: 30, rest: 15),
        Move(name: 'Shoulder roll', reps: '15', seconds: 30, rest: 15),
        Move(name: 'Standing hip hinge', reps: '12', seconds: 40, rest: 15),
        Move(name: 'Wall push-up', reps: '12', seconds: 40, rest: 15),
        Move(name: 'Calf raise', reps: '15', seconds: 30, rest: 15),
      ]),
    ],
  ),
];
  final mostSets = moves.fold<int>(1, (most, move) => move.sets > most ? move.sets : most);

  for (var set = 1; set <= mostSets; set++) {
    for (final move in moves) {
      if (move.sets < set) continue;
      session.add(Move(
        name: '${move.name} · set $set',
        reps: move.reps,
        seconds: move.seconds,
        rest: move.rest,
      ));
    }
  }

  return PlanDay(title: 'Suggested session', moves: session);
}

Plan aiPlanAsPlan(List<AiMove> moves) {
  return Plan(
    id: 'ai-plan',
    name: 'Suggested session',
    rank: 'C',
    line: 'Built from your answers',
    days: [aiDay(moves)],
    image: 'assets/workout/day-hero-1.webp',
  );
}
