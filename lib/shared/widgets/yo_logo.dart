part of '../../app/app.dart';

class YoLogo extends StatelessWidget {
  const YoLogo({super.key, this.size = 112, this.onCream = true});
  final double size;
  final bool onCream;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _YoLogoPainter(),
    );
  }
}

class _YoLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final r = size.width / 2;
    final bg = Paint()..color = AppColors.logoOrange;
    canvas.drawCircle(c, r, bg);

    final cream = Paint()
      ..color = AppColors.primaryTextColor
      ..style = PaintingStyle.fill;
    final ring = Paint()
      ..color = AppColors.primaryTextColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.012;
    canvas.drawCircle(c, r * 0.82, ring);

    final wheel = Paint()..color = AppColors.primaryTextColor;
    canvas.drawCircle(
      Offset(size.width * 0.34, size.height * 0.70),
      r * 0.09,
      wheel,
    );
    canvas.drawCircle(
      Offset(size.width * 0.67, size.height * 0.70),
      r * 0.09,
      wheel,
    );

    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.25,
        size.height * 0.54,
        size.width * 0.43,
        size.height * 0.13,
      ),
      Radius.circular(size.width * 0.035),
    );
    canvas.drawRRect(body, cream);
    canvas.drawCircle(
      Offset(size.width * 0.38, size.height * 0.49),
      r * 0.10,
      cream,
    );

    final box = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.57,
        size.height * 0.33,
        size.width * 0.25,
        size.height * 0.24,
      ),
      Radius.circular(size.width * 0.035),
    );
    canvas.drawRRect(box, cream);

    final flame = Path()
      ..moveTo(size.width * 0.695, size.height * 0.50)
      ..cubicTo(
        size.width * 0.63,
        size.height * 0.45,
        size.width * 0.67,
        size.height * 0.36,
        size.width * 0.71,
        size.height * 0.34,
      )
      ..cubicTo(
        size.width * 0.73,
        size.height * 0.40,
        size.width * 0.76,
        size.height * 0.44,
        size.width * 0.695,
        size.height * 0.50,
      )
      ..close();
    canvas.drawPath(flame, Paint()..color = AppColors.logoAccent);

    final road = Paint()
      ..color = AppColors.primaryTextColor
      ..strokeWidth = size.width * 0.018
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 3; i++) {
      final x = size.width * (0.26 + i * 0.19);
      canvas.drawLine(
        Offset(x, size.height * 0.78),
        Offset(x + r * 0.12, size.height * 0.78),
        road,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
