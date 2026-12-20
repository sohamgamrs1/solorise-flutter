import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';

/// The weekly check-in: what the body is doing, kept honestly.
class MirrorScreen extends StatelessWidget {
  const MirrorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final bmi = store.weightKg / ((store.heightCm / 100) * (store.heightCm / 100));

    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text('The mirror', style: AppType.display.copyWith(fontSize: 20)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
        children: [
          Text('Weekly check-in,\nkept.', style: AppType.display.copyWith(fontSize: 30, height: 1.1)),
          const SizedBox(height: 10),
          Text(
            'One number a week is enough. The mirror is a record, not a verdict.',
            style: AppType.body.copyWith(fontSize: 13.5, height: 1.5, color: AppColors.inkSoft),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.panel2,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.line),
            ),
            child: Column(
              children: [
                Text(
                  'BODY MASS INDEX',
                  style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.2, color: AppColors.inkFaint),
                ),
                const SizedBox(height: 8),
                Text(bmi.toStringAsFixed(1), style: AppType.display.copyWith(fontSize: 34)),
                Text(
                  bmi < 18.5 ? 'Underweight' : (bmi < 25 ? 'Normal' : (bmi < 30 ? 'Overweight' : 'Obese')),
                  style: AppType.body.copyWith(fontSize: 13, color: AppColors.accent),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _stat('WEIGHT', '${store.weightKg} kg')),
              const SizedBox(width: 12),
              Expanded(child: _stat('HEIGHT', '${store.heightCm} cm')),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _stat('STREAK', '${store.streak} days')),
              const SizedBox(width: 12),
              Expanded(child: _stat('CLEARED', '${store.cleared}')),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Text(
                'THE TIMELINE',
                style: AppType.small.copyWith(fontSize: 10, letterSpacing: 1.3, color: AppColors.inkFaint),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () async {
                  final picked = await ImagePicker().pickImage(
                    source: ImageSource.gallery,
                    maxWidth: 1200,
                    imageQuality: 70,
                  );
                  if (picked != null) await store.addMirrorPhoto(picked.path);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.line),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.add_a_photo_outlined, size: 14, color: AppColors.accent),
                      const SizedBox(width: 6),
                      Text('Add a photo', style: AppType.body.copyWith(fontSize: 11.5)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (store.mirrorPhotos.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Text(
                'One photo a week is enough. It never leaves this device.',
                style: AppType.body.copyWith(fontSize: 12.5, color: AppColors.inkSoft),
              ),
            )
          else ...[
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: store.mirrorPhotos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: SizedBox(
                      width: 110,
                      child: Image.file(
                        File(store.mirrorPhotos[index]),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => Container(color: AppColors.panel3),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${store.mirrorPhotos.length} photos · newest on the right',
              style: AppType.small.copyWith(fontSize: 10.5, color: AppColors.inkFaint),
            ),
          ],
          const SizedBox(height: 18),
          Text(
            'Log your weight each week in Settings to keep this honest.',
            style: AppType.small.copyWith(fontSize: 11, height: 1.5, color: AppColors.inkFaint),
          ),
        ],
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.panel2,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppType.small.copyWith(fontSize: 9.5, letterSpacing: 1.2, color: AppColors.inkFaint)),
          const SizedBox(height: 6),
          Text(value, style: AppType.display.copyWith(fontSize: 20)),
        ],
      ),
    );
  }
}
