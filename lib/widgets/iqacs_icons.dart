import 'package:flutter/material.dart';

enum IqacsIconType {
  dashboard,
  scan,
  report,
  user,
  bell,
  history,
  upload,
  folder,
  temperature,
  humidity,
  weather,
  pump,
  lock,
  logout,
  edit,
  chevronRight,
  arrowLeft,
}

/// Brand mark matching the IQACS Kopi website header/sidebar (`arc` semicircle + dot).
class IqacsBrandMark extends StatelessWidget {
  final double size;

  const IqacsBrandMark({super.key, this.size = 32});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF1B6B3A),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: CustomPaint(
        painter: _BrandMarkPainter(),
      ),
    );
  }
}

class _BrandMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = w * 0.11;

    final arcPaint = Paint()
      ..color = const Color(0xFFBFFA01)
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;

    final arcRect = Rect.fromLTWH(w * 0.21, h * 0.34, w * 0.58, h * 0.62);
    canvas.drawArc(arcRect, 3.14159265, 3.14159265, false, arcPaint);

    final dotPaint = Paint()
      ..color = const Color(0xFFFAFBF9)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(w * 0.5, h * 0.70), w * 0.095, dotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Vector icons ported directly from the IQACS website (`sidebar.blade.php` & `template.blade.php`).
class IqacsIcon extends StatelessWidget {
  final IqacsIconType type;
  final double size;
  final Color color;
  final double strokeWidth;

