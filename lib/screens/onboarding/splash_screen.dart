import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:ecommerce_shopping_app/providers/auth_provider.dart';
import 'package:ecommerce_shopping_app/screens/auth/auth_gate.dart';
import 'package:ecommerce_shopping_app/screens/onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Splash kitni der chalega (progress bar ka time) – yahan se badal sakte hain.
  static const Duration splashDuration = Duration(milliseconds: 3000);

  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: splashDuration);
    _start();
  }

  Future<void> _start() async {
    final auth = context.read<AuthProvider>();
    await Future.wait<void>([_controller.forward(), _loadAuthSafe(auth)]);
    await Future.delayed(const Duration(milliseconds: 350));
    if (!mounted) return;

    final Widget next = auth.isLoggedIn
        ? const AuthGate()
        : const OnboardingScreen();
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 600),
        pageBuilder: (_, __, ___) => next,
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  Future<void> _loadAuthSafe(AuthProvider auth) async {
    try {
      await auth.loadAuth();
    } catch (_) {}
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBFD),
      body: SizedBox.expand(
        child: CustomPaint(painter: SplashPainter(_controller)),
      ),
    );
  }
}

class SplashPainter extends CustomPainter {
  SplashPainter(this.c) : super(repaint: c);

  final AnimationController c;

  // Colors (original image se)
  static const bg = Color(0xFFF8FBFD);
  static const blue = Color(0xFF1565E0);
  static const orange = Color(0xFFF59A1B);
  static const navy = Color(0xFF0B2A6F);
  static const deepNavy = Color(0xFF14307A);

  double _iv(double a, double b, [Curve curve = Curves.easeOut]) =>
      curve.transform(Interval(a, b).transform(c.value));

  ui.Gradient _lin(Offset a, Offset b, List<Color> colors) =>
      ui.Gradient.linear(a, b, colors);

  Paint _fill(ui.Gradient g) => Paint()..shader = g;

  Paint _stroke(Color col, double w) => Paint()
    ..color = col
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 720;
    final extra = size.height - 1600 * s;

    canvas.drawRect(Offset.zero & size, Paint()..color = bg);

    // Upar ka decoration – top se chipka
    canvas.save();
    canvas.scale(s);
    _paintTop(canvas);
    canvas.restore();

    // Beech ka content – vertically center
    canvas.save();
    canvas.translate(0, extra / 2);
    canvas.scale(s);
    _paintMiddle(canvas);
    canvas.restore();

