import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A rank, drawn: one shape per band, the way the app has always shown them.
class RankBadge extends StatelessWidget {
  const RankBadge({super.key, required this.rank, this.size = 72});

  final String rank;
  final double size;

  Color get _colour => switch (rank) {
        'S' => const Color(0xFF7A5BD6),
        'A' => const Color(0xFFB4402F),
        'B' => const Color(0xFFC08A22),
        'C' => const Color(0xFF1F7A78),
        'D' => const Color(0xFF4A5568),
        _ => const Color(0xFF6B7280),
      };

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Image.asset(
        'assets/ranks/$rank.webp',
        fit: BoxFit.contain,
        errorBuilder: (context, error, stack) => CustomPaint(
          painter: _BadgePainter(rank: rank, colour: _colour),
          child: Center(
            child: Text(
              rank,
              style: AppType.display.copyWith(
                fontSize: size * 0.34,
                color: Colors.white,
                height: 1,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BadgePainter extends CustomPainter {
  const _BadgePainter({required this.rank, required this.colour});

  final String rank;
  final Color colour;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final centre = rect.center;
    final radius = size.width / 2 - 2;

    final fill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [colour, colour.withValues(alpha: 0.62)],
      ).createShader(rect)
      ..style = PaintingStyle.fill;

    final edge = Paint()
      ..color = Colors.white.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.025;

    final path = Path();

    switch (rank) {
      case 'S': // a five point star
        final points = <Offset>[];
        for (var i = 0; i < 10; i++) {
          final r = i.isEven ? radius : radius * 0.46;
          final angle = -math.pi / 2 + i * math.pi / 5;
          points.add(centre + Offset(math.cos(angle) * r, math.sin(angle) * r));
        }
        path.addPolygon(points, true);
      case 'A': // an octagon
        _polygon(path, centre, radius, 8);
      case 'B': // a pentagon
        _polygon(path, centre, radius, 5);
      case 'C': // a triangle
        _polygon(path, centre, radius, 3);
      case 'D': // a hexagon
        _polygon(path, centre, radius, 6);
      default: // E: a disc
        path.addOval(Rect.fromCircle(center: centre, radius: radius));
    }

    canvas.drawPath(path, fill);
    canvas.drawPath(path, edge);
  }

  void _polygon(Path path, Offset centre, double radius, int sides) {
    for (var i = 0; i < sides; i++) {
      final angle = -math.pi / 2 + i * 2 * math.pi / sides;
      final point = centre + Offset(math.cos(angle) * radius, math.sin(angle) * radius);
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
  }

  @override
  bool shouldRepaint(_BadgePainter old) => old.rank != rank || old.colour != colour;
}
