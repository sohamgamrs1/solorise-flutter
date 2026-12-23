import 'dart:io';

import 'package:flutter/material.dart';

import '../models/quest.dart';
import '../theme/app_theme.dart';

/// One quest: a tick, a name, the reward. Rebuilt only when its own state
/// changes, so a long list still scrolls at 60.
class QuestRow extends StatelessWidget {
  const QuestRow({
    super.key,
    required this.quest,
    required this.onToggle,
    required this.onRemove,
    this.onEdit,
    this.showImage = false,
  });

  final Quest quest;
  final VoidCallback onToggle;
  final VoidCallback onRemove;
  final VoidCallback? onEdit;
  final bool showImage;

  @override
  Widget build(BuildContext context) {
    final done = quest.cleared;

    return RepaintBoundary(
      child: AnimatedContainer(
        duration: pageDuration,
        curve: pageCurve,
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: done ? AppColors.panel3 : AppColors.panel2,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: onToggle,
              child: AnimatedContainer(
                duration: pageDuration,
                curve: pageCurve,
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: done ? AppColors.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(
                    color: done ? AppColors.accent : AppColors.lineStrong,
                    width: 1.6,
                  ),
                ),
                child: done
                    ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            if (showImage && quest.image != null && quest.image!.isNotEmpty) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 42,
                  height: 42,
                  child: quest.image!.startsWith('assets/')
                      ? Image.asset(quest.image!, fit: BoxFit.cover)
                      : Image.file(File(quest.image!), fit: BoxFit.cover, errorBuilder: (context, error, stack) => Container(color: AppColors.panel3)),
                ),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          quest.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppType.body.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            decoration: done ? TextDecoration.lineThrough : null,
                            color: done ? AppColors.inkFaint : AppColors.ink,
                          ),
                        ),
                      ),
                      if (quest.gateId.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.route_rounded, size: 13, color: AppColors.accent),
                      ],
                    ],
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.line),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${quest.difficulty} · ${quest.xp} xp',
                      style: AppType.small.copyWith(fontSize: 10, color: AppColors.inkSoft),
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '${quest.target}',
              style: AppType.small.copyWith(fontSize: 17, color: AppColors.ink),
            ),
            const SizedBox(width: 10),
            if (onEdit != null)
              GestureDetector(
                onTap: onEdit,
                child: Padding(
                  padding: EdgeInsets.only(right: 10),
                  child: Icon(Icons.edit_outlined, size: 17, color: AppColors.inkFaint),
                ),
              ),
            GestureDetector(
              onTap: onRemove,
              child: Icon(Icons.delete_outline_rounded, size: 18, color: AppColors.inkFaint),
            ),
          ],
        ),
      ),
    );
  }
}
