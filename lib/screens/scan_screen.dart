import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// The scan room: a placeholder until the camera and the model are wired.
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      appBar: AppBar(
        title: Text('Scan', style: AppType.display.copyWith(fontSize: 20)),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.qr_code_scanner_rounded, size: 48, color: AppColors.accent),
            const SizedBox(height: 14),
            Text('The camera lands next', style: AppType.body.copyWith(fontSize: 14)),
            const SizedBox(height: 6),
            Text(
              'A photo, then the closest food in the list.',
              style: AppType.small.copyWith(fontSize: 12, color: AppColors.inkFaint),
            ),
          ],
        ),
      ),
    );
  }
}
