import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Custom vector-drawn geek logo mark for GitWan (极玩开源):
/// Rounded squircle badge with glowing Git branch-spark geometry.
class AppLogoMark extends StatelessWidget {
  final double size;

  const AppLogoMark({super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _GitWanLogoPainter(),
      ),
    );
  }
}

class _GitWanLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(size.width * 0.26));

    // Deep slate-to-indigo gradient background
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF0F172A), Color(0xFF1E3A8A), Color(0xFF0EA5E9)],
      ).createShader(rect);
    canvas.drawRRect(rrect, bgPaint);

    // Subtle grid border
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.2, size.width * 0.03)
      ..color = Colors.white.withValues(alpha: 0.22);
    canvas.drawRRect(rrect.deflate(borderPaint.strokeWidth / 2), borderPaint);

    // Git branch trunk + fork spark curve
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leftX = size.width * 0.34;
    final rightX = size.width * 0.68;
    final topY = size.height * 0.28;
    final midY = size.height * 0.56;
    final botY = size.height * 0.74;

    // Vertical trunk
    canvas.drawLine(Offset(leftX, topY), Offset(leftX, botY), stroke);

    // Curved branch to spark node
    final branchPath = Path()
      ..moveTo(leftX, midY)
      ..cubicTo(leftX, topY + size.height * 0.14, rightX, midY, rightX, topY + size.height * 0.06);
    canvas.drawPath(branchPath, stroke);

    // Nodes
    final nodeFill = Paint()..color = const Color(0xFF38BDF8);
    final nodeStroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.055;
    final r = size.width * 0.085;

    for (final pt in [Offset(leftX, topY), Offset(leftX, botY)]) {
      canvas.drawCircle(pt, r, nodeFill);
      canvas.drawCircle(pt, r, nodeStroke);
    }

    // Bright amber/cyan star spark at branch tip
    final sparkCenter = Offset(rightX, topY + size.height * 0.04);
    final sparkPaint = Paint()..color = const Color(0xFFFBBF24);
    final sr = size.width * 0.13;
    final spark = Path()
      ..moveTo(sparkCenter.dx, sparkCenter.dy - sr)
      ..quadraticBezierTo(sparkCenter.dx, sparkCenter.dy, sparkCenter.dx + sr, sparkCenter.dy)
      ..quadraticBezierTo(sparkCenter.dx, sparkCenter.dy, sparkCenter.dx, sparkCenter.dy + sr)
      ..quadraticBezierTo(sparkCenter.dx, sparkCenter.dy, sparkCenter.dx - sr, sparkCenter.dy)
      ..quadraticBezierTo(sparkCenter.dx, sparkCenter.dy, sparkCenter.dx, sparkCenter.dy - sr)
      ..close();
    canvas.drawPath(spark, sparkPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