    // Neeche ki waves – bottom se chipki
    canvas.save();
    canvas.translate(0, extra);
    canvas.scale(s);
    _paintBottom(canvas);
    canvas.restore();
  }

  // ------------------------------------------------------------------ top
  void _paintTop(Canvas canvas) {
    canvas.drawCircle(
      const Offset(30, -20),
      250,
      _fill(
        _lin(const Offset(-220, -270), const Offset(280, 230), const [
          Color(0xFFD6E8FB),
          Color(0xFFEEF5FD),
        ]),
      ),
    );
    canvas.drawCircle(
      const Offset(715, 85),
      88,
      Paint()..color = const Color(0xFFFBF0DE),
    );
    canvas.drawCircle(
      const Offset(596, 185),
      19,
      Paint()..color = const Color(0xFF1E9BFF),
    );
    canvas.drawCircle(
      const Offset(641, 242),
      20,
      Paint()..color = const Color(0xFFFFA51E),
    );
  }

  // --------------------------------------------------------------- middle
  void _paintMiddle(Canvas canvas) {
    _paintBag(canvas);
    _paintWordmark(canvas);
    _paintTagline(canvas);
    _paintProgress(canvas);
    _paintIllustration(canvas);
  }

  void _paintBag(Canvas canvas) {
    final t = _iv(0.0, 0.25, Curves.easeOutBack);
    final scale = 0.4 + 0.6 * t;
    canvas.save();
    canvas.translate(363, 575);
    canvas.scale(scale);
    canvas.translate(-363, -575);

    final handle = Path()
      ..moveTo(321, 424)
      ..lineTo(321, 392)
      ..quadraticBezierTo(321, 362, 363, 362)
      ..quadraticBezierTo(405, 362, 405, 392)
      ..lineTo(405, 424);
    canvas.drawPath(handle, _stroke(const Color(0xFF1C68E6), 22));

    final body = Path()
      ..moveTo(285, 400)
      ..lineTo(441, 400)
      ..quadraticBezierTo(450, 400, 452, 410)
      ..lineTo(474, 545)
      ..quadraticBezierTo(478, 575, 445, 575)
      ..lineTo(281, 575)
      ..quadraticBezierTo(248, 575, 252, 545)
      ..lineTo(274, 410)
      ..quadraticBezierTo(276, 400, 285, 400)
      ..close();
    canvas.drawPath(
      body,
      _fill(
        _lin(const Offset(300, 400), const Offset(430, 575), const [
          Color(0xFFFFB21F),
          Color(0xFFFF7B1C),
        ]),
      ),
    );
    canvas.restore();
  }

  void _drawText(
    Canvas canvas,
    InlineSpan span,
    double cx,
    double baseline, {
    double opacity = 1,
  }) {
    final tp = TextPainter(
      text: span,
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout();
    final dy =
        baseline - tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    if (opacity < 1) {
      canvas.saveLayer(
        Rect.fromLTWH(0, dy - 20, 720, tp.height + 40),
        Paint()..color = Color.fromARGB((opacity * 255).round(), 255, 255, 255),
      );
      tp.paint(canvas, Offset(cx - tp.width / 2, dy));
      canvas.restore();
    } else {
      tp.paint(canvas, Offset(cx - tp.width / 2, dy));
    }
  }

  void _paintWordmark(Canvas canvas) {
    final o = _iv(0.12, 0.35);
    if (o <= 0) return;
    final style = GoogleFonts.poppins(
      fontSize: 112,
      fontWeight: FontWeight.w700,
      letterSpacing: -3,
    );
    _drawText(
      canvas,
      TextSpan(
        children: [
          TextSpan(
            text: 'Shop',
            style: style.copyWith(color: blue),
          ),
          TextSpan(
            text: 'Easy',
            style: style.copyWith(color: orange),
          ),
        ],
      ),
      366,
      692,
      opacity: o,
    );
  }

  void _paintTagline(Canvas canvas) {
    final o = _iv(0.12, 0.35);
    if (o <= 0) return;
    final style = GoogleFonts.poppins(
      fontSize: 54,
      fontWeight: FontWeight.w700,
      color: navy,
    );
    _drawText(
      canvas,
      TextSpan(text: 'Shop Smart', style: style),
      363,
      795,
      opacity: o,
    );
    _drawText(
      canvas,
      TextSpan(text: 'Live Better', style: style),
      363,
      862,
      opacity: o,
    );
  }

  void _paintProgress(Canvas canvas) {
    const x = 228.0, y = 950.0, w = 270.0, h = 22.0;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(x, y, w, h),
        const Radius.circular(11),
      ),
      Paint()..color = const Color(0xFFDBE9F8),
    );
    final p = Curves.easeInOut.transform(c.value);
    final fw = w * p;
    if (fw > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, math.max(fw, h), h),
          const Radius.circular(11),
        ),
        _fill(
          _lin(const Offset(x, 0), const Offset(x + w, 0), const [
            Color(0xFF1B6EE8),
            Color(0xFF3BA3FF),
          ]),
        ),
      );
    }
  }

  void _sparkle(
    Canvas canvas,
    Offset c0,
    double w,
    double h,
    double deg,
    Color color,
  ) {
    canvas.save();
    canvas.translate(c0.dx, c0.dy);
    canvas.rotate(deg * math.pi / 180);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: w, height: h),
      Paint()..color = color,
    );
    canvas.restore();
  }

  void _paintIllustration(Canvas canvas) {
    final o = _iv(0.2, 0.45);
    if (o <= 0) return;
    canvas.saveLayer(
      const Rect.fromLTWH(0, 1000, 720, 400),
      Paint()..color = Color.fromARGB((o * 255).round(), 255, 255, 255),
    );

    // shadow
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(362, 1322), width: 444, height: 38),
      Paint()..color = const Color(0xFFDCEBF9),
    );

    // sparkles
    const org = Color(0xFFFFA51E);
    const sky = Color(0xFF2FA0FF);
    _sparkle(canvas, const Offset(217, 1122), 20, 60, -35, org);
    _sparkle(canvas, const Offset(193, 1155), 12, 48, -72, org);
    _sparkle(canvas, const Offset(496, 1118), 20, 60, 28, sky);
    _sparkle(canvas, const Offset(520, 1150), 12, 48, 72, org);

    // purple bag (left)
    canvas.drawPath(
      Path()
        ..moveTo(222, 1215)
        ..lineTo(222, 1190)
        ..quadraticBezierTo(222, 1168, 248, 1168)
        ..quadraticBezierTo(274, 1168, 274, 1192)
        ..lineTo(274, 1212),
      _stroke(deepNavy, 7),
    );
    final purple = Path()
      ..moveTo(200, 1212)
      ..lineTo(282, 1210)
      ..lineTo(282, 1322)
      ..lineTo(172, 1330)
      ..close();
    canvas.drawPath(
      purple,
      _fill(
        _lin(const Offset(172, 1210), const Offset(282, 1330), const [
          Color(0xFFC85CF2),
          Color(0xFF8A3DE0),
        ]),
      ),
    );
    canvas.drawPath(
      Path()
        ..moveTo(200, 1212)
        ..lineTo(282, 1210)
        ..lineTo(282, 1240)
        ..lineTo(215, 1250)
        ..close(),
      Paint()..color = const Color(0x1FFFFFFF),
    );

    // blue bag (right)
    canvas.drawPath(
      Path()
        ..moveTo(446, 1215)
        ..lineTo(446, 1192)
        ..quadraticBezierTo(446, 1168, 470, 1168)
        ..quadraticBezierTo(497, 1168, 497, 1195)
        ..lineTo(497, 1212),
      _stroke(deepNavy, 7),
    );
    canvas.drawPath(
      Path()
        ..moveTo(455, 1208)
        ..lineTo(516, 1212)
        ..lineTo(556, 1302)
        ..lineTo(498, 1336)
        ..lineTo(452, 1330)
        ..close(),
      _fill(
        _lin(const Offset(455, 1208), const Offset(556, 1336), const [
          Color(0xFF37A8FF),
          Color(0xFF1C78EC),
        ]),
      ),
    );

    // phone
    final phone = RRect.fromRectAndRadius(
      const Rect.fromLTWH(282, 1075, 154, 258),
      const Radius.circular(26),
    );
    canvas.drawRRect(
      phone,
      _fill(
        _lin(const Offset(0, 1075), const Offset(0, 1333), const [
          Color(0xFF55C4FF),
          Color(0xFF1569E0),
        ]),
      ),
    );
    canvas.drawRRect(phone, _stroke(const Color(0xFF0D2B7A), 8));
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(334, 1076, 50, 13),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF0D2B7A),
    );

    // cart icon
    final cart = Path()
      ..moveTo(318, 1155)
      ..lineTo(330, 1155)
      ..lineTo(342, 1198)
      ..lineTo(386, 1198)
      ..lineTo(395, 1170)
      ..lineTo(334, 1170);
    canvas.drawPath(cart, _stroke(Colors.white, 7));
    final grid = Path();
    for (final x in [346.0, 358.0, 370.0, 382.0]) {
      grid
        ..moveTo(x, 1180)
        ..lineTo(x, 1196);
    }
    canvas.drawPath(grid, _stroke(Colors.white, 4));
    canvas.drawCircle(
      const Offset(345, 1216),
      7,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      const Offset(378, 1216),
      7,
      Paint()..color = Colors.white,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(320, 1247, 68, 9),
        const Radius.circular(4.5),
      ),
      Paint()..color = Colors.white,
    );

    // yellow bag (front)
    canvas.drawPath(
      Path()
        ..moveTo(410, 1232)
        ..lineTo(410, 1214)
        ..quadraticBezierTo(410, 1194, 432, 1194)
        ..quadraticBezierTo(456, 1194, 456, 1216)
        ..lineTo(456, 1232),
      _stroke(const Color(0xFFF08A1C), 7),
    );
    final yellow = Path()
      ..moveTo(386, 1230)
      ..lineTo(462, 1230)
      ..lineTo(500, 1328)
      ..quadraticBezierTo(502, 1346, 488, 1348)
      ..lineTo(378, 1346)
      ..quadraticBezierTo(372, 1345, 374, 1336)
      ..close();
    canvas.drawPath(
      yellow,
      _fill(
        _lin(const Offset(0, 1230), const Offset(0, 1348), const [
          Color(0xFFFFD83A),
          Color(0xFFFFB000),
        ]),
      ),
    );
    canvas.drawPath(
      Path()
        ..moveTo(462, 1230)
        ..lineTo(500, 1328)
        ..quadraticBezierTo(502, 1346, 488, 1348)
        ..lineTo(470, 1347)
        ..close(),
      Paint()..color = const Color(0x73FF9D00),
    );

    canvas.restore();
  }

  // --------------------------------------------------------------- bottom
  void _paintBottom(Canvas canvas) {
    final orangeWave = Path()
      ..moveTo(0, 1405)
      ..cubicTo(120, 1362, 250, 1440, 440, 1500)
      ..lineTo(330, 1600)
      ..lineTo(0, 1600)
      ..close();
    canvas.drawPath(
      orangeWave,
      _fill(
        _lin(const Offset(0, 1400), const Offset(440, 1600), const [
          Color(0xFFFFB21F),
          Color(0xFFFF7F1F),
        ]),
      ),
    );

    final blueWave = Path()
      ..moveTo(720, 1368)
      ..cubicTo(610, 1392, 520, 1440, 430, 1500)
      ..cubicTo(360, 1548, 310, 1600, 300, 1600)
      ..lineTo(720, 1600)
      ..close();
    canvas.drawPath(
      blueWave,
      _fill(
        _lin(const Offset(720, 1368), const Offset(300, 1600), const [
          Color(0xFF2F9DFF),
          Color(0xFF1457D9),
        ]),
      ),
    );

    final shine = Path()
      ..moveTo(720, 1455)
      ..cubicTo(640, 1465, 560, 1500, 500, 1545)
      ..cubicTo(470, 1568, 450, 1585, 440, 1600)
      ..lineTo(720, 1600)
      ..close();
    canvas.drawPath(shine, Paint()..color = const Color(0x1FFFFFFF));
  }

  @override
  bool shouldRepaint(covariant SplashPainter old) => old.c != c;
}
