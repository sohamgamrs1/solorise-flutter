/// What one movement asks of the body, and how to do it well.
///
/// The plans carry plain names ("Pike push-up", "Wall sit"), so the guide is
/// chosen by what the name says, with a calm generic card when nothing matches.
class MoveGuide {
  const MoveGuide({
    required this.focus,
    required this.howTo,
    required this.mistakes,
    required this.breathing,
  });

  final List<String> focus;
  final List<String> howTo;
  final List<({String title, String body})> mistakes;
  final List<String> breathing;
}

const _pushUp = MoveGuide(
  focus: ['Chest', 'Shoulders', 'Triceps', 'Core'],
  howTo: [
    'Hands under the shoulders, a little wider than the chest, fingers spread.',
    'Keep the body one straight line from head to heels, hips neither high nor low.',
    'Lower until the chest is a fist above the floor, then push back up.',
  ],
  mistakes: [
    (
      title: 'Hips sagging or piking',
      body: 'A sagging low back or a raised hip takes the work away from the chest. Squeeze the belly and the glutes so the body stays one plank.',
    ),
    (
      title: 'Elbows flared wide',
      body: 'Elbows out at ninety degrees press the shoulder joint. Keep them at about forty-five degrees from the body.',
    ),
    (
      title: 'Half reps',
      body: 'Going a quarter of the way down builds little. Lower fully, or move to an easier version such as the wall or knee push-up.',
    ),
  ],
  breathing: [
    'Breathe in as you lower the chest.',
    'Breathe out as you push back up.',
  ],
);

const _pikePushUp = MoveGuide(
  focus: ['Shoulders', 'Upper chest', 'Triceps'],
  howTo: [
    'Start in a push-up shape, then walk the feet in and lift the hips high, like an upside down V.',
    'Bend the elbows and lower the head towards the floor between the hands.',
    'Press back up until the arms are straight, keeping the hips high the whole time.',
  ],
  mistakes: [
    (
      title: 'Hips dropping',
      body: 'If the hips sink the movement turns into a normal push-up and the shoulders stop working. Keep the tailbone pointing up.',
    ),
    (
      title: 'Head too far forward',
      body: 'Lower the head to just in front of the hands, not past them, so the neck stays easy.',
    ),
  ],
  breathing: [
    'Breathe in on the way down.',
    'Breathe out as you press up.',
  ],
);

const _squat = MoveGuide(
  focus: ['Thighs', 'Glutes', 'Core'],
  howTo: [
    'Stand with the feet shoulder width apart, toes turned out a little.',
    'Push the hips back and bend the knees, as if sitting on a low chair.',
    'Go as low as is comfortable, then press through the whole foot to stand tall.',
  ],
  mistakes: [
    (
      title: 'Knees rolling inward',
      body: 'Let the knees travel over the toes, in line with the second toe. Do not let them fall in towards each other.',
    ),
    (
      title: 'Heels lifting',
      body: 'Rising on the toes puts the load on the knees. Keep the whole foot flat, or widen the stance a little.',
    ),
    (
      title: 'Rounding the back',
      body: 'Keep the chest open and the eyes forward so the spine stays long.',
    ),
  ],
  breathing: [
    'Breathe in as you sit down.',
    'Breathe out as you stand up.',
  ],
);

const _lunge = MoveGuide(
  focus: ['Thighs', 'Glutes', 'Balance'],
  howTo: [
    'Stand tall, then step back or forward into a long stride.',
    'Lower until both knees are bent to about ninety degrees, the back knee near the floor.',
    'Push through the front foot to come back to standing.',
  ],
  mistakes: [
    (
      title: 'Front knee past the toes',
      body: 'Take a longer step so the front shin stays close to upright and the knee is not loaded.',
    ),
    (
      title: 'Leaning forward',
      body: 'Keep the chest up and the ribs over the hips, otherwise the low back takes the work.',
    ),
    (
      title: 'Wobbling',
      body: 'Fix the eyes on one point and keep the step narrow, like walking a line.',
    ),
  ],
  breathing: [
    'Breathe in as you step and lower.',
    'Breathe out as you push back up.',
  ],
);

