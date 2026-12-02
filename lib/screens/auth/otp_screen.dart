import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../home/home_screen.dart';
import 'auth_widgets.dart';

class OtpScreen extends StatefulWidget {
  final String contact;
  const OtpScreen({super.key, required this.contact});

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int _otpLength = 6;
  static const int _timerSeconds = 30;

  final _otpController = TextEditingController();
  final _focusNode = FocusNode();

  Timer? _timer;
  int _secondsLeft = _timerSeconds;
  bool _isVerifying = false;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _secondsLeft = _timerSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  void _resend() {
    _otpController.clear();
    _startTimer();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('OTP resent successfully')));
  }

  Future<void> _verify() async {
    if (_otpController.text.length != _otpLength) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter the 6 digit OTP')),
      );
      return;
    }

    setState(() => _isVerifying = true);

    // TODO: yaha apni API se OTP verify karo.
    await Future.delayed(const Duration(milliseconds: 800));

    if (!mounted) return;
    setState(() => _isVerifying = false);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
    );
  }

  String get _timeText {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  Widget _box(int index) {
    final text = _otpController.text;
    final filled = index < text.length;
    final active = index == text.length && _focusNode.hasFocus;
    return Container(
      width: 48,
      height: 58,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active || filled ? ShopColors.blue : ShopColors.border,
          width: 1.5,
        ),
      ),
      child: Text(
        filled ? text[index] : '',
        style: const TextStyle(
            fontSize: 24, fontWeight: FontWeight.w700, color: ShopColors.navy),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthBackground(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
                icon: const Icon(Icons.arrow_back, color: ShopColors.navy),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            BrandHeader(top: const GradientBag(size: 88)),
            const SizedBox(height: 30),
            const Text(
              'Verify OTP',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: ShopColors.navy),
            ),
            const SizedBox(height: 8),
            const Text('Enter the 6 digit code sent to',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: ShopColors.greyText)),
            const SizedBox(height: 4),
            Text(widget.contact,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: ShopColors.navy)),
            const SizedBox(height: 26),

            // 6 boxes + invisible text field on top
            GestureDetector(
              onTap: () => _focusNode.requestFocus(),
              child: SizedBox(
                height: 58,
                child: Stack(
                  children: [
                    AnimatedBuilder(
                      animation: Listenable.merge([_otpController, _focusNode]),
                      builder: (_, __) => Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(_otpLength, _box),
                      ),
                    ),
                    Positioned.fill(
                      child: Opacity(
                        opacity: 0,
                        child: TextField(
                          controller: _otpController,
                          focusNode: _focusNode,
                          keyboardType: TextInputType.number,
                          maxLength: _otpLength,
                          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                          decoration: const InputDecoration(
                              counterText: '', border: InputBorder.none),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 26),
            PrimaryButton(label: 'Verify', loading: _isVerifying, onPressed: _verify),
            const SizedBox(height: 22),
            _secondsLeft > 0
                ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Resend OTP in ',
                    style: TextStyle(color: ShopColors.greyText, fontSize: 16)),
                Text(_timeText,
                    style: const TextStyle(
                        color: ShopColors.blue,
                        fontSize: 16,
                        fontWeight: FontWeight.w700)),
              ],
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Didn't receive the code? ",
                    style: TextStyle(color: ShopColors.greyText, fontSize: 16)),
                GestureDetector(
                  onTap: _resend,
                  child: const Text('Resend',
                      style: TextStyle(
                          color: ShopColors.blue,
                          fontSize: 16,
                          fontWeight: FontWeight.w700)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}