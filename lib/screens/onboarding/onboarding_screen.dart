import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../auth/login_screen.dart';

class C {
  static const bg = Color(0xFFFBFDFF);
  static const navy = Color(0xFF0B2A6B);
  static const blue = Color(0xFF0A6CFF);
  static const shop = Color(0xFF0B4FC2);
  static const orange = Color(0xFFFF9F0A);
  static const yellow = Color(0xFFFFC928);
  static const muted = Color(0xFF667AA6);
  static const dot = Color(0xFFCFDCF3);
}

/* ---------------- Onboarding ---------------- */

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _ctrl = PageController();
  int _i = 0;

  void _goLogin() => Navigator.of(context)
      .pushReplacement(MaterialPageRoute(builder: (_) => const LoginScreen()));

  void _next() {
    if (_i < 2) {
      _ctrl.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOut,
      );
    } else {
      _goLogin();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: BgPainter())),
          PageView(
            controller: _ctrl,
            onPageChanged: (v) => setState(() => _i = v),
            children: const [_Page1(), _Page2(), _Page3()],
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 60,
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: _i == 0
                      ? null
                      : TextButton(
                          onPressed: _goLogin,
                          style: TextButton.styleFrom(
                            alignment: Alignment.centerLeft,
                            padding: EdgeInsets.zero,
                          ),
                          child: Text(
                            'Skip',
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: C.muted,
                            ),
                          ),
                        ),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (k) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: k == _i ? C.blue : C.dot,
                        ),
                      ),
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: C.blue,
                    foregroundColor: Colors.white,
                    elevation: 6,
                    shadowColor: C.blue.withOpacity(.4),
                    minimumSize: const Size(96, 46),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _i == 2 ? 'Get Started' : 'Next',
                        style: GoogleFonts.poppins(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded, size: 18),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  final String a;
  final String? b;

  const _Title(this.a, [this.b]);

  @override
  Widget build(BuildContext context) {
    final s = GoogleFonts.poppins(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      height: 1.25,
      color: C.navy,
    );
    return Text.rich(
      TextSpan(
        style: s,
        children: [
          TextSpan(text: a),
          if (b != null)
            TextSpan(
              text: '\n$b',
              style: s.copyWith(color: C.orange),
            ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _Desc extends StatelessWidget {
  final String t;
  final double size;

  const _Desc(this.t, {this.size = 17});

  @override
  Widget build(BuildContext context) => Text(
    t,
    textAlign: TextAlign.center,
    style: GoogleFonts.poppins(fontSize: size, height: 1.55, color: C.muted),
  );
}

class _Page1 extends StatelessWidget {
  const _Page1();

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 130),
      child: Column(
        children: [
          const SizedBox(height: 40),
          const BagLogo(size: 130),
          const SizedBox(height: 18),
          RichText(
            text: TextSpan(
              style: GoogleFonts.poppins(
                fontSize: 44,
                fontWeight: FontWeight.w700,
                letterSpacing: -1,
                color: C.shop,
              ),
              children: const [
                TextSpan(text: 'Shop'),
                TextSpan(
                  text: 'Easy',
                  style: TextStyle(color: C.orange),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Shop Smart\nLive Better',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 23,
              fontWeight: FontWeight.w600,
              height: 1.3,
              color: C.navy,
            ),
          ),
          const SizedBox(height: 28),
          const ShoppingScene(height: 230, heart: true),
          const SizedBox(height: 26),
          const _Desc(
            'Discover amazing products,\ndeals and offers – all in one place.',
            size: 16.5,
          ),
        ],
      ),
    ),
  );
}

class _Page2 extends StatelessWidget {
  const _Page2();

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 130),
      child: Column(
        children: [
          const SizedBox(height: 60),
          const ShoppingScene(height: 270, tag: true),
          const SizedBox(height: 44),
          const _Title('Discover Amazing', 'Products'),
          const SizedBox(height: 14),
          const _Desc('Get the best quality products\nat unbeatable prices.'),
        ],
      ),
    ),
  );
}

class _Page3 extends StatelessWidget {
  const _Page3();

  @override
  Widget build(BuildContext context) => SafeArea(
    child: SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 130),
      child: Column(
        children: [
          const SizedBox(height: 50),
          const DeliveryScene(),
          const SizedBox(height: 28),
          const _Title('Fast & Reliable\nDelivery'),
          const SizedBox(height: 14),
          const _Desc('Get your orders delivered\nright to your doorstep.'),
        ],
      ),
    ),
  );
}