const _plank = MoveGuide(
  focus: ['Core', 'Shoulders', 'Back'],
  howTo: [
    'Forearms or hands under the shoulders, legs straight behind you.',
    'Squeeze the belly and the glutes so the body is one straight line.',
    'Hold, and keep breathing the whole time.',
  ],
  mistakes: [
    (
      title: 'Hips too high',
      body: 'A raised hip makes the hold easy but trains nothing. Lower until the body is level.',
    ),
    (
      title: 'Holding the breath',
      body: 'Holding the breath raises the pressure in the belly and ends the hold early. Keep breathing slowly.',
    ),
    (
      title: 'Head hanging down',
      body: 'Look at the floor a little in front of the hands so the neck stays in line with the spine.',
    ),
  ],
  breathing: [
    'Breathe in and out slowly and evenly through the hold.',
    'Never hold the breath to last longer.',
  ],
);

const _sidePlank = MoveGuide(
  focus: ['Side core', 'Shoulders', 'Hips'],
  howTo: [
    'Lie on one side, elbow under the shoulder, legs stacked.',
    'Lift the hips so the body is one straight line from head to feet.',
    'Hold, then change sides.',
  ],
  mistakes: [
    (
      title: 'Hips sinking',
      body: 'Keep pushing the hip up towards the ceiling so the waist does not sag.',
    ),
    (
      title: 'Leaning forward or back',
      body: 'Stay stacked like a wall, shoulder over elbow and hip over hip.',
    ),
  ],
  breathing: [
    'Breathe in and out slowly, without losing the line.',
  ],
);

const _core = MoveGuide(
  focus: ['Core', 'Lower belly'],
  howTo: [
    'Lie on the back, knees bent or legs long, depending on the movement.',
    'Press the low back gently into the floor and lift with the belly, not the neck.',
    'Move slowly, and stop the set while the form is still clean.',
  ],
  mistakes: [
    (
      title: 'Pulling on the neck',
      body: 'Hands behind the head should only support it. Let the belly do the lifting.',
    ),
    (
      title: 'Rushing',
      body: 'Speed brings the hip flexors in and takes the work off the abs. Slow down.',
    ),
    (
      title: 'Back arching off the floor',
      body: 'If the low back lifts, bend the knees more or lift the legs less high.',
    ),
  ],
  breathing: [
    'Breathe out as you lift or crunch.',
    'Breathe in as you lower.',
  ],
);

const _gluteBridge = MoveGuide(
  focus: ['Glutes', 'Hamstrings', 'Core'],
  howTo: [
    'Lie on the back, knees bent, feet flat and close to the hips.',
    'Press through the heels and lift the hips until the body is a straight line from knees to shoulders.',
    'Squeeze the glutes at the top, then lower slowly.',
  ],
  mistakes: [
    (
      title: 'Arching the low back',
      body: 'Lift only as high as the glutes allow. The ribs stay down and the belly stays tight.',
    ),
    (
      title: 'Pushing through the toes',
      body: 'Weight belongs on the heels, otherwise the thighs take over from the glutes.',
    ),
  ],
  breathing: [
    'Breathe out as you lift the hips.',
    'Breathe in as you lower.',
  ],
);

const _superman = MoveGuide(
  focus: ['Lower back', 'Glutes', 'Upper back'],
  howTo: [
    'Lie face down, arms reaching forward, legs long.',
    'Lift the arms, chest and legs a few inches off the floor.',
    'Hold for a breath, then lower slowly.',
  ],
  mistakes: [
    (
      title: 'Cranking the neck up',
      body: 'Keep the eyes on the floor and the neck long. The lift comes from the back, not the head.',
    ),
    (
      title: 'Lifting too high',
      body: 'A few inches is enough. Higher pinches the low back.',
    ),
  ],
  breathing: [
    'Breathe in before you lift.',
    'Breathe out slowly during the hold.',
  ],
);

const _cardio = MoveGuide(
  focus: ['Heart', 'Legs', 'Core'],
  howTo: [
    'Start at a pace you can hold with clean form.',
    'Keep the landing soft through the middle of the foot.',
    'Slow down or stop when the form gets loose.',
  ],
  mistakes: [
    (
      title: 'Landing heavy on the heels',
      body: 'Land quietly and softly, knees a little bent, to spare the joints.',
    ),
    (
      title: 'Going flat out from the first second',
      body: 'Start easier than you think you need, and hold the pace.',
    ),
    (
      title: 'Holding the breath',
      body: 'Breathe with the rhythm of the movement, never against it.',
    ),
  ],
  breathing: [
    'Breathe in through the nose, out through the mouth, in time with the steps.',
    'If you cannot speak a short sentence, slow down.',
  ],
);

