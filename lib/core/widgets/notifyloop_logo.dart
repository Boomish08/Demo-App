import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Polished Notifyloop brand logo mark featuring a navy-to-purple gradient,
/// a continuous loop-bell emblem, and a pink notification accent dot.
class NotifyloopLogo extends StatelessWidget {
  const NotifyloopLogo({
    super.key,
    this.size = 44,
    this.showShadow = true,
  });

  final double size;
  final bool showShadow;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.30;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, AppColors.purple],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: AppColors.purple.withValues(alpha: 0.28),
                  blurRadius: size * 0.32,
                  offset: Offset(0, size * 0.12),
                ),
              ]
            : null,
      ),
      child: CustomPaint(
        painter: _NotifyloopMarkPainter(),
      ),
    );
  }
}

class _NotifyloopMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.52);

    // Outer continuous loop ring with a subtle top-right gap for the chime dot.
    final loopRadius = w * 0.27;
    final loopPaint = Paint()
      ..color = AppColors.white.withValues(alpha: 0.96)
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.075
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: loopRadius),
      -math.pi * 0.15,
      math.pi * 1.65,
      false,
      loopPaint,
    );

    // Inner stylized bell silhouette centered inside the loop.
    final bellPaint = Paint()
      ..color = AppColors.white
      ..style = PaintingStyle.fill;

    final bellPath = Path();
    final topY = h * 0.34;
    final bottomY = h * 0.62;
    bellPath.moveTo(w * 0.50, topY);
    bellPath.cubicTo(
      w * 0.38,
      topY,
      w * 0.37,
      h * 0.48,
      w * 0.35,
      h * 0.56,
    );
    bellPath.lineTo(w * 0.32, bottomY);
    bellPath.lineTo(w * 0.68, bottomY);
    bellPath.lineTo(w * 0.65, h * 0.56);
    bellPath.cubicTo(
      w * 0.63,
      h * 0.48,
      w * 0.62,
      topY,
      w * 0.50,
      topY,
    );
    bellPath.close();
    canvas.drawPath(bellPath, bellPaint);

    // Bell clapper dot at the bottom.
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.665),
      w * 0.042,
      bellPaint,
    );

    // Pink notification pulse dot at top-right of the loop.
    final dotCenter = Offset(w * 0.72, h * 0.28);
    final dotHaloPaint = Paint()
      ..color = AppColors.pink.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(dotCenter, w * 0.095, dotHaloPaint);

    final dotPaint = Paint()
      ..color = AppColors.pink
      ..style = PaintingStyle.fill;
    canvas.drawCircle(dotCenter, w * 0.062, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
