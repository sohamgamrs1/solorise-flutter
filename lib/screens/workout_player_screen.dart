import 'dart:async';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

import '../data/exercise_guide.dart';
import '../data/move_art.dart';
import '../data/notify.dart';
import '../data/settings_store.dart';
import '../data/store.dart';
import '../data/voice.dart';
import '../data/workout_store.dart';
import '../models/workout.dart';
import '../theme/app_theme.dart';

/// The session, laid out like the reference app: the movement fills the top,
/// the name and the clock sit under it, three controls at the bottom, and rest
/// takes the whole lower half in the accent colour.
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
  Move? get _nextMove => _isLast ? null : _day.moves[_step + 1];

  int _ready = 5;
  Timer? _readyTimer;
  bool _greeted = false;

  final AudioPlayer _music = AudioPlayer();
  String _musicPath = '';

  @override
  void initState() {
    super.initState();
    _readyTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() => _ready -= 1);
      if (_ready <= 0) {
        timer.cancel();
        _startStep(0, resting: false);
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // the countdown gets a voice too, once, and only when the coach is on
    if (_greeted) return;
    _greeted = true;
    if (SettingsScope.of(context).voiceCoach) Voice.ready();
  }

  @override
  void dispose() {
    _readyTimer?.cancel();
    _second?.cancel();
    _music.dispose();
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
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _left -= 1);
      if (_left <= 0) {
        timer.cancel();
        _advance();
      }
    });
  }

  /// The five second breath the app has always had, between one step and the next.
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

  void _runPendingNow() {
    final next = _pending;
    _second?.cancel();
    setState(() => _waiting = false);
    _pending = null;
    if (next != null) {
      next();
    } else {
      _advance();
    }
  }

  Future<void> _finish() async {
    _second?.cancel();
    _ticker.stop();
    Voice.done();
    final workout = WorkoutScope.of(context);
    final now = DateTime.now();
    await workout.finishDay(
      widget.plan.id,
      '${now.year}-${now.month}-${now.day}',
      name: widget.plan.name,
      minutes: _day.minutes,
      dayIndex: widget.dayIndex,
    );
    if (mounted) {
      final store = StoreScope.of(context);
      await store.recordWorkoutDay();
      // a boss pays a freezer, the rest pay the day
      if (widget.plan.id.startsWith('boss-')) {
        await store.addFreezer();
        await Notify.dayKept(store.streak, store.cleared);
      } else {
        await Notify.dayKept(store.streak, store.cleared);
      }
    }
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

  void _previous() {
    _second?.cancel();
    if (_step == 0) {
      _startStep(0, resting: false);
      return;
    }
    _startStep(_step - 1, resting: false);
  }

  void _next() {
    if (_waiting) {
      _runPendingNow();
      return;
    }
    _second?.cancel();
    if (_resting) {
      _advance();
      return;
    }
    _advance();
  }

  Future<void> _editRest() async {
    final value = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: AppColors.canvas,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Rest time', style: AppType.display.copyWith(fontSize: 22)),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [10, 15, 20, 30, 45, 60].map((seconds) {
                return GestureDetector(
                  onTap: () => Navigator.pop(context, seconds),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _move.rest == seconds ? AppColors.accent : AppColors.line,
                      ),
                    ),
                    child: Text('$seconds s', style: AppType.body.copyWith(fontSize: 13)),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );

    if (value != null && mounted) {
      _startStep(_step, resting: true, restSeconds: value);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return _done();
    if (_ready > 0) return _readyScreen();
    return _resting ? _rest() : _playing();
  }

  // ── the movement ────────────────────────────────────────────────────────────

  Widget _playing() {
    final progress = _total == 0 ? 0.0 : (1 - (_left / _total)).clamp(0.0, 1.0);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              flex: 46,
              child: Stack(
                children: [
                  Container(
                    width: double.infinity,
                    color: AppColors.panel2,
                    child: Center(
                      child: _art(),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 10,
                    child: _round(
                      Icons.arrow_back_rounded,
                      () => Navigator.pop(context),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 10,
                    child: Row(
                      children: [
                        _round(Icons.ondemand_video_rounded, _showAnatomy),
                        const SizedBox(width: 8),
                        _round(Icons.music_note_rounded, _musicSheet),
                        const SizedBox(width: 8),
                        _round(Icons.settings_rounded, _sessionSheet),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      height: 3,
                      color: AppColors.panel3,
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: progress,
                        child: Container(color: AppColors.accent),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 54,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(
                          child: Text(
                            _move.name.toUpperCase(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppType.display.copyWith(fontSize: 17, letterSpacing: 0.4),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: _showAnatomy,
                          child: Icon(
                            Icons.help_outline_rounded,
                            size: 17,
                            color: AppColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      _waiting ? '0:0$_gap' : _clock(_left),
                      style: AppType.display.copyWith(fontSize: 64, height: 1, letterSpacing: -2),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        _control(Icons.skip_previous_rounded, _previous, 58),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: _togglePause,
                            child: Container(
                              height: 58,
                              decoration: BoxDecoration(
                                color: AppColors.panel2,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                                size: 26,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        _control(Icons.skip_next_rounded, _next, 58),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── the rest ────────────────────────────────────────────────────────────────

  /// What fills the top of the page. Your own workout shows your own picture;
  /// if you never picked one, it stays empty on purpose.
  Widget _art() {
    if (widget.plan.id == 'ai-plan') {
      final mine = StoreScope.of(context).customPlanImage;
      if (mine == null) return const SizedBox.shrink();
      return Image.file(File(mine), fit: BoxFit.cover, errorBuilder: (context, error, stack) => Image.asset(moveArt(_move.name), fit: BoxFit.contain));
    }
    return Image.asset(moveArt(_move.name), fit: BoxFit.contain);
  }

  Widget _readyScreen() {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              flex: 46,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                      child: _art(),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 10,
                    child: _round(Icons.arrow_back_rounded, () => Navigator.pop(context)),
                  ),
                  Positioned(
                    right: 12,
                    top: 10,
                    child: Row(
                      children: [
                        _round(Icons.music_note_rounded, _musicSheet),
                        const SizedBox(width: 8),
                        _round(Icons.skip_next_rounded, () {
                          _readyTimer?.cancel();
                          setState(() => _ready = 0);
                          _startStep(0, resting: false);
                        }),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 54,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 10, 24, 22),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'READY TO GO!',
                      style: AppType.display.copyWith(
                        fontSize: 26,
                        letterSpacing: 0.6,
                        color: AppColors.accent,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _move.name.toUpperCase(),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: AppType.display.copyWith(fontSize: 17, letterSpacing: 0.4),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Day ${widget.dayIndex + 1} · ${_day.moves.length} movements',
                      style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: 132,
                      height: 132,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 132,
                            height: 132,
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 1, end: _ready / 5),
                              duration: const Duration(milliseconds: 600),
                              curve: Curves.easeOutCubic,
                              builder: (context, value, _) => CircularProgressIndicator(
                                value: value,
                                strokeWidth: 7,
                                backgroundColor: AppColors.panel3,
                                valueColor: AlwaysStoppedAnimation(AppColors.accent),
                              ),
                            ),
                          ),
                          Text(
                            '$_ready',
                            style: AppType.display.copyWith(fontSize: 44, height: 1),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'The first movement starts on its own.',
                      style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rest() {
    final next = _nextMove;

    return Scaffold(
      backgroundColor: AppColors.accent,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Container(
              color: AppColors.canvas,
              child: Column(
                children: [
                  SizedBox(
                    height: 190,
                    width: double.infinity,
                    child: Stack(
                      children: [
                        Center(
                          child: Image.asset(
                            moveArt(next?.name ?? _move.name),
                            fit: BoxFit.contain,
                          ),
                        ),
                        Positioned(
                          left: 12,
                          top: 10,
                          child: _round(Icons.arrow_back_rounded, _previous),
                        ),
                        Positioned(
                          right: 12,
                          top: 10,
                          child: Row(
                            children: [
                              _round(Icons.ondemand_video_rounded, _showAnatomy),
                              const SizedBox(width: 8),
                              _round(Icons.music_note_rounded, _musicSheet),
                              const SizedBox(width: 8),
                              _round(Icons.settings_rounded, _sessionSheet),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'NEXT ${_step + 2}/${_day.moves.length}',
                                style: AppType.small.copyWith(
                                  fontSize: 10,
                                  letterSpacing: 0.8,
                                  color: AppColors.inkSoft,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      (next?.name ?? 'Finish').toUpperCase(),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppType.display.copyWith(fontSize: 15),
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Icon(Icons.help_outline_rounded, size: 14, color: AppColors.inkSoft),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Text(
                          next == null ? '' : _clock(next.seconds),
                          style: AppType.display.copyWith(fontSize: 15),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 18, 24, 16),
                child: Column(
                  children: [
                    Text(
                      'REST',
                      style: AppType.small.copyWith(
                        fontSize: 12,
                        letterSpacing: 1.6,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      _waiting ? '0:0$_gap' : _clock(_left),
                      style: AppType.display.copyWith(
                        fontSize: 64,
                        height: 1,
                        letterSpacing: -2,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: _editRest,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Edit Rest Time',
                          style: AppType.body.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              _second?.cancel();
                              _startStep(_step, resting: true, restSeconds: _left + 20);
                            },
                            child: Container(
                              height: 54,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.22),
                                borderRadius: BorderRadius.circular(27),
                              ),
                              child: Text(
                                '+20s',
                                style: AppType.body.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: _waiting ? _runPendingNow : _advance,
                            child: Container(
                              height: 54,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(27),
                              ),
                              child: Text(
                                _waiting ? 'Now' : 'Skip',
                                style: AppType.body.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.accent,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── the finish ──────────────────────────────────────────────────────────────

  Widget _done() {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_rounded, size: 46, color: AppColors.accent),
              const SizedBox(height: 16),
              Text(
                'Day ${widget.dayIndex + 1} done',
                style: AppType.display.copyWith(fontSize: 26),
              ),
              const SizedBox(height: 8),
              Text(
                '${_day.moves.length} movements, ${_day.minutes} minutes. '
                'Day ${widget.dayIndex + 2} opens tomorrow.',
                textAlign: TextAlign.center,
                style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(27)),
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Close',
                    style: AppType.body.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── the small pieces ────────────────────────────────────────────────────────

  Widget _round(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.panel3,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 18, color: AppColors.inkSoft),
      ),
    );
  }

  Widget _control(IconData icon, VoidCallback onTap, double size) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: AppColors.panel2,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon, size: 24, color: AppColors.ink),
      ),
    );
  }

  static String _clock(int seconds) {
    final value = seconds < 0 ? 0 : seconds;
    final minutes = value ~/ 60;
    final rest = (value % 60).toString().padLeft(2, '0');
    return '$minutes:$rest';
  }

  /// The gear: the coach's voice, the music, and the rest this session needs.
  void _sessionSheet() {
    final settings = SettingsScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.panel2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheet) => StatefulBuilder(
        builder: (context, setSheet) => SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('This session', style: AppType.display.copyWith(fontSize: 17)),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () async {
                    final next = !settings.voiceCoach;
                    await settings.set(voiceCoach: next);
                    setSheet(() {});
                    if (next) Voice.ready();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.panel3,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.record_voice_over_rounded, size: 17, color: AppColors.accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Coach voice',
                            style: AppType.body.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(
                          settings.voiceCoach ? 'ON' : 'OFF',
                          style: AppType.small.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: settings.voiceCoach ? AppColors.accent : AppColors.inkFaint,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () {
                    Navigator.pop(sheet);
                    _musicSheet();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                    decoration: BoxDecoration(
                      color: AppColors.panel3,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.music_note_rounded, size: 17, color: AppColors.accent),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Music',
                            style: AppType.body.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Icon(Icons.chevron_right_rounded, size: 17, color: AppColors.inkFaint),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'The voice reads each movement and each rest. The music keeps playing under it.',
                  style: AppType.small.copyWith(fontSize: 10.5, height: 1.4, color: AppColors.inkFaint),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// The music a person brought: pick a track, or stop the one playing.
  void _musicSheet() {
    final store = StoreScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.panel2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheet) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Music for this session', style: AppType.display.copyWith(fontSize: 17)),
                const SizedBox(height: 12),
                if (store.musicTracks.isEmpty)
                  Text(
                    'No tracks yet. Add one from Workout music on the workout page.',
                    style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
                  )
                else
                  ...store.musicTracks.map((track) {
                    final path = track['path'] ?? '';
                    final playing = _musicPath == path;
                    return GestureDetector(
                      onTap: () {
                        Navigator.pop(sheet);
                        _playMusic(path);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                        decoration: BoxDecoration(
                          color: AppColors.panel3,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: playing ? AppColors.accent : AppColors.line),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              playing ? Icons.pause_circle_filled_rounded : Icons.play_circle_fill_rounded,
                              size: 17,
                              color: AppColors.accent,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                track['name'] ?? 'Track',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppType.body.copyWith(fontSize: 12.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                if (_musicPath.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(sheet);
                      _playMusic(_musicPath);
                    },
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Row(
                        children: [
                          Icon(Icons.volume_off_rounded, size: 15, color: AppColors.inkFaint),
                          const SizedBox(width: 6),
                          Text(
                            'Turn the music off',
                            style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkFaint),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _playMusic(String path) async {
    try {
      if (_musicPath == path) {
        await _music.stop();
        if (mounted) setState(() => _musicPath = '');
        return;
      }
      await _music.setVolume(0.5);
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setSource(DeviceFileSource(path));
      await _music.resume();
      if (mounted) setState(() => _musicPath = path);
    } catch (_) {
      // a track that will not play must never stop the session
      if (mounted) setState(() => _musicPath = '');
    }
  }

  /// The guide for the movement in front of you: what it works, how to do it,
  /// and the mistakes worth avoiding.
  Future<void> _showAnatomy() async {
    final guide = guideFor(_move.name);
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.86,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
          children: [
            Text(_move.name.toUpperCase(), style: AppType.display.copyWith(fontSize: 20)),
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(Icons.schedule_rounded, size: 14, color: AppColors.accent),
                const SizedBox(width: 5),
                Text(
                  '${_move.seconds} seconds · ${_move.reps}',
                  style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkSoft),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Image.asset(
                    'assets/anatomy/front.webp',
                    fit: BoxFit.contain,
                    height: 190,
                    errorBuilder: (context, error, stack) => const SizedBox(height: 190),
                  ),
                ),
                Expanded(
                  child: Image.asset(
                    'assets/anatomy/back.webp',
                    fit: BoxFit.contain,
                    height: 190,
                    errorBuilder: (context, error, stack) => const SizedBox(height: 190),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _guideLabel('FOCUS AREA'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: guide.focus.map((area) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.panel2,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                      ),
                      const SizedBox(width: 6),
                      Text(area, style: AppType.body.copyWith(fontSize: 11.5)),
                    ],
                  ),
                );
              }).toList(),
            ),
            _guideLabel('HOW TO DO IT'),
            ...guide.howTo.asMap().entries.map((entry) {
              return _guideStep('${entry.key + 1}', entry.value);
            }),
            _guideLabel('COMMON MISTAKES'),
            ...guide.mistakes.map((mistake) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.error_outline_rounded, size: 14, color: AppColors.warn),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            mistake.title,
                            style: AppType.body.copyWith(fontSize: 12.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: Text(
                        mistake.body,
                        style: AppType.small.copyWith(fontSize: 11.5, height: 1.45, color: AppColors.inkSoft),
                      ),
                    ),
                  ],
                ),
              );
            }),
            _guideLabel('BREATHING'),
            ...guide.breathing.map((line) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(color: AppColors.inkFaint, shape: BoxShape.circle),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        line,
                        style: AppType.body.copyWith(fontSize: 12, height: 1.45, color: AppColors.inkSoft),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 14),
            SizedBox(
              height: 48,
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () => Navigator.pop(sheetContext),
                child: Text(
                  'Close',
                  style: AppType.body.copyWith(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _guideLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Text(
        text,
        style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.4, color: AppColors.accent),
      ),
    );
  }

  Widget _guideStep(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 20,
            height: 20,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Text(
              number,
              style: AppType.small.copyWith(fontSize: 10, fontWeight: FontWeight.w600, color: AppColors.accent),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: AppType.body.copyWith(fontSize: 12, height: 1.45, color: AppColors.inkSoft),
            ),
          ),
        ],
      ),
    );
  }
}
