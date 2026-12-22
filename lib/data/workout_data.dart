import '../models/ai_plan.dart';
import '../models/workout.dart';

/// A plan is a road of days. Each one is built from two or three day
/// templates, cycled to the length of the road, so a fourteen day plan really
/// has fourteen days and a thirty day plan has thirty.
Plan _build({
  required String id,
  required String name,
  required String rank,
  required String line,
  required String image,
  required int days,
  required List<List<Move>> templates,
}) {
  final built = <PlanDay>[];
  for (var index = 0; index < days; index++) {
    final template = templates[index % templates.length];
    built.add(PlanDay(title: 'Day ${index + 1}', moves: template));
  }
  return Plan(id: id, name: name, rank: rank, line: line, image: image, days: built);
}


const _easy_starter_a = <Move>[
  Move(name: 'March in place', reps: '40 sec', seconds: 40, rest: 20),
  Move(name: 'Squat', reps: '12', seconds: 40, rest: 20),
  Move(name: 'Wall push-up', reps: '10', seconds: 40, rest: 20),
  Move(name: 'Glute bridge', reps: '12', seconds: 40, rest: 20),
  Move(name: 'Plank', reps: '20 sec', seconds: 20, rest: 30),
];
const _easy_starter_b = <Move>[
  Move(name: 'March in place', reps: '40 sec', seconds: 40, rest: 20),
  Move(name: 'Chair sit-stand', reps: '12', seconds: 40, rest: 20),
  Move(name: 'Calf raise', reps: '15', seconds: 40, rest: 20),
  Move(name: 'Dead bug', reps: '10', seconds: 40, rest: 20),
  Move(name: 'Bird dog', reps: '10 each', seconds: 40, rest: 20),
];
const _easy_starter_c = <Move>[
  Move(name: 'Arm circles', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Knee push-up', reps: '8', seconds: 40, rest: 20),
  Move(name: 'Reverse lunge', reps: '10 each', seconds: 40, rest: 20),
  Move(name: 'Side plank', reps: '15 sec each', seconds: 30, rest: 20),
  Move(name: 'Hamstring stretch', reps: '30 sec', seconds: 30, rest: 20),
];
const _build_muscle_a = <Move>[
  Move(name: 'Push-up', reps: '12', seconds: 45, rest: 30),
  Move(name: 'Squat', reps: '15', seconds: 45, rest: 30),
  Move(name: 'Rhomboid pull', reps: '15', seconds: 45, rest: 30),
  Move(name: 'Plank', reps: '30 sec', seconds: 30, rest: 30),
  Move(name: 'Glute bridge', reps: '15', seconds: 45, rest: 30),
];
const _build_muscle_b = <Move>[
  Move(name: 'Pike push-up', reps: '10', seconds: 45, rest: 30),
  Move(name: 'Reverse lunge', reps: '12 each', seconds: 45, rest: 30),
  Move(name: 'Superman hold', reps: '25 sec', seconds: 25, rest: 30),
  Move(name: 'Crunches', reps: '20', seconds: 45, rest: 30),
  Move(name: 'Wall sit', reps: '40 sec', seconds: 40, rest: 30),
];
const _build_muscle_c = <Move>[
  Move(name: 'Diamond push-up', reps: '10', seconds: 45, rest: 30),
  Move(name: 'Bulgarian split squat', reps: '10 each', seconds: 45, rest: 30),
  Move(name: 'Prone Y-raise', reps: '12', seconds: 45, rest: 30),
  Move(name: 'Leg raises', reps: '12', seconds: 45, rest: 30),
  Move(name: 'Side plank', reps: '25 sec each', seconds: 30, rest: 30),
];
const _hard_beast_a = <Move>[
  Move(name: 'Burpee', reps: '12', seconds: 45, rest: 30),
  Move(name: 'Jump squat', reps: '15', seconds: 45, rest: 30),
  Move(name: 'Mountain climber', reps: '40 sec', seconds: 40, rest: 30),
  Move(name: 'Plank to push-up', reps: '12', seconds: 45, rest: 30),
  Move(name: 'Jump lunge', reps: '12 each', seconds: 45, rest: 30),
];
const _hard_beast_b = <Move>[
  Move(name: 'Diamond push-up', reps: '15', seconds: 45, rest: 30),
  Move(name: 'Pistol squat (assisted)', reps: '8 each', seconds: 45, rest: 30),
  Move(name: 'High knees', reps: '40 sec', seconds: 40, rest: 30),
  Move(name: 'Hollow hold', reps: '30 sec', seconds: 30, rest: 30),
  Move(name: 'Nordic curl (assisted)', reps: '8', seconds: 45, rest: 30),
];
const _hard_beast_c = <Move>[
  Move(name: 'Push-up', reps: '20', seconds: 45, rest: 30),
  Move(name: 'Walking lunge', reps: '20 steps', seconds: 50, rest: 30),
  Move(name: 'Burpee', reps: '10', seconds: 45, rest: 30),
  Move(name: 'Wall sit', reps: '60 sec', seconds: 60, rest: 30),
  Move(name: 'Side plank', reps: '30 sec each', seconds: 30, rest: 30),
];
const _butt_beginner_a = <Move>[
  Move(name: 'Glute bridge', reps: '12', seconds: 40, rest: 20),
  Move(name: 'Squat', reps: '12', seconds: 40, rest: 20),
  Move(name: 'Donkey kick', reps: '10 each', seconds: 40, rest: 20),
  Move(name: 'March in place', reps: '40 sec', seconds: 40, rest: 20),
  Move(name: 'Plank', reps: '20 sec', seconds: 20, rest: 30),
];
const _butt_beginner_b = <Move>[
  Move(name: 'Clamshell', reps: '12 each', seconds: 40, rest: 20),
  Move(name: 'Chair sit-stand', reps: '12', seconds: 40, rest: 20),
  Move(name: 'Fire hydrant', reps: '10 each', seconds: 40, rest: 20),
  Move(name: 'Calf raise', reps: '15', seconds: 40, rest: 20),
  Move(name: 'Side plank', reps: '15 sec each', seconds: 30, rest: 20),
];
const _butt_intermediate_a = <Move>[
  Move(name: 'Bulgarian split squat', reps: '10 each', seconds: 45, rest: 25),
  Move(name: 'Hip thrust', reps: '15', seconds: 45, rest: 25),
  Move(name: 'Reverse lunge', reps: '12 each', seconds: 45, rest: 25),
  Move(name: 'Fire hydrant', reps: '12 each', seconds: 40, rest: 20),
  Move(name: 'Side plank', reps: '25 sec each', seconds: 30, rest: 30),
];
const _butt_intermediate_b = <Move>[
  Move(name: 'Single-leg hip thrust', reps: '12 each', seconds: 45, rest: 25),
  Move(name: 'Walking lunge', reps: '16 steps', seconds: 45, rest: 25),
  Move(name: 'Donkey kick', reps: '15 each', seconds: 40, rest: 20),
  Move(name: 'Glute bridge', reps: '20', seconds: 45, rest: 25),
  Move(name: 'Wall sit', reps: '45 sec', seconds: 45, rest: 30),
];
const _butt_advanced_a = <Move>[
  Move(name: 'Jump squat', reps: '15', seconds: 40, rest: 30),
  Move(name: 'Single-leg hip thrust', reps: '12 each', seconds: 45, rest: 30),
  Move(name: 'Walking lunge', reps: '20 steps', seconds: 50, rest: 30),
  Move(name: 'Curtsy lunge', reps: '12 each', seconds: 45, rest: 25),
  Move(name: 'Wall sit', reps: '45 sec', seconds: 45, rest: 30),
];
const _butt_advanced_b = <Move>[
  Move(name: 'Bulgarian split squat', reps: '12 each', seconds: 50, rest: 30),
  Move(name: 'Hip thrust', reps: '20', seconds: 50, rest: 30),
  Move(name: 'Jump lunge', reps: '12 each', seconds: 45, rest: 30),
  Move(name: 'Pistol squat (assisted)', reps: '8 each', seconds: 45, rest: 30),
  Move(name: 'Plank', reps: '60 sec', seconds: 60, rest: 30),
];
const _chest_advanced_a = <Move>[
  Move(name: 'Diamond push-up', reps: '12', seconds: 45, rest: 25),
  Move(name: 'Decline push-up', reps: '12', seconds: 45, rest: 25),
  Move(name: 'Wide push-up', reps: '15', seconds: 45, rest: 25),
  Move(name: 'Pike push-up', reps: '10', seconds: 40, rest: 25),
  Move(name: 'Plank to push-up', reps: '10', seconds: 45, rest: 25),
];
const _chest_advanced_b = <Move>[
  Move(name: 'Push-up', reps: '20', seconds: 45, rest: 25),
  Move(name: 'Archer push-up', reps: '8 each', seconds: 45, rest: 30),
  Move(name: 'Decline push-up', reps: '15', seconds: 45, rest: 25),
  Move(name: 'Dips on chair', reps: '12', seconds: 45, rest: 25),
  Move(name: 'Hollow hold', reps: '30 sec', seconds: 30, rest: 25),
];
const _leg_advanced_a = <Move>[
  Move(name: 'Jump lunge', reps: '12 each', seconds: 45, rest: 30),
  Move(name: 'Pistol squat (assisted)', reps: '8 each', seconds: 45, rest: 30),
  Move(name: 'Calf raise', reps: '20', seconds: 40, rest: 20),
  Move(name: 'Wall sit', reps: '60 sec', seconds: 60, rest: 30),
  Move(name: 'Nordic curl (assisted)', reps: '8', seconds: 45, rest: 30),
];
const _leg_advanced_b = <Move>[
  Move(name: 'Bulgarian split squat', reps: '12 each', seconds: 50, rest: 30),
  Move(name: 'Squat', reps: '25', seconds: 50, rest: 30),
  Move(name: 'Single-leg deadlift', reps: '10 each', seconds: 45, rest: 30),
  Move(name: 'Glute bridge', reps: '20', seconds: 45, rest: 25),
  Move(name: 'Side plank', reps: '30 sec each', seconds: 30, rest: 25),
];
const _shoulder_back_a = <Move>[
  Move(name: 'Rhomboid pull', reps: '15', seconds: 40, rest: 20),
  Move(name: 'Superman hold', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Pike push-up', reps: '10', seconds: 40, rest: 25),
  Move(name: 'Reverse snow angel', reps: '15', seconds: 40, rest: 20),
  Move(name: 'Prone Y-raise', reps: '12', seconds: 40, rest: 20),
];
const _shoulder_back_b = <Move>[
  Move(name: 'Towel row', reps: '15', seconds: 40, rest: 20),
  Move(name: 'Bird dog', reps: '10 each', seconds: 40, rest: 20),
  Move(name: 'Wall angels', reps: '15', seconds: 40, rest: 20),
  Move(name: 'Shoulder shrug', reps: '15', seconds: 30, rest: 20),
  Move(name: 'Neck nod', reps: '10', seconds: 30, rest: 15),
];
const _hiit_burner_a = <Move>[
  Move(name: 'High knees', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Burpee', reps: '10', seconds: 30, rest: 20),
  Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Skater jump', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Jumping jack', reps: '40 sec', seconds: 40, rest: 20),
];
const _hiit_burner_b = <Move>[
  Move(name: 'Jump squat', reps: '15', seconds: 30, rest: 20),
  Move(name: 'Plank to push-up', reps: '10', seconds: 30, rest: 20),
  Move(name: 'High knees', reps: '40 sec', seconds: 40, rest: 20),
  Move(name: 'Burpee', reps: '8', seconds: 30, rest: 20),
  Move(name: 'Sprint in place', reps: '30 sec', seconds: 30, rest: 25),
];
const _bodyweight_burner_a = <Move>[
  Move(name: 'Push-up', reps: '12', seconds: 40, rest: 20),
  Move(name: 'Squat', reps: '20', seconds: 40, rest: 20),
  Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Glute bridge', reps: '15', seconds: 40, rest: 20),
  Move(name: 'Dead bug', reps: '10 each', seconds: 40, rest: 20),
];
const _bodyweight_burner_b = <Move>[
  Move(name: 'Reverse lunge', reps: '12 each', seconds: 40, rest: 20),
  Move(name: 'Pike push-up', reps: '8', seconds: 40, rest: 20),
  Move(name: 'Plank', reps: '40 sec', seconds: 40, rest: 20),
  Move(name: 'Calf raise', reps: '20', seconds: 40, rest: 20),
  Move(name: 'Bicycle crunch', reps: '20', seconds: 40, rest: 20),
];
const _mobility_neck_a = <Move>[
  Move(name: 'Neck nod', reps: '10', seconds: 30, rest: 15),
  Move(name: 'Shoulder shrug', reps: '15', seconds: 30, rest: 15),
  Move(name: 'Torso twist', reps: '10 each', seconds: 40, rest: 15),
  Move(name: 'Cat cow', reps: '10', seconds: 40, rest: 15),
  Move(name: 'Hip hinge', reps: '12', seconds: 40, rest: 15),
];
const _mobility_neck_b = <Move>[
  Move(name: 'Shoulder roll', reps: '15', seconds: 30, rest: 15),
  Move(name: 'Wall angels', reps: '12', seconds: 40, rest: 15),
  Move(name: 'Standing hip hinge', reps: '12', seconds: 40, rest: 15),
  Move(name: 'Hamstring stretch', reps: '30 sec', seconds: 30, rest: 15),
  Move(name: 'Calf stretch', reps: '30 sec', seconds: 30, rest: 15),
];
const _core_crusher_a = <Move>[
  Move(name: 'Plank', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Crunches', reps: '20', seconds: 40, rest: 20),
  Move(name: 'Dead bug', reps: '10 each', seconds: 40, rest: 20),
  Move(name: 'Leg raises', reps: '12', seconds: 40, rest: 20),
  Move(name: 'Side plank', reps: '20 sec each', seconds: 30, rest: 20),
];
const _core_crusher_b = <Move>[
  Move(name: 'Bicycle crunch', reps: '20', seconds: 40, rest: 20),
  Move(name: 'Russian twist', reps: '20', seconds: 40, rest: 20),
  Move(name: 'Hollow hold', reps: '25 sec', seconds: 25, rest: 20),
  Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Plank', reps: '45 sec', seconds: 45, rest: 20),
];
const _arms_chest_a = <Move>[
  Move(name: 'Push-up', reps: '12', seconds: 40, rest: 25),
  Move(name: 'Diamond push-up', reps: '10', seconds: 40, rest: 25),
  Move(name: 'Pike push-up', reps: '8', seconds: 40, rest: 25),
  Move(name: 'Arm circles', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Plank to push-up', reps: '10', seconds: 40, rest: 25),
];
const _arms_chest_b = <Move>[
  Move(name: 'Wide push-up', reps: '15', seconds: 40, rest: 25),
  Move(name: 'Dips on chair', reps: '12', seconds: 40, rest: 25),
  Move(name: 'Arm raises', reps: '15', seconds: 40, rest: 20),
  Move(name: 'Side arm raise', reps: '12', seconds: 40, rest: 20),
  Move(name: 'Plank', reps: '40 sec', seconds: 40, rest: 20),
];
const _back_builder_a = <Move>[
  Move(name: 'Rhomboid pull', reps: '15', seconds: 40, rest: 20),
  Move(name: 'Superman hold', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Reverse snow angel', reps: '15', seconds: 40, rest: 20),
  Move(name: 'Prone Y-raise', reps: '12', seconds: 40, rest: 20),
  Move(name: 'Bird dog', reps: '10 each', seconds: 40, rest: 20),
];
const _back_builder_b = <Move>[
  Move(name: 'Towel row', reps: '18', seconds: 40, rest: 20),
  Move(name: 'Backpack row', reps: '15', seconds: 40, rest: 20),
  Move(name: 'Wall angels', reps: '15', seconds: 40, rest: 20),
  Move(name: 'Cat cow', reps: '12', seconds: 40, rest: 15),
  Move(name: 'Side plank', reps: '20 sec each', seconds: 30, rest: 20),
];
const _cardio_blast_a = <Move>[
  Move(name: 'Jumping jack', reps: '40 sec', seconds: 40, rest: 20),
  Move(name: 'High knees', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Skater jump', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Burpee', reps: '8', seconds: 30, rest: 25),
];
const _cardio_blast_b = <Move>[
  Move(name: 'Sprint in place', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Jump squat', reps: '12', seconds: 30, rest: 20),
  Move(name: 'Jumping jack', reps: '50 sec', seconds: 50, rest: 20),
  Move(name: 'High knees', reps: '40 sec', seconds: 40, rest: 20),
  Move(name: 'Plank', reps: '30 sec', seconds: 30, rest: 20),
];
const _morning_mobility_a = <Move>[
  Move(name: 'Neck nod', reps: '10', seconds: 30, rest: 15),
  Move(name: 'Shoulder shrug', reps: '15', seconds: 30, rest: 15),
  Move(name: 'Cat cow', reps: '10', seconds: 40, rest: 15),
  Move(name: 'Torso twist', reps: '10 each', seconds: 40, rest: 15),
  Move(name: 'Hip hinge', reps: '12', seconds: 40, rest: 15),
];
const _morning_mobility_b = <Move>[
  Move(name: 'Shoulder roll', reps: '15', seconds: 30, rest: 15),
  Move(name: 'Hamstring stretch', reps: '30 sec', seconds: 30, rest: 15),
  Move(name: 'Wall angels', reps: '12', seconds: 40, rest: 15),
  Move(name: 'Calf stretch', reps: '30 sec', seconds: 30, rest: 15),
  Move(name: 'Bird dog', reps: '10 each', seconds: 40, rest: 15),
];
const _full_strength_a = <Move>[
  Move(name: 'Squat', reps: '20', seconds: 45, rest: 30),
  Move(name: 'Push-up', reps: '15', seconds: 45, rest: 30),
  Move(name: 'Reverse lunge', reps: '12 each', seconds: 45, rest: 30),
  Move(name: 'Plank', reps: '45 sec', seconds: 45, rest: 30),
  Move(name: 'Glute bridge', reps: '15', seconds: 45, rest: 30),
];
const _full_strength_b = <Move>[
  Move(name: 'Bulgarian split squat', reps: '10 each', seconds: 45, rest: 30),
  Move(name: 'Diamond push-up', reps: '12', seconds: 45, rest: 30),
  Move(name: 'Towel row', reps: '15', seconds: 45, rest: 30),
  Move(name: 'Hollow hold', reps: '30 sec', seconds: 30, rest: 30),
  Move(name: 'Superman hold', reps: '30 sec', seconds: 30, rest: 30),
];
const _full_strength_c = <Move>[
  Move(name: 'Jump squat', reps: '12', seconds: 40, rest: 30),
  Move(name: 'Pike push-up', reps: '10', seconds: 45, rest: 30),
  Move(name: 'Walking lunge', reps: '18 steps', seconds: 45, rest: 30),
  Move(name: 'Side plank', reps: '30 sec each', seconds: 30, rest: 30),
  Move(name: 'Calf raise', reps: '20', seconds: 40, rest: 20),
];
const _belly_burner_a = <Move>[
  Move(name: 'Crunches', reps: '25', seconds: 40, rest: 20),
  Move(name: 'Bicycle crunch', reps: '20', seconds: 40, rest: 20),
  Move(name: 'Leg raises', reps: '15', seconds: 40, rest: 20),
  Move(name: 'Russian twist', reps: '20', seconds: 40, rest: 20),
  Move(name: 'Plank', reps: '40 sec', seconds: 40, rest: 25),
];
const _belly_burner_b = <Move>[
  Move(name: 'Dead bug', reps: '12 each', seconds: 40, rest: 20),
  Move(name: 'Hollow hold', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Mountain climber', reps: '30 sec', seconds: 30, rest: 20),
  Move(name: 'Side plank', reps: '25 sec each', seconds: 30, rest: 20),
  Move(name: 'Crunches', reps: '30', seconds: 40, rest: 20),
];
const _desk_reset_a = <Move>[
  Move(name: 'Neck nod', reps: '10', seconds: 30, rest: 15),
  Move(name: 'Shoulder roll', reps: '15', seconds: 30, rest: 15),
  Move(name: 'Standing hip hinge', reps: '12', seconds: 40, rest: 15),
  Move(name: 'Wall push-up', reps: '12', seconds: 40, rest: 15),
  Move(name: 'Calf raise', reps: '15', seconds: 30, rest: 15),
];
const _desk_reset_b = <Move>[
  Move(name: 'Wall angels', reps: '12', seconds: 40, rest: 15),
  Move(name: 'Torso twist', reps: '10 each', seconds: 40, rest: 15),
  Move(name: 'Hamstring stretch', reps: '30 sec', seconds: 30, rest: 15),
  Move(name: 'Cat cow', reps: '10', seconds: 40, rest: 15),
  Move(name: 'Shoulder shrug', reps: '15', seconds: 30, rest: 15),
];

final plans = <Plan>[
  _build(
    id: 'easy-starter',
    name: 'Easy Starter',
    rank: 'E',
    line: 'Two weeks to a habit. Twenty minutes, no equipment.',
    image: 'assets/plans/abs-beginner.webp',
    days: 14,
    templates: [_easy_starter_a, _easy_starter_b, _easy_starter_c],
  ),
  _build(
    id: 'build-muscle',
    name: 'Build Muscle',
    rank: 'C',
    line: 'Four weeks of pushing, pulling and legs.',
    image: 'assets/plans/shoulder-back.webp',
    days: 28,
    templates: [_build_muscle_a, _build_muscle_b, _build_muscle_c],
  ),
  _build(
    id: 'hard-beast',
    name: 'Hard Beast',
    rank: 'A',
    line: 'Thirty days. Five sessions a week, no shortcuts.',
    image: 'assets/plans/hiit-burner.webp',
    days: 30,
    templates: [_hard_beast_a, _hard_beast_b, _hard_beast_c],
  ),
  _build(
    id: 'butt-beginner',
    name: 'Butt Beginner',
    rank: 'E',
    line: 'Two weeks of glutes and legs, nothing fancy.',
    image: 'assets/plans/abs-beginner.webp',
    days: 14,
    templates: [_butt_beginner_a, _butt_beginner_b],
  ),
  _build(
    id: 'butt-intermediate',
    name: 'Butt Intermediate',
    rank: 'C',
    line: 'Three weeks. The hips start doing the work.',
    image: 'assets/plans/abs-advanced.webp',
    days: 21,
    templates: [_butt_intermediate_a, _butt_intermediate_b],
  ),
  _build(
    id: 'butt-advanced',
    name: 'Butt Advanced',
    rank: 'A',
    line: 'Four weeks. Heavy legs, honest rest.',
    image: 'assets/plans/leg-advanced.webp',
    days: 28,
    templates: [_butt_advanced_a, _butt_advanced_b],
  ),
  _build(
    id: 'chest-advanced',
    name: 'Chest Advanced',
    rank: 'A',
    line: 'Four weeks of push volume with real rest.',
    image: 'assets/plans/chest-advanced.webp',
    days: 28,
    templates: [_chest_advanced_a, _chest_advanced_b],
  ),
  _build(
    id: 'leg-advanced',
    name: 'Leg Advanced',
    rank: 'A',
    line: 'Three weeks. The day after, walk slowly.',
    image: 'assets/plans/leg-advanced.webp',
    days: 21,
    templates: [_leg_advanced_a, _leg_advanced_b],
  ),
  _build(
    id: 'shoulder-back',
    name: 'Shoulder & Back',
    rank: 'B',
    line: 'Two weeks. Posture first, strength second.',
    image: 'assets/plans/shoulder-back.webp',
    days: 14,
    templates: [_shoulder_back_a, _shoulder_back_b],
  ),
  _build(
    id: 'hiit-burner',
    name: 'HIIT Fat Burner',
    rank: 'B',
    line: 'Two weeks. Short, ugly, effective.',
    image: 'assets/plans/hiit-burner.webp',
    days: 14,
    templates: [_hiit_burner_a, _hiit_burner_b],
  ),
  _build(
    id: 'bodyweight-burner',
    name: 'Bodyweight Burner',
    rank: 'C',
    line: 'Three weeks. No equipment, no excuses.',
    image: 'assets/plans/bodyweight-burner.webp',
    days: 21,
    templates: [_bodyweight_burner_a, _bodyweight_burner_b],
  ),
  _build(
    id: 'mobility-neck',
    name: 'Mobility & Neck',
    rank: 'E',
    line: 'Two weeks. Ten quiet minutes for the desk body.',
    image: 'assets/plans/mobility-neck.webp',
    days: 14,
    templates: [_mobility_neck_a, _mobility_neck_b],
  ),
  _build(
    id: 'core-crusher',
    name: 'Core Crusher',
    rank: 'C',
    line: 'Three weeks of planks, crunches and dead bugs.',
    image: 'assets/plans/core-crusher.webp',
    days: 21,
    templates: [_core_crusher_a, _core_crusher_b],
  ),
  _build(
    id: 'arms-chest',
    name: 'Arms & Chest',
    rank: 'B',
    line: 'Three weeks. Push volume and curls.',
    image: 'assets/plans/arms-chest.webp',
    days: 21,
    templates: [_arms_chest_a, _arms_chest_b],
  ),
  _build(
    id: 'back-builder',
    name: 'Back Builder',
    rank: 'B',
    line: 'Three weeks. Rows, pulls and holds.',
    image: 'assets/plans/back-builder.webp',
    days: 21,
    templates: [_back_builder_a, _back_builder_b],
  ),
  _build(
    id: 'cardio-blast',
    name: 'Cardio Blast',
    rank: 'C',
    line: 'Two weeks. Fifteen minutes, heart rate up.',
    image: 'assets/plans/cardio-blast.webp',
    days: 14,
    templates: [_cardio_blast_a, _cardio_blast_b],
  ),
  _build(
    id: 'morning-mobility',
    name: 'Morning Mobility',
    rank: 'E',
    line: 'Two weeks. Ten quiet minutes before the day.',
    image: 'assets/plans/morning-mobility.webp',
    days: 14,
    templates: [_morning_mobility_a, _morning_mobility_b],
  ),
  _build(
    id: 'full-strength',
    name: 'Full Body Strength',
    rank: 'A',
    line: 'Four weeks. Push, pull, legs, core.',
    image: 'assets/plans/full-strength.webp',
    days: 28,
    templates: [_full_strength_a, _full_strength_b, _full_strength_c],
  ),
  _build(
    id: 'belly-burner',
    name: 'Belly Burner',
    rank: 'D',
    line: 'Three weeks. Short core sessions.',
    image: 'assets/plans/belly-burner.webp',
    days: 21,
    templates: [_belly_burner_a, _belly_burner_b],
  ),
  _build(
    id: 'desk-reset',
    name: 'Desk Reset',
    rank: 'E',
    line: 'Two weeks for the body that sits all day.',
    image: 'assets/plans/desk-reset.webp',
    days: 14,
    templates: [_desk_reset_a, _desk_reset_b],
  ),
];

/// The suggested workout, laid out as one set at a time: push-ups set 1, rest,
/// squats set 1, rest … and then set 2 of everything, and so on.
PlanDay aiDay(List<AiMove> moves) {
  final session = <Move>[];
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

/// The picture a day card wears: the plan's own cover first, then the rest.
String dayCover(Plan plan, int index) {
  final extras = <String>[
    'assets/plans/abs-advanced.webp',
    'assets/plans/chest-advanced.webp',
    'assets/plans/leg-advanced.webp',
    'assets/plans/booty-shaping.webp',
    'assets/plans/dumbbell-back.webp',
    'assets/plans/bodyweight-burner.webp',
    'assets/plans/mobility-neck.webp',
  ];
  if (index == 0 && plan.image != null) return plan.image!;
  return extras[(index + plan.id.length) % extras.length];
}

/// Which of the six focuses a plan belongs to. Kept here, next to the plans,
/// so every screen reads the same answer and a plan never borrows another
/// plan's focus.
const planFocus = <String, String>{
  'easy-starter': 'full-body',
  'build-muscle': 'full-body',
  'hard-beast': 'full-body',
  'butt-beginner': 'butt-leg',
  'butt-intermediate': 'butt-leg',
  'butt-advanced': 'butt-leg',
  'chest-advanced': 'chest',
  'leg-advanced': 'butt-leg',
  'shoulder-back': 'shoulder',
  'hiit-burner': 'full-body',
  'bodyweight-burner': 'full-body',
  'mobility-neck': 'shoulder',
  'core-crusher': 'abs',
  'arms-chest': 'arm',
  'back-builder': 'shoulder',
  'cardio-blast': 'full-body',
  'morning-mobility': 'full-body',
  'full-strength': 'full-body',
  'belly-burner': 'abs',
  'desk-reset': 'shoulder',
  'ai-plan': 'full-body',
};

/// The focus id for a plan: one of full-body, abs, arm, butt-leg, chest,
/// shoulder.
String focusOf(Plan plan) => planFocus[plan.id] ?? 'full-body';

/// The name a person reads for a focus id.
String focusLabel(String id) {
  switch (id) {
    case 'abs':
      return 'Abs';
    case 'arm':
      return 'Arm';
    case 'butt-leg':
      return 'Butt & Leg';
    case 'chest':
      return 'Chest';
    case 'shoulder':
      return 'Shoulder';
    default:
      return 'Full Body';
  }
}

/// The cover picture for a focus, used when a plan has no cover of its own.
String focusCover(String id) {
  switch (id) {
    case 'abs':
      return 'assets/plans/abs-advanced.webp';
    case 'arm':
      return 'assets/plans/arms-chest.webp';
    case 'butt-leg':
      return 'assets/plans/leg-advanced.webp';
    case 'chest':
      return 'assets/plans/chest-advanced.webp';
    case 'shoulder':
      return 'assets/plans/shoulder-back.webp';
    default:
      return 'assets/plans/full-strength.webp';
  }
}