/* ---------------- Illustrations ----------------
   Exact images chahiye? PNG export karke assets/images/ mein daalein:
   scene.png (screen 1 & 2) aur delivery.png (screen 3). Neeche wale
   widgets pehle asset try karte hain, na mile to drawn version dikhate hain. */

class ShoppingScene extends StatelessWidget {
  final double height;
  final bool heart, tag;

  const ShoppingScene({
    super.key,
    required this.height,
    this.heart = false,
    this.tag = false,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/Onboarding screen1',
      height: height,
      errorBuilder: (_, __, ___) => _drawn(),
    );
  }

  Widget _drawn() {
    final k = height / 250;
    Widget at(double l, double t, Widget w) =>
        Positioned(left: l * k, top: t * k, child: w);
    return SizedBox(
      width: 340 * k,
      height: height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          at(
            10,
            20,
            Container(
              width: 320 * k,
              height: 220 * k,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF2FC),
                borderRadius: BorderRadius.circular(110 * k),
              ),
            ),
          ),
          // yellow bag
          at(205, 90, Bag(w: 100 * k, h: 150 * k, color: C.yellow)),
          // phone
          at(
            110,
            5,
            Container(
              width: 125 * k,
              height: 240 * k,
              padding: EdgeInsets.all(8 * k),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22 * k),
                border: Border.all(
                  color: const Color(0xFF1D5FC4),
                  width: 5 * k,
                ),
              ),
              child: Column(
                children: [
                  SizedBox(height: 20 * k),
                  Container(
                    width: 70 * k,
                    height: 62 * k,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4A90F0),
                      borderRadius: BorderRadius.circular(10 * k),
                    ),
                    child: Icon(
                      Icons.shopping_cart_outlined,
                      color: Colors.white,
                      size: 38 * k,
                    ),
                  ),
                  SizedBox(height: 14 * k),
                  for (final w in [40.0, 68.0, 68.0])
                    Container(
                      margin: EdgeInsets.only(bottom: 8 * k),
                      width: w * k,
                      height: 6 * k,
                      decoration: BoxDecoration(
                        color: const Color(0xFFBCD3F5),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  const Spacer(),
                  Container(
                    width: 62 * k,
                    height: 20 * k,
                    decoration: BoxDecoration(
                      color: const Color(0xFF3B8CFF),
                      borderRadius: BorderRadius.circular(10 * k),
                    ),
                  ),
                  SizedBox(height: 10 * k),
                ],
              ),
            ),
          ),
          // purple + pink bags
          at(
            20,
            105,
            Bag(w: 105 * k, h: 140 * k, color: const Color(0xFF9B4CF0)),
          ),
          at(
            72,
            165,
            Bag(
              w: 72 * k,
              h: 80 * k,
              color: const Color(0xFFFF4B7E),
              smile: true,
            ),
          ),
          // gift
          at(185, 170, Gift(size: 90 * k)),
          if (heart)
            at(262, 20, Icon(Icons.favorite, color: C.orange, size: 36 * k)),
          if (tag)
            at(
              -5,
              15,
              Transform.rotate(
                angle: -.4,
                child: Icon(Icons.sell_rounded, color: C.yellow, size: 56 * k),
              ),
            ),
        ],
      ),
    );
  }
}

class DeliveryScene extends StatelessWidget {
  const DeliveryScene({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/Onboarding screen3',
      height: 260,
      errorBuilder: (_, __, ___) => SizedBox(
        width: 320,
        height: 260,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 220,
              height: 220,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F1FB),
                shape: BoxShape.circle,
              ),
            ),
            const Positioned(
              top: 0,
              right: 40,
              child: Icon(
                Icons.location_on,
                color: Color(0xFFF0473C),
                size: 70,
              ),
            ),
            const Positioned(
              top: 10,
              left: 10,
              child: Icon(
                Icons.timer_outlined,
                color: Color(0xFF1F6FE0),
                size: 70,
              ),
            ),
            const Icon(
              Icons.delivery_dining,
              color: Color(0xFF2A86F5),
              size: 200,
            ),
          ],
        ),
      ),
    );
  }
}

class Bag extends StatelessWidget {
  final double w, h;
  final Color color;
  final bool smile;

  const Bag({
    super.key,
    required this.w,
    required this.h,
    required this.color,
    this.smile = false,
  });

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(w, h), painter: _BagPainter(color, smile));
}

class _BagPainter extends CustomPainter {
  final Color color;
  final bool smile;

  _BagPainter(this.color, this.smile);