const _raise = MoveGuide(
  focus: ['Shoulders', 'Upper back'],
  howTo: [
    'Stand tall with a soft knee and the belly gently tight.',
    'Lift the arms out to the sides or forward, up to shoulder height only.',
    'Lower slowly, as if pushing the floor away.',
  ],
  mistakes: [
    (
      title: 'Raising above the shoulders',
      body: 'Going higher squeezes the shoulder joint. Stop at shoulder height.',
    ),
    (
      title: 'Shrugging',
      body: 'Keep the shoulders down and away from the ears through the whole movement.',
    ),
    (
      title: 'Swinging the arms',
      body: 'Slow and controlled beats fast. If you need momentum, the weight or the range is too much.',
    ),
  ],
  breathing: [
    'Breathe out as you raise the arms.',
    'Breathe in as you lower them.',
  ],
);

const _row = MoveGuide(
  focus: ['Back', 'Biceps', 'Shoulders'],
  howTo: [
    'Hinge at the hips with a long back, arms hanging down.',
    'Pull the elbows back past the ribs and squeeze the shoulder blades.',
    'Lower slowly until the arms are straight again.',
  ],
  mistakes: [
    (
      title: 'Rounding the back',
      body: 'Keep the chest open and the back flat. If it rounds, hinge less deep.',
    ),
    (
      title: 'Pulling with the arms only',
      body: 'Start the pull from the shoulder blades, then let the arms finish.',
    ),
  ],
  breathing: [
    'Breathe out as you pull.',
    'Breathe in as you lower.',
  ],
);

const _hinge = MoveGuide(
  focus: ['Hamstrings', 'Glutes', 'Lower back'],
  howTo: [
    'Stand with the feet hip width, knees soft.',
    'Push the hips back and let the chest travel forward, back long and flat.',
    'Stop when the hamstrings feel stretched, then drive the hips forward to stand.',
  ],
  mistakes: [
    (
      title: 'Bending the knees into a squat',
      body: 'The hips go back, not down. The shins stay close to upright.',
    ),
    (
      title: 'Rounding the spine',
      body: 'Keep the chest proud and the neck in line. Round only when the set is done.',
    ),
  ],
  breathing: [
    'Breathe in as the hips go back.',
    'Breathe out as you stand tall.',
  ],
);

const _birdDog = MoveGuide(
  focus: ['Core', 'Lower back', 'Balance'],
  howTo: [
    'Start on hands and knees, wrists under shoulders, knees under hips.',
    'Reach one arm forward and the opposite leg back, both long and level.',
    'Hold for a breath, then swap sides slowly.',
  ],
  mistakes: [
    (
      title: 'Hips tipping',
      body: 'Keep the belt line level, as if a cup of water sat on the low back.',
    ),
    (
      title: 'Lifting the leg too high',
      body: 'Stop at hip height. Higher arches the low back.',
    ),
  ],
  breathing: [
    'Breathe out as you reach out.',
    'Breathe in as you come back.',
  ],
);

const _wallSit = MoveGuide(
  focus: ['Thighs', 'Glutes'],
  howTo: [
    'Lean the back on a wall and walk the feet out.',
    'Slide down until the knees are bent to about ninety degrees.',
    'Hold, with the whole back flat on the wall.',
  ],
  mistakes: [
    (
      title: 'Knees past the toes',
      body: 'Move the feet further out so the knees stay over the ankles.',
    ),
    (
      title: 'Hands on the thighs',
      body: 'Keep the hands off the legs, so the legs really hold the body.',
    ),
  ],
  breathing: [
    'Breathe in and out slowly and evenly through the hold.',
  ],
);

const _calf = MoveGuide(
  focus: ['Calves', 'Ankles'],
  howTo: [
    'Stand tall, feet hip width, holding a wall if you need balance.',
    'Rise onto the balls of the feet as high as is comfortable.',
    'Lower slowly until the heels touch the floor.',
  ],
  mistakes: [
    (
      title: 'Bouncing',
      body: 'Small bounces use the tendon like a spring. Rise and lower under control.',
    ),
    (
      title: 'Rolling onto the little toes',
      body: 'Push through the big toe side so the ankle stays straight.',
    ),
  ],
  breathing: [
    'Breathe out as you rise.',
    'Breathe in as you lower.',
  ],
);

