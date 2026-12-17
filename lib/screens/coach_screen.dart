import 'package:flutter/material.dart';

import '../data/ai.dart';
import '../data/coach.dart';
import '../data/kitchen_store.dart';
import '../data/settings_store.dart';
import '../data/store.dart';
import '../data/workout_store.dart';
import '../models/food.dart';
import '../theme/app_theme.dart';
import 'pro_sheet.dart';

/// The coach, as a conversation: a greeting, a few things it can do, and a box.
/// Pro only — the door is the same sheet the rest of the app uses.
class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key});

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _messages = <({bool fromCoach, String text})>[];
  bool _thinking = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_messages.isNotEmpty) return;
    final settings = SettingsScope.of(context);
    if (settings.pro) _greet();
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Coaching _local() {
    final store = StoreScope.of(context);
    final kitchen = KitchenScope.of(context);
    final workout = WorkoutScope.of(context);
    return CoachRules.build(
      name: store.name,
      streak: store.streak,
      level: store.level,
      cleared: store.cleared,
      total: store.total,
      food: Totals.of(kitchen.today),
      workouts: workout.totalDone,
      caloriesTarget: 2470,
    );
  }

  void _greet() {
    final store = StoreScope.of(context);
    final coaching = _local();
    setState(() {
      _messages.add((
        fromCoach: true,
        text: '${_hello()}${store.name.isEmpty ? '' : ' ${store.name}'}. '
            '${coaching.line}',
      ));
    });
  }

  static String _hello() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  Future<void> _send(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    setState(() {
      _messages.add((fromCoach: false, text: clean));
      _input.clear();
      _thinking = true;
    });
    _toBottom();

    final coaching = _local();
    String reply = coaching.moves.map((m) => '• ${m.title} — ${m.why}').join('\n');

    if (Ai.enabled) {
      final remote = await Ai.coach({'question': clean, 'streak': StoreScope.of(context).streak});
      if (remote.line != null) {
        reply = remote.line!;
        if (remote.moves != null && remote.moves!.isNotEmpty) {
          reply += '\n\n${remote.moves!.map((m) => '• ${m.title} — ${m.why}').join('\n')}';
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _messages.add((fromCoach: true, text: reply));
      _thinking = false;
    });
    _toBottom();
  }

  void _toBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsScope.of(context);

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            const Icon(Icons.auto_awesome_rounded, size: 18, color: AppColors.accent),
            const SizedBox(width: 8),
            Text('The coach', style: AppType.display.copyWith(fontSize: 20)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Text(
                settings.pro ? 'PRO' : 'FREE',
                style: AppType.small.copyWith(
                  fontSize: 9.5,
                  letterSpacing: 1.4,
                  color: settings.pro ? AppColors.accent : AppColors.inkFaint,
                ),
              ),
            ),
          ),
        ],
      ),
      body: settings.pro ? _chat() : _locked(),
    );
  }

  Widget _locked() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome_rounded, size: 40, color: AppColors.accent),
            const SizedBox(height: 14),
            Text('The coach is part of Pro', style: AppType.display.copyWith(fontSize: 22), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              'It reads your own numbers — the plate, the streak, the sessions — and answers in plain words.',
              textAlign: TextAlign.center,
              style: AppType.body.copyWith(fontSize: 13, color: AppColors.inkSoft),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.accent,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                ),
                onPressed: () => showProSheet(context),
                child: Text(
                  'See Pro',
                  style: AppType.body.copyWith(fontWeight: FontWeight.w600, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chat() {
    return Column(
      children: [
        Expanded(
          child: ListView(
            controller: _scroll,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            children: [
              ..._messages.map((message) => _bubble(message.fromCoach, message.text)),
              if (_thinking)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text('thinking…', style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkFaint)),
                ),
              if (_messages.length <= 1) _tools(),
            ],
          ),
        ),
        _composer(),
      ],
    );
  }

  Widget _bubble(bool fromCoach, String text) {
    return Align(
      alignment: fromCoach ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        constraints: const BoxConstraints(maxWidth: 320),
        decoration: BoxDecoration(
          color: fromCoach ? AppColors.panel2 : AppColors.accent,
          borderRadius: BorderRadius.circular(18),
          border: fromCoach ? Border.all(color: AppColors.line) : null,
        ),
        child: Text(
          text,
          style: AppType.body.copyWith(
            fontSize: 13.5,
            height: 1.45,
            color: fromCoach ? AppColors.ink : Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _tools() {
    final tools = <({IconData icon, String label, String ask})>[
      (icon: Icons.restaurant_rounded, label: 'What should I eat?', ask: 'What should I eat next?'),
      (icon: Icons.fitness_center_rounded, label: 'Today’s session', ask: 'What should I train today?'),
      (icon: Icons.bolt_rounded, label: 'Fix my streak', ask: 'How do I keep the streak?'),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: tools.map((tool) {
        return GestureDetector(
          onTap: () => _send(tool.ask),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(tool.icon, size: 14, color: AppColors.accent),
                const SizedBox(width: 6),
                Text(tool.label, style: AppType.body.copyWith(fontSize: 11.5, color: AppColors.inkSoft)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _composer() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _input,
                textInputAction: TextInputAction.send,
                onSubmitted: _send,
                style: AppType.body.copyWith(fontSize: 13.5),
                decoration: InputDecoration(
                  hintText: 'Ask the coach',
                  hintStyle: AppType.body.copyWith(fontSize: 13, color: AppColors.inkFaint),
                  filled: true,
                  fillColor: AppColors.panel2,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => _send(_input.text),
              child: Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
                child: const Icon(Icons.arrow_upward_rounded, size: 20, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
