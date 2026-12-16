import 'package:flutter/material.dart';

import '../data/store.dart';
import '../models/gate.dart';
import '../theme/app_theme.dart';

/// The roads: each one a run of days with a boss at the end.
class GatesScreen extends StatelessWidget {
  const GatesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
        children: [
          Text('GATES', style: AppType.small.copyWith(fontSize: 10, letterSpacing: 2, color: AppColors.inkFaint)),
          const SizedBox(height: 8),
          Text('A road of days,\nthen a boss.', style: AppType.display.copyWith(fontSize: 32, height: 1.08)),
          const SizedBox(height: 10),
          Text(
            'Every gate is a run of days you keep. Miss one and it resets — that is the point.',
            style: AppType.body.copyWith(fontSize: 13.5, height: 1.5, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => _forge(context, store),
            child: Container(
              height: 54,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(27),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add_rounded, size: 18, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    'Forge a gate',
                    style: AppType.body.copyWith(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (store.gatesList.isEmpty)
            _empty()
          else
            ...store.gatesList.map((gate) => _GateCard(
                  key: ValueKey(gate.id),
                  gate: gate,
                  onTick: () => store.tickGate(gate.id),
                  onRemove: () => store.removeGate(gate.id),
                )),
        ],
      ),
    );
  }

  Widget _empty() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          const Icon(Icons.route_rounded, size: 28, color: AppColors.inkFaint),
          const SizedBox(height: 12),
          Text('No gates yet', style: AppType.title.copyWith(fontSize: 15)),
          const SizedBox(height: 6),
          Text(
            'Forge one: a name, a number of days, and a boss at the end.',
            textAlign: TextAlign.center,
            style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }

  Future<void> _forge(BuildContext context, Store store) async {
    final controller = TextEditingController();
    var days = 21;

    final result = await showModalBottomSheet<({String title, int days})>(
      context: context,
      backgroundColor: AppColors.canvas,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Forge a gate', style: AppType.display.copyWith(fontSize: 24)),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                autofocus: true,
                style: AppType.body.copyWith(fontSize: 16),
                decoration: InputDecoration(
                  hintText: 'Name — e.g. No sugar',
                  hintStyle: AppType.body.copyWith(color: AppColors.inkFaint),
                  filled: true,
                  fillColor: AppColors.panel2,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text('Days', style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkFaint)),
              const SizedBox(height: 8),
              Row(
                children: [7, 14, 21, 30].map((value) {
                  final active = days == value;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => days = value),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: active ? AppColors.accent.withValues(alpha: 0.12) : Colors.transparent,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: active ? AppColors.accent : AppColors.line),
                        ),
                        child: Text(
                          '$value',
                          style: AppType.body.copyWith(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: active ? AppColors.accent : AppColors.inkSoft,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                  ),
                  onPressed: () => Navigator.pop(context, (title: controller.text, days: days)),
                  child: Text(
                    'Forge',
                    style: AppType.body.copyWith(fontWeight: FontWeight.w600, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (result != null) await store.addGate(result.title, result.days);
  }
}

/// One gate, with its ring and its one button.
class _GateCard extends StatelessWidget {
  const _GateCard({super.key, required this.gate, required this.onTick, required this.onRemove});

  final Gate gate;
  final VoidCallback onTick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final closed = gate.closed;
    final ready = gate.bossOpen;

    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: closed ? AppColors.panel3 : AppColors.panel2,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: ready ? AppColors.accent : AppColors.line),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 54,
              height: 54,
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: gate.progress),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) => Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: value,
                      strokeWidth: 4,
                      backgroundColor: AppColors.panel3,
                      valueColor: AlwaysStoppedAnimation(
                        closed ? AppColors.ok : AppColors.accent,
                      ),
                    ),
                    Text(
                      '${gate.done}',
                      style: AppType.display.copyWith(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    gate.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppType.title.copyWith(fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    closed
                        ? 'Closed · ${gate.days} days kept'
                        : ready
                            ? 'The boss is open'
                            : '${gate.done} of ${gate.days} days',
                    style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
            if (!closed)
              GestureDetector(
                onTap: onTick,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: ready ? AppColors.accent : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: ready ? AppColors.accent : AppColors.lineStrong),
                  ),
                  child: Icon(
                    ready ? Icons.local_fire_department_rounded : Icons.check_rounded,
                    size: 16,
                    color: ready ? Colors.white : AppColors.inkSoft,
                  ),
                ),
              ),
            GestureDetector(
              onTap: onRemove,
              child: const Padding(
                padding: EdgeInsets.only(left: 10),
                child: Icon(Icons.delete_outline_rounded, size: 17, color: AppColors.inkFaint),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
