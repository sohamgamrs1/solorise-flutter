import 'dart:async';

import 'package:flutter/material.dart';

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
    _ticker.dispose();
    super.dispose();
  }

  void _startStep(int index, {required bool resting}) {
    setState(() {
      _step = index;
      _resting = resting;
      _total = resting ? _move.rest : _move.seconds;
      _left = _total;
    });

    _ticker
      ..stop()
      ..duration = Duration(seconds: _total)
      ..value = 0
      ..forward();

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

  void _advance() {
    if (_resting) {
      // rest is over: next movement
      if (_isLast) {
        _finish();
        return;
      }
      _startStep(_step + 1, resting: false);
      return;
    }
    // a movement is over: rest, unless it is the last one
    if (_isLast) {
      _finish();
      return;
    }
    _startStep(_step, resting: true);
  }

  Future<void> _finish() async {
    _second?.cancel();
    _ticker.stop();
    final workout = WorkoutScope.of(context);
    final now = DateTime.now();
    await workout.finishDay(widget.plan.id, '${now.year}-${now.month}-${now.day}');
    if (!mounted) return;
    setState(() => _finished = true);
  }

  void _togglePause() {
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
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: _finished ? _done() : _playing(),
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
        const SizedBox(height: 10),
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
                        Text(
                          '$_left',
                          style: AppType.display.copyWith(fontSize: 64, height: 1),
                        ),
                        Text(
                          'seconds',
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
                    side: const BorderSide(color: AppColors.lineStrong),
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
                    _second?.cancel();
                    _advance();
                  },
                  child: Text(
                    _resting ? 'Skip rest' : 'Next',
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
          const Icon(Icons.check_circle_rounded, size: 64, color: AppColors.ok),
          const SizedBox(height: 16),
          Text('Session done', style: AppType.display.copyWith(fontSize: 26)),
          const SizedBox(height: 8),
          Text(
            'Tomorrow opens after midnight.',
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