  @override
  void paint(Canvas c, Size s) {
    final top = s.height * .28;
    final body = Path()
      ..moveTo(s.width * .1, top)
      ..lineTo(s.width * .9, top)
      ..lineTo(s.width, s.height)
      ..lineTo(0, s.height)
      ..close();
    c.drawPath(body, Paint()..color = color);
    final stroke = Paint()
      ..color = smile ? C.yellow : C.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * .07
      ..strokeCap = StrokeCap.round;
    c.drawArc(
      Rect.fromLTWH(s.width * .3, 0, s.width * .4, top * 1.6),
      3.14,
      3.14,
      false,
      Paint()
        ..color = C.navy
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.width * .07
        ..strokeCap = StrokeCap.round,
    );
    if (smile) {
      c.drawArc(
        Rect.fromLTWH(
          s.width * .3,
          s.height * .45,
          s.width * .4,
          s.height * .3,
        ),
        0,
        3.14,
        false,
        stroke,
      );
    }
  }

  @override
  bool shouldRepaint(_) => false;
}

class Gift extends StatelessWidget {
  final double size;

  const Gift({super.key, required this.size});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          height: size * .8,
          decoration: BoxDecoration(
            color: const Color(0xFF1F7BFF),
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        Container(
          width: size * .2,
          height: size * .8,
          color: const Color(0xFFFFB81C),
        ),
        Positioned(
          top: 0,
          child: Icon(
            Icons.card_giftcard_rounded,
            size: 0,
            color: Colors.transparent,
          ),
        ),
        Positioned(
          top: -size * .02,
          child: Icon(
            Icons.local_florist_rounded,
            color: const Color(0xFFFFB81C),
            size: size * .35,
          ),
        ),
      ],
    ),
  );
}

class BagLogo extends StatelessWidget {
  final double size;

  const BagLogo({super.key, required this.size});

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size, size), painter: _LogoPainter());
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final body = Path()
      ..moveTo(s.width * .25, s.height * .3)
      ..lineTo(s.width * .75, s.height * .3)
      ..lineTo(s.width * .85, s.height * .85)
      ..quadraticBezierTo(
        s.width * .86,
        s.height * .92,
        s.width * .78,
        s.height * .92,
      )
      ..lineTo(s.width * .22, s.height * .92)
      ..quadraticBezierTo(
        s.width * .14,
        s.height * .92,
        s.width * .15,
        s.height * .85,
      )
      ..close();
    c.drawPath(
      body,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFFFE000), Color(0xFFFF9A0A)],
        ).createShader(Offset.zero & s),
    );
    c.drawRect(
      Rect.fromLTWH(s.width * .25, s.height * .3, s.width * .5, s.height * .08),
      Paint()..color = const Color(0xFFA89268),
    );
    c.drawArc(
      Rect.fromLTWH(
        s.width * .33,
        s.height * .02,
        s.width * .34,
        s.height * .56,
      ),
      3.14,
      3.14,
      false,
      Paint()
        ..color = C.shop
        ..style = PaintingStyle.stroke
        ..strokeWidth = s.width * .07
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_) => false;
}

class BgPainter extends CustomPainter {
  const BgPainter();

  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    c.drawPath(
      Path()
        ..moveTo(0, 0)
        ..lineTo(w * .4, 0)
        ..cubicTo(w * .4, h * .04, w * .33, h * .07, w * .26, h * .07)
        ..cubicTo(w * .18, h * .08, w * .15, h * .12, w * .06, h * .12)
        ..lineTo(0, h * .11)
        ..close(),
      Paint()..color = const Color(0xFFDCEBFB),
    );
    c.drawPath(
      Path()
        ..moveTo(w, 0)
        ..lineTo(w * .83, 0)
        ..cubicTo(w * .83, h * .06, w * .92, h * .1, w, h * .1)
        ..close(),
      Paint()..color = const Color(0xFFFDE38A),
    );
    c.drawPath(
      Path()
        ..moveTo(0, h * .89)
        ..cubicTo(w * .08, h * .86, w * .15, h * .88, w * .25, h * .93)
        ..cubicTo(w * .35, h * .97, w * .45, h * .99, w * .55, h)
        ..lineTo(0, h)
        ..close(),
      Paint()..color = C.yellow,
    );
    c.drawPath(
      Path()
        ..moveTo(w * .46, h)
        ..cubicTo(w * .65, h * .95, w * .82, h * .91, w, h * .9)
        ..lineTo(w, h)
        ..close(),
      Paint()..color = const Color(0xFF2196FF),
    );
  }

  @override
  bool shouldRepaint(_) => false;
}
