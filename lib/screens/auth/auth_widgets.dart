import 'package:flutter/material.dart';

/// Colors used only by the auth screens (matches the design).
class ShopColors {
  static const blue = Color(0xFF0A74FF);
  static const brandBlue = Color(0xFF0B4FC4);
  static const navy = Color(0xFF0B2E6B);
  static const greyText = Color(0xFF6B7AA5);
  static const border = Color(0xFFD9E2F2);
  static const orange = Color(0xFFFF9800);
  static const yellow = Color(0xFFFFC107);
  static const bg = Color(0xFFFBFCFF);
}

/// Page background with soft blobs. Content scrolls normally, so the
/// UI is always full size and readable on any phone.
class AuthBackground extends StatelessWidget {
  final Widget child;
  const AuthBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ShopColors.bg,
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _BlobPainter())),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, cons) => SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: cons.maxHeight),
                  child: Center(
                    child: Padding(
                      // bottom space so text never sits on the bottom waves
                      padding: const EdgeInsets.only(bottom: 90),
                      child: SizedBox(width: double.infinity, child: child),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BlobPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;

    // top-left light blue blob
    final tl = Path()
      ..lineTo(w * 0.38, 0)
      ..cubicTo(w * 0.38, h * 0.06, w * 0.20, h * 0.07, w * 0.10, h * 0.11)
      ..cubicTo(w * 0.05, h * 0.13, w * 0.02, h * 0.13, 0, h * 0.13)
      ..close();
    canvas.drawPath(tl, Paint()..color = const Color(0xFFDDEBFB));

    // top-right yellow circle
    canvas.drawCircle(
        Offset(w * 1.0, 0), w * 0.24, Paint()..color = const Color(0xFFFFE08A));

    // bottom-left yellow wave
    final bl = Path()
      ..moveTo(0, h * 0.89)
      ..cubicTo(w * 0.12, h * 0.875, w * 0.30, h * 0.90, w * 0.42, h * 0.96)
      ..quadraticBezierTo(w * 0.50, h * 0.985, w * 0.55, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
        bl,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFFFFD43B), Color(0xFFFFB020)],
          ).createShader(Rect.fromLTWH(0, h * 0.85, w * 0.6, h * 0.15)));

    // bottom-right blue wave
    final br = Path()
      ..moveTo(w, h * 0.895)
      ..cubicTo(w * 0.80, h * 0.89, w * 0.68, h * 0.93, w * 0.55, h * 0.975)
      ..quadraticBezierTo(w * 0.50, h * 0.99, w * 0.45, h)
      ..lineTo(w, h)
      ..close();
    canvas.drawPath(
        br,
        Paint()
          ..shader = const LinearGradient(
            colors: [Color(0xFF1E88FF), Color(0xFF2E9BFF)],
          ).createShader(Rect.fromLTWH(w * 0.4, h * 0.88, w * 0.6, h * 0.12)));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// "ShopEasy" + tagline. [top] is the bag / illustration above it.
class BrandHeader extends StatelessWidget {
  final Widget top;
  const BrandHeader({super.key, required this.top});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        top,
        const SizedBox(height: 6),
        RichText(
          text: const TextSpan(
            style: TextStyle(
                fontSize: 44, fontWeight: FontWeight.w800, letterSpacing: -1),
            children: [
              TextSpan(text: 'Shop', style: TextStyle(color: ShopColors.brandBlue)),
              TextSpan(text: 'Easy', style: TextStyle(color: ShopColors.orange)),
            ],
          ),
        ),
        const SizedBox(height: 2),
        const Text(
          'Shop Smart\nLive Better',
          textAlign: TextAlign.center,
          style: TextStyle(
              fontSize: 17,
              height: 1.2,
              fontWeight: FontWeight.w700,
              color: ShopColors.navy),
        ),
      ],
    );
  }
}

/// Yellow/orange shopping bag used on the login screen.
class GradientBag extends StatelessWidget {
  final double size;
  const GradientBag({super.key, this.size = 84});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        ShaderMask(
          shaderCallback: (r) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFD600), Color(0xFFFF9800)],
          ).createShader(r),
          child: Icon(Icons.shopping_bag, size: size, color: Colors.white),
        ),
      ],
    );
  }
}