  const IqacsIcon(
    this.type, {
    super.key,
    this.size = 22,
    this.color = const Color(0xFF132016),
    this.strokeWidth = 1.8,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _IqacsIconPainter(
          type: type,
          color: color,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class _IqacsIconPainter extends CustomPainter {
  final IqacsIconType type;
  final Color color;
  final double strokeWidth;

  _IqacsIconPainter({
    required this.type,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 20.0;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth * s
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    RRect rr(double l, double t, double w, double h, double r) =>
        RRect.fromRectAndRadius(
          Rect.fromLTWH(l * s, t * s, w * s, h * s),
          Radius.circular(r * s),
        );

    Offset pt(double x, double y) => Offset(x * s, y * s);

    switch (type) {
      case IqacsIconType.dashboard:
        canvas.drawRRect(rr(2.5, 2.5, 6, 6.5, 1.5), paint);
        canvas.drawRRect(rr(11.5, 2.5, 6, 4.5, 1.5), paint);
        canvas.drawRRect(rr(2.5, 12, 6, 5.5, 1.5), paint);
        canvas.drawRRect(rr(11.5, 10, 6, 7.5, 1.5), paint);
        break;

      case IqacsIconType.scan:
        final cam = Path()
          ..moveTo(3 * s, 7 * s)
          ..lineTo(3 * s, 15.5 * s)
          ..arcToPoint(pt(5, 17.5), radius: Radius.circular(2 * s), clockwise: false)
          ..lineTo(15 * s, 17.5 * s)
          ..arcToPoint(pt(17, 15.5), radius: Radius.circular(2 * s), clockwise: false)
          ..lineTo(17 * s, 7 * s)
          ..arcToPoint(pt(15, 5), radius: Radius.circular(2 * s), clockwise: false)
          ..lineTo(13.8 * s, 5 * s)
          ..lineTo(12.6 * s, 3.2 * s)
          ..lineTo(7.4 * s, 3.2 * s)
          ..lineTo(6.2 * s, 5 * s)
          ..lineTo(5 * s, 5 * s)
          ..arcToPoint(pt(3, 7), radius: Radius.circular(2 * s), clockwise: false)
          ..close();
        canvas.drawPath(cam, paint);
        canvas.drawCircle(pt(10, 11), 2.8 * s, paint);
        break;

      case IqacsIconType.report:
        canvas.drawLine(pt(3.5, 16.5), pt(16.5, 16.5), paint);
        canvas.drawLine(pt(5.5, 13.5), pt(5.5, 9.5), paint);
        canvas.drawLine(pt(10, 13.5), pt(10, 6), paint);
        canvas.drawLine(pt(14.5, 13.5), pt(14.5, 4.5), paint);
        break;

      case IqacsIconType.user:
        canvas.drawCircle(pt(10, 6.8), 3 * s, paint);
        final shoulders = Path()
          ..moveTo(4.2 * s, 16.6 * s)
          ..cubicTo(5 * s, 13.5 * s, 7.2 * s, 12 * s, 10 * s, 12 * s)
          ..cubicTo(12.8 * s, 12 * s, 15 * s, 13.5 * s, 15.8 * s, 16.6 * s);
        canvas.drawPath(shoulders, paint);
        break;

      case IqacsIconType.bell:
        final bell = Path()
          ..moveTo(10 * s, 3 * s)
          ..cubicTo(7.4 * s, 3 * s, 5.5 * s, 5 * s, 5.5 * s, 7.5 * s)
          ..lineTo(5.5 * s, 10.4 * s)
          ..cubicTo(5.5 * s, 11.2 * s, 5.2 * s, 12 * s, 4.8 * s, 12.6 * s)
          ..lineTo(3.8 * s, 14.2 * s)
          ..lineTo(16.2 * s, 14.2 * s)
          ..lineTo(15.2 * s, 12.6 * s)
          ..cubicTo(14.8 * s, 12 * s, 14.5 * s, 11.2 * s, 14.5 * s, 10.4 * s)
          ..lineTo(14.5 * s, 7.5 * s)
          ..cubicTo(14.5 * s, 5 * s, 12.6 * s, 3 * s, 10 * s, 3 * s)
          ..close();
        canvas.drawPath(bell, paint);
        final clapper = Path()
          ..moveTo(8.3 * s, 15.6 * s)
          ..arcToPoint(pt(11.7, 15.6), radius: Radius.circular(1.8 * s), clockwise: false);
        canvas.drawPath(clapper, paint);
        break;

      case IqacsIconType.history:
        canvas.drawArc(
          Rect.fromCircle(center: pt(10, 10), radius: 5.8 * s),
          -2.4,
          4.9,
          false,
          paint,
        );
        final arrow = Path()
          ..moveTo(4.2 * s, 4.2 * s)
          ..lineTo(4.2 * s, 7.6 * s)
          ..lineTo(7.6 * s, 7.6 * s);
        canvas.drawPath(arrow, paint);
        final hands = Path()
          ..moveTo(10 * s, 7.2 * s)
          ..lineTo(10 * s, 10.2 * s)
          ..lineTo(12.2 * s, 11.5 * s);
        canvas.drawPath(hands, paint);
        break;

      case IqacsIconType.upload:
        canvas.drawLine(pt(10, 13.5), pt(10, 4), paint);
        final head = Path()
          ..moveTo(6.5 * s, 7.5 * s)
          ..lineTo(10 * s, 4 * s)
          ..lineTo(13.5 * s, 7.5 * s);
        canvas.drawPath(head, paint);
        final tray = Path()
          ..moveTo(4 * s, 14 * s)
          ..lineTo(4 * s, 15.5 * s)
          ..arcToPoint(pt(5.5, 17), radius: Radius.circular(1.5 * s), clockwise: false)
          ..lineTo(14.5 * s, 17 * s)
          ..arcToPoint(pt(16, 15.5), radius: Radius.circular(1.5 * s), clockwise: false)
          ..lineTo(16 * s, 14 * s);
        canvas.drawPath(tray, paint);
        break;

      case IqacsIconType.folder:
        final folder = Path()
          ..moveTo(3 * s, 6 * s)
          ..lineTo(3 * s, 15 * s)
          ..arcToPoint(pt(4.5, 16.5), radius: Radius.circular(1.5 * s), clockwise: false)
          ..lineTo(15.5 * s, 16.5 * s)
          ..arcToPoint(pt(17, 15), radius: Radius.circular(1.5 * s), clockwise: false)
          ..lineTo(17 * s, 8 * s)
          ..arcToPoint(pt(15.5, 6.5), radius: Radius.circular(1.5 * s), clockwise: false)
          ..lineTo(10.5 * s, 6.5 * s)
          ..lineTo(8.8 * s, 4.5 * s)
          ..lineTo(4.5 * s, 4.5 * s)
          ..arcToPoint(pt(3, 6), radius: Radius.circular(1.5 * s), clockwise: false)
          ..close();
        canvas.drawPath(folder, paint);
        break;

      case IqacsIconType.temperature:
        final stem = Path()
          ..moveTo(11.6 * s, 11.7 * s)
          ..lineTo(11.6 * s, 4.6 * s)
          ..arcToPoint(pt(8.4, 4.6), radius: Radius.circular(1.6 * s), clockwise: false)
          ..lineTo(8.4 * s, 11.7 * s)
          ..arcToPoint(pt(11.6, 11.7), radius: Radius.circular(3.1 * s), clockwise: false)
          ..close();
        canvas.drawPath(stem, paint);
        canvas.drawCircle(pt(10, 14.3), 1.1 * s, fillPaint);
        canvas.drawLine(pt(10, 13.5), pt(10, 8), paint);
        break;

      case IqacsIconType.humidity:
        final drop = Path()
          ..moveTo(10 * s, 3.2 * s)
          ..cubicTo(10 * s, 3.2 * s, 15 * s, 8.8 * s, 15 * s, 12.2 * s)
          ..arcToPoint(pt(5, 12.2), radius: Radius.circular(5 * s))
          ..cubicTo(5 * s, 8.8 * s, 10 * s, 3.2 * s, 10 * s, 3.2 * s)
          ..close();
        canvas.drawPath(drop, paint);
        canvas.drawArc(
          Rect.fromCircle(center: pt(10, 12.2), radius: 2.6 * s),
          0.4,
          1.4,
          false,
          paint,
        );
        break;

      case IqacsIconType.weather:
        canvas.drawCircle(pt(7.2, 7.6), 2.5 * s, paint);
        final cloud = Path()
          ..moveTo(6.2 * s, 15.2 * s)
          ..lineTo(14.2 * s, 15.2 * s)
          ..arcToPoint(pt(14.5, 9.6), radius: Radius.circular(2.8 * s), clockwise: false)
          ..arcToPoint(pt(8.5, 9.6), radius: Radius.circular(3.3 * s), clockwise: false)
          ..arcToPoint(pt(6.2, 15.2), radius: Radius.circular(2.8 * s), clockwise: false)
          ..close();
        canvas.drawPath(cloud, paint);
        break;

      case IqacsIconType.pump:
        canvas.drawLine(pt(4, 6.2), pt(16, 6.2), paint);
        canvas.drawLine(pt(4, 13.8), pt(16, 13.8), paint);
        canvas.drawCircle(pt(7.5, 6.2), 1.9 * s, fillPaint..color = const Color(0xFFFAFBF9));
        canvas.drawCircle(pt(7.5, 6.2), 1.9 * s, paint);
        canvas.drawCircle(pt(12.5, 13.8), 1.9 * s, fillPaint..color = const Color(0xFFFAFBF9));
        canvas.drawCircle(pt(12.5, 13.8), 1.9 * s, paint);
        break;

      case IqacsIconType.lock:
        canvas.drawRRect(rr(4.5, 9, 11, 7.5, 2), paint);
        final shackle = Path()
          ..moveTo(7 * s, 9 * s)
          ..lineTo(7 * s, 6.4 * s)
          ..arcToPoint(pt(13, 6.4), radius: Radius.circular(3 * s))
          ..lineTo(13 * s, 9 * s);
        canvas.drawPath(shackle, paint);
        canvas.drawCircle(pt(10, 12.7), 1 * s, fillPaint);
        break;

      case IqacsIconType.logout:
        final door = Path()
          ..moveTo(8 * s, 4 * s)
          ..lineTo(5 * s, 4 * s)
          ..arcToPoint(pt(3.5, 5.5), radius: Radius.circular(1.5 * s), clockwise: false)
          ..lineTo(3.5 * s, 14.5 * s)
          ..arcToPoint(pt(5, 16), radius: Radius.circular(1.5 * s), clockwise: false)
          ..lineTo(8 * s, 16 * s);
        canvas.drawPath(door, paint);
        canvas.drawLine(pt(8.5, 10), pt(16.2, 10), paint);
        final arr = Path()
          ..moveTo(13 * s, 6.8 * s)
          ..lineTo(16.2 * s, 10 * s)
          ..lineTo(13 * s, 13.2 * s);
        canvas.drawPath(arr, paint);
        break;

      case IqacsIconType.edit:
        final pen = Path()
          ..moveTo(12.6 * s, 4.2 * s)
          ..lineTo(15.8 * s, 7.4 * s)
          ..lineTo(7.4 * s, 15.8 * s)
          ..lineTo(4.2 * s, 15.8 * s)
          ..lineTo(4.2 * s, 12.6 * s)
          ..close();
        canvas.drawPath(pen, paint);
        break;

      case IqacsIconType.chevronRight:
        final chev = Path()
          ..moveTo(7.8 * s, 5.2 * s)
          ..lineTo(12.6 * s, 10 * s)
          ..lineTo(7.8 * s, 14.8 * s);
        canvas.drawPath(chev, paint);
        break;

      case IqacsIconType.arrowLeft:
        canvas.drawLine(pt(15.5, 10), pt(4.5, 10), paint);
        final back = Path()
          ..moveTo(8.8 * s, 5.6 * s)
          ..lineTo(4.5 * s, 10 * s)
          ..lineTo(8.8 * s, 14.4 * s);
        canvas.drawPath(back, paint);
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _IqacsIconPainter old) =>
      old.type != type || old.color != color || old.strokeWidth != strokeWidth;
}