const _mobility = MoveGuide(
  focus: ['Neck', 'Shoulders', 'Spine'],
  howTo: [
    'Move slowly into the stretch and stop before anything pinches.',
    'Hold where you feel a gentle pull, never pain.',
    'Keep breathing and keep the shoulders soft.',
  ],
  mistakes: [
    (
      title: 'Bouncing into the stretch',
      body: 'Bouncing tightens the muscle instead of lengthening it. Hold still.',
    ),
    (
      title: 'Pushing into pain',
      body: 'A stretch should feel like a pull, not a sharp pain. Ease back if it does.',
    ),
    (
      title: 'Holding the breath',
      body: 'Slow breathing is what lets the muscle let go.',
    ),
  ],
  breathing: [
    'Breathe in through the nose for a slow count of four.',
    'Breathe out for a slow count of six, and let the stretch deepen a little.',
  ],
);

const _march = MoveGuide(
  focus: ['Heart', 'Hips', 'Core'],
  howTo: [
    'Stand tall and march on the spot, lifting the knees to hip height.',
    'Swing the arms naturally with the legs.',
    'Keep the pace easy enough to talk through.',
  ],
  mistakes: [
    (
      title: 'Slouching',
      body: 'Stand tall, ribs over hips, eyes forward.',
    ),
    (
      title: 'Stomping',
      body: 'Land softly through the whole foot.',
    ),
  ],
  breathing: [
    'Breathe evenly, in through the nose and out through the mouth.',
  ],
);

const _generic = MoveGuide(
  focus: ['Full body', 'Core'],
  howTo: [
    'Set up so the body feels steady before the first rep.',
    'Move slowly, and keep the belly gently tight.',
    'Stop the set while the form is still clean.',
  ],
  mistakes: [
    (
      title: 'Rushing the movement',
      body: 'Slow, controlled reps build more than fast ones.',
    ),
    (
      title: 'Holding the breath',
      body: 'Keep breathing with the movement.',
    ),
  ],
  breathing: [
    'Breathe out on the effort.',
    'Breathe in on the way back.',
  ],
);

/// The guide for a movement, chosen by what its name says.
MoveGuide guideFor(String name) {
  final key = name.toLowerCase();

  if (key.contains('side arm') || key.contains('lateral raise') || key.contains('front raise')) {
    return _raise;
  }
  if (key.contains('arm circle') || key.contains('scissor') || key.contains('torso twist')) {
    return _mobility;
  }
  if (key.contains('pike push') || key.contains('handstand')) return _pikePushUp;
  if (key.contains('push-up') || key.contains('push up') || key.contains('pushup')) {
    return _pushUp;
  }
  if (key.contains('dip')) return _pushUp;
  if (key.contains('side plank')) return _sidePlank;
  if (key.contains('plank')) return _plank;
  if (key.contains('crunch') ||
      key.contains('leg raise') ||
      key.contains('hollow') ||
      key.contains('sit-up') ||
      key.contains('dead bug') ||
      key.contains('bicycle')) {
    return _core;
  }
  if (key.contains('glute bridge') || key.contains('hip thrust') || key.contains('booty')) {
    return _gluteBridge;
  }
  if (key.contains('superman') || key.contains('snow angel') || key.contains('y-raise') || key.contains('prone y')) {
    return _superman;
  }
  if (key.contains('row') || key.contains('rhomboid') || key.contains('pull')) return _row;
  if (key.contains('deadlift') || key.contains('hip hinge') || key.contains('good morning')) {
    return _hinge;
  }
  if (key.contains('bird dog')) return _birdDog;
  if (key.contains('wall sit')) return _wallSit;
  if (key.contains('calf')) return _calf;
  if (key.contains('burpee') ||
      key.contains('mountain climber') ||
      key.contains('high knee') ||
      key.contains('jump') ||
      key.contains('cardio') ||
      key.contains('jack')) {
    return _cardio;
  }
  if (key.contains('lunge') || key.contains('split squat') || key.contains('sit-stand')) {
    return _lunge;
  }
  if (key.contains('squat')) return _squat;
  if (key.contains('march') || key.contains('jog') || key.contains('walk')) return _march;
  if (key.contains('stretch') ||
      key.contains('mobility') ||
      key.contains('neck') ||
      key.contains('cat cow') ||
      key.contains('rotation')) {
    return _mobility;
  }
  if (key.contains('curl') || key.contains('press') || key.contains('raise') || key.contains('shrug')) {
    return _raise;
  }
  return _generic;
}