/// Phone + bags + gift illustration used on the signup screen.
class ShopIllustration extends StatelessWidget {
  const ShopIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 220,
      height: 110,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
              left: 20,
              bottom: 8,
              child: Icon(Icons.shopping_bag,
                  size: 62, color: const Color(0xFF9C27F0))),
          Positioned(
              left: 55,
              bottom: 0,
              child: Icon(Icons.shopping_bag,
                  size: 50, color: const Color(0xFFF2406B))),
          Positioned(
            top: 0,
            child: Container(
              width: 60,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFF0B3BB5), width: 4),
              ),
              child: const Center(
                child: Icon(Icons.shopping_cart_outlined,
                    color: ShopColors.blue, size: 30),
              ),
            ),
          ),
          Positioned(
              right: 20,
              bottom: 12,
              child: Icon(Icons.shopping_bag,
                  size: 68, color: const Color(0xFFFFB020))),
          Positioned(
              right: 62,
              bottom: 0,
              child: Icon(Icons.card_giftcard,
                  size: 52, color: const Color(0xFF1E6BE8))),
        ],
      ),
    );
  }
}

/// Rounded text field like the design.
class AuthField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool isPassword;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int? maxLength;

  const AuthField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.isPassword = false,
    this.keyboardType,
    this.validator,
    this.maxLength,
  });

  @override
  State<AuthField> createState() => _AuthFieldState();
}

class _AuthFieldState extends State<AuthField> {
  bool _obscure = true;

  OutlineInputBorder _border(Color c) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(18),
    borderSide: BorderSide(color: c, width: 1.2),
  );

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: widget.isPassword && _obscure,
      keyboardType: widget.keyboardType,
      maxLength: widget.maxLength,
      validator: widget.validator,
      style: const TextStyle(color: ShopColors.navy, fontSize: 16),
      decoration: InputDecoration(
        counterText: '',
        hintText: widget.hint,
        hintStyle: const TextStyle(color: ShopColors.greyText, fontSize: 16),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 20),
        prefixIcon: Icon(widget.icon, color: ShopColors.greyText, size: 26),
        suffixIcon: widget.isPassword
            ? IconButton(
          icon: Icon(
            _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
            color: ShopColors.greyText,
          ),
          onPressed: () => setState(() => _obscure = !_obscure),
        )
            : null,
        enabledBorder: _border(ShopColors.border),
        focusedBorder: _border(ShopColors.blue),
        errorBorder: _border(Colors.redAccent),
        focusedErrorBorder: _border(Colors.redAccent),
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final bool showArrow;

  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.loading = false,
    this.showArrow = true,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 58,
      child: ElevatedButton(
        onPressed: loading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: ShopColors.blue,
          disabledBackgroundColor: ShopColors.blue.withOpacity(0.6),
          foregroundColor: Colors.white,
          elevation: 3,
          shadowColor: ShopColors.blue.withOpacity(0.4),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: loading
            ? const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
              strokeWidth: 2.5, color: Colors.white),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label,
                style: const TextStyle(
                    fontSize: 20, fontWeight: FontWeight.w600)),
            if (showArrow) ...[
              const SizedBox(width: 10),
              const Icon(Icons.arrow_forward, size: 24),
            ],
          ],
        ),
      ),
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    const line = Expanded(child: Divider(color: ShopColors.border, thickness: 1.2));
    return const Row(
      children: [
        SizedBox(width: 8),
        line,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 18),
          child: Text('OR',
              style: TextStyle(
                  color: ShopColors.greyText, fontWeight: FontWeight.w600)),
        ),
        line,
        SizedBox(width: 8),
      ],
    );
  }
}

class SocialButton extends StatelessWidget {
  final String label;
  final Widget icon;
  final VoidCallback onPressed;

  const SocialButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 54,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          side: const BorderSide(color: ShopColors.border, width: 1.2),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(width: 38, child: Center(child: icon)),
            const SizedBox(width: 18),
            Text(label,
                style: const TextStyle(
                    color: ShopColors.navy,
                    fontSize: 17,
                    fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class GoogleIcon extends StatelessWidget {
  const GoogleIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (r) => const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFFEA4335),
          Color(0xFFFBBC05),
          Color(0xFF34A853),
          Color(0xFF4285F4),
        ],
        stops: [0.15, 0.4, 0.65, 0.9],
      ).createShader(r),
      child: const Text('G',
          style: TextStyle(
              fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white)),
    );
  }
}

class FacebookIcon extends StatelessWidget {
  const FacebookIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 34,
      decoration: const BoxDecoration(
          color: Color(0xFF1877F2), shape: BoxShape.circle),
      alignment: Alignment.bottomCenter,
      child: const Text('f',
          style: TextStyle(
              color: Colors.white,
              fontSize: 30,
              height: 1.05,
              fontWeight: FontWeight.w900)),
    );
  }
}