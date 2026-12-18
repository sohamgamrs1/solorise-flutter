import 'dart:async';

import 'package:flutter/material.dart';

import '../data/settings_store.dart';
import '../data/move_art.dart';
import '../data/voice.dart';
import '../data/workout_store.dart';
import '../models/workout.dart';
import '../theme/app_theme.dart';

/// The session: one movement at a time, with rest between. The ring is drawn
/// from a single animation controller, so the timer costs one repaint a frame.
class WorkoutPlayerScreen extends StatefulWidget {
  const WorkoutPlayerScreen({super.key, required this.plan, required this.dayIndex});

  final Plan plan;
  final int dayIndex;

  @override
  State<WorkoutPlayerScreen> createState() => _WorkoutPlayerScreenState();
}

class _WorkoutPlayerScreenState extends State<WorkoutPlayerScreen>
    with SingleTickerProviderStateMixin {
  late final PlanDay _day = widget.plan.days[widget.dayIndex];
  late final AnimationController _ticker = AnimationController(vsync: this);
  Timer? _second;

  int _step = 0;
  bool _resting = false;
  bool _paused = false;
  bool _finished = false;
  int _gap = 0;
  VoidCallback? _pending;
  bool _waiting = false;
  int _left = 0;
  int _total = 1;

  Move get _move => _day.moves[_step];
  bool get _isLast => _step == _day.moves.length - 1;

  @override
  void initState() {
    super.initState();
    _startStep(0, resting: false);
  }

  @override
  void dispose() {
    _second?.cancel();
    Voice.stop();
    _ticker.dispose();
    super.dispose();
  }

  void _speak(bool resting, Move move) {
    if (!SettingsScope.of(context).voiceCoach) return;
    if (resting) {
      Voice.rest();
    } else {
      Voice.move(move.name);
    }
  }

  void _startStep(int index, {required bool resting, int? restSeconds}) {
    setState(() {
      _step = index;
      _resting = resting;
      _total = resting ? (restSeconds ?? _move.rest) : _move.seconds;
      if (_total < 1) _total = 1;
      _left = _total;
      _paused = false;
    });

    _ticker
      ..stop()
      ..duration = Duration(seconds: _total)
      ..value = 0
      ..forward();

    _speak(resting, _day.moves[index]);

    _second?.cancel();
    _second = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_paused) return;
      setState(() => _left -= 1);
      if (_left <= 0) {
        timer.cancel();
        _advance();
      }
    });
  }

  void _pauseThen(VoidCallback next) {
    _pending = next;
    setState(() {
      _waiting = true;
      _gap = 5;
    });
    _second?.cancel();
    _second = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _gap -= 1);
      if (_gap <= 0) {
        timer.cancel();
        if (!mounted) return;
        setState(() => _waiting = false);
        _pending = null;
        next();
      }
    });
  }

  void _advance() {
    if (_waiting) return;
    if (_resting) {
      if (_isLast) {
        _finish();
        return;
      }
      _pauseThen(() => _startStep(_step + 1, resting: false));
      return;
    }
    if (_isLast) {
      _finish();
      return;
    }
    _pauseThen(() => _startStep(_step, resting: true));
  }

  Future<void> _finish() async {
    _second?.cancel();
    _ticker.stop();
    Voice.done();
    final workout = WorkoutScope.of(context);
    final now = DateTime.now();
    await workout.finishDay(widget.plan.id, '${now.year}-${now.month}-${now.day}');
    if (!mounted) return;
    setState(() => _finished = true);
  }

  void _togglePause() {
    if (_waiting) return;
    setState(() => _paused = !_paused);
    if (_paused) {
      _ticker.stop();
    } else {
      _ticker.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(widget.plan.image ?? 'assets/quests/workout.webp', fit: BoxFit.cover),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.canvas.withValues(alpha: 0.82),
                  AppColors.canvas.withValues(alpha: 0.94),
                  AppColors.canvas,
                ],
              ),
            ),
          ),
          SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: _finished ? _done() : _playing(),
        ),
      ),
        ],
      ),
    );
  }

  Future<void> _showAnatomy() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_day.moves[_step].name, style: AppType.display.copyWith(fontSize: 22)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Image.asset('assets/anatomy/front.webp', fit: BoxFit.contain, height: 220),
                ),
                Expanded(
                  child: Image.asset('assets/anatomy/back.webp', fit: BoxFit.contain, height: 220),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('COMMON MISTAKES', style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.2, color: AppColors.inkFaint)),
            const SizedBox(height: 8),
            ...['Rushing the movement', 'Letting the shoulders shrug up', 'Holding your breath'].map(
              (line) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    Icon(Icons.circle, size: 5, color: AppColors.accent),
                    const SizedBox(width: 8),
                    Expanded(child: Text(line, style: AppType.body.copyWith(fontSize: 12.5))),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _playing() {
    final phase = _resting ? 'REST' : 'NOW';
    final phaseColour = _resting ? AppColors.warn : AppColors.accent;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close_rounded),
            ),
            const Spacer(),
            Text(
              '${_step + 1} / ${_day.moves.length}',
              style: AppType.small.copyWith(fontSize: 12, color: AppColors.inkSoft),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            height: 96,
            width: double.infinity,
            child: Image.asset(
              'assets/workout/day-hero-${widget.dayIndex % 2 + 1}.webp',
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          phase,
          style: AppType.small.copyWith(fontSize: 10, letterSpacing: 2.4, color: phaseColour),
        ),
        const SizedBox(height: 8),
        Text(
          _resting ? 'Breathe' : _move.name,
          style: AppType.display.copyWith(fontSize: 30, height: 1.1),
        ),
        const SizedBox(height: 4),
        Text(
          _resting ? 'Next: ${_isLast ? 'last one' : _day.moves[_step + 1].name}' : _move.reps,
          style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft),
        ),
        const Spacer(),
        Center(
          child: SizedBox(
            width: 230,
            height: 230,
            child: AnimatedBuilder(
              animation: _ticker,
              builder: (context, _) {
                final value = (1 - _ticker.value).clamp(0.0, 1.0);
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 230,
                      height: 230,
                      child: CircularProgressIndicator(
                        value: value,
                        strokeWidth: 10,
                        backgroundColor: AppColors.panel3,
                        valueColor: AlwaysStoppedAnimation(phaseColour),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: SizedBox(
                            width: 96,
                            height: 96,
                            child: Image.asset(
                              moveArt(_day.moves[_step].name),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _waiting ? '$_gap' : '$_left',
                          style: AppType.display.copyWith(fontSize: 64, height: 1),
                        ),
                        Text(
                          _waiting ? 'get ready' : 'seconds',
                          style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkFaint),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const Spacer(),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 54,
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: AppColors.lineStrong),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
                  ),
                  onPressed: _togglePause,
                  child: Text(
                    _paused ? 'Resume' : 'Pause',
                    style: AppType.body.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 54,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
                  ),
                  onPressed: () {
                    // a tap while the five second gap runs means "now"
                    if (_waiting) {
                      final next = _pending;
                      _second?.cancel();
                      setState(() => _waiting = false);
                      _pending = null;
                      if (next != null) {
                        next();
                      } else {
                        _advance();
                      }
                      return;
                    }
                    _second?.cancel();
                    if (!_resting) {
                      // skipping the work still earns the rest, plus twenty seconds
                      _startStep(_step, resting: true, restSeconds: _move.rest + 20);
                      return;
                    }
                    _advance();
                  },
                  child: Text(
                    _waiting ? 'Now' : (_resting ? 'Skip rest' : 'Skip · +20s rest'),
                    style: AppType.body.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _done() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle_rounded, size: 64, color: AppColors.ok),
          const SizedBox(height: 16),
          Text('Day ${widget.dayIndex + 1} done', style: AppType.display.copyWith(fontSize: 26)),
          const SizedBox(height: 8),
          Text(
            '${_day.moves.length} movements, ${_day.minutes} minutes. '
            'Day ${widget.dayIndex + 2} opens tomorrow.',
            textAlign: TextAlign.center,
            style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: 220,
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ink,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
              ),
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Back to the plan',
                style: AppType.body.copyWith(fontWeight: FontWeight.w600, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
