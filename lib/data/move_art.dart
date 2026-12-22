import 'workout_library.dart';

/// Which picture belongs to a movement. The plan data uses plain names, so the
/// picture is chosen by what the name says: first the 112-movement library,
/// then a small hand-drawn set, then a plain standing figure.
String moveArt(String name) {
  final key = name.toLowerCase();

  // 1. the library: "push up" finds 001_Chest_01_PushUp.webp
  final flat = key.replaceAll(RegExp(r'[^a-z]'), '');
  for (final item in workoutLibrary) {
    final libraryName = item.name.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    if (libraryName.length < 4) continue;
    if (flat.contains(libraryName)) return item.image;
  }

  // 2. a looser pass: the first word that is long enough to mean something
  for (final word in key.split(RegExp(r'[^a-z]+'))) {
    if (word.length < 4) continue;
    for (final item in workoutLibrary) {
      final libraryName = item.name.toLowerCase();
      if (libraryName.contains(word)) return item.image;
    }
  }

  // 3. the hand-drawn set for the odd ones
  if (key.contains('arm raise')) return 'assets/moves/arm-raises.webp';
  if (key.contains('arm scissor')) return 'assets/moves/arm-scissors.webp';
  if (key.contains('torso twist')) return 'assets/moves/torso-twist.webp';
  if (key.contains('toy soldier')) return 'assets/moves/toy-soldiers.webp';
  if (key.contains('rhomboid pull') || key.contains('towel row') || key.contains('backpack row')) {
    return 'assets/moves/rhomboid-pulls.webp';
  }
  if (key.contains('hip hinge') || key.contains('deadlift') || key.contains('sit-stand')) {
    return 'assets/moves/hip-hinge.webp';
  }
  if (key.contains('rhomboid') || key.contains('dead bug') || key.contains('bird dog')) {
    return 'assets/moves/reclined-rhomboid.webp';
  }
  if (key.contains('side arm') || key.contains('lateral')) return 'assets/moves/side-arm-raise.webp';
  if (key.contains('punch') || key.contains('hook')) return 'assets/moves/punches.webp';
  if (key.contains('shrug') || key.contains('shoulder tap')) return 'assets/moves/shoulder-shrugs.webp';
  if (key.contains('circle')) return 'assets/moves/arm-circles.webp';
  if (key.contains('nod')) return 'assets/moves/up-down-nods.webp';

  return 'assets/moves/arm-raises.webp';
}
