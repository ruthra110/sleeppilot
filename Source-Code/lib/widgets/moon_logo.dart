import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../core/constants/app_colors.dart';

/// Custom-painted crescent moon with soft glow and twinkling stars.
class MoonLogo extends StatelessWidget {
  final double size;
  final bool showStars;

  const MoonLogo({
    super.key,
    this.size = 110,
    this.showStars = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MoonLogoPainter(showStars: showStars),
      ),
    );
  }
}

class _MoonLogoPainter extends CustomPainter {
  final bool showStars;

  _MoonLogoPainter({required this.showStars});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.34;

    // Soft outer glow
    final glowPaint = Paint()
      ..color = AppColors.moonGold.withValues(alpha: 0.22)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 18);
    canvas.drawCircle(center, radius * 1.25, glowPaint);

    // Crescent moon using PathOperation.difference
    final fullCircle = Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
    final cutCircle = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(
            center.dx + radius * 0.42,
            center.dy - radius * 0.24,
          ),
          radius: radius * 0.86,
        ),
      );
    final crescent = Path.combine(
      PathOperation.difference,
      fullCircle,
      cutCircle,
    );

    final moonPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFFFE699), AppColors.moonGold, Color(0xFFFFB703)],
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawPath(crescent, moonPaint);

    if (showStars) {
      final starPaint = Paint()..color = AppColors.white;
      _drawStar(
        canvas,
        Offset(size.width * 0.72, size.height * 0.26),
        size.width * 0.075,
        starPaint,
      );
      _drawStar(
        canvas,
        Offset(size.width * 0.82, size.height * 0.45),
        size.width * 0.045,
        starPaint..color = AppColors.white.withValues(alpha: 0.85),
      );
      _drawStar(
        canvas,
        Offset(size.width * 0.22, size.height * 0.20),
        size.width * 0.04,
        starPaint..color = AppColors.moonGold.withValues(alpha: 0.9),
      );
      canvas.drawCircle(
        Offset(size.width * 0.16, size.height * 0.65),
        size.width * 0.018,
        Paint()..color = AppColors.white.withValues(alpha: 0.8),
      );
      canvas.drawCircle(
        Offset(size.width * 0.78, size.height * 0.76),
        size.width * 0.022,
        Paint()..color = AppColors.moonGold.withValues(alpha: 0.75),
      );
    }
  }

  void _drawStar(Canvas canvas, Offset center, double outerR, Paint paint) {
    final path = Path();
    final innerR = outerR * 0.4;
    for (var i = 0; i < 8; i++) {
      final angle = (i * math.pi) / 4 - math.pi / 2;
      final r = i.isEven ? outerR : innerR;
      final pt = Offset(
        center.dx + math.cos(angle) * r,
        center.dy + math.sin(angle) * r,
      );
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MoonLogoPainter oldDelegate) =>
      oldDelegate.showStars != showStars;
}
