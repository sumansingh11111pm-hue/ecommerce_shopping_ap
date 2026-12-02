import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import 'auth_widgets.dart';
import 'otp_screen.dart';
import 'signup_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _rememberMe = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final error = await LocalAuthService.login(
      id: _idController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    // Login ok -> Verify OTP screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OtpScreen(contact: _idController.text.trim()),
      ),
    );
  }

  String? _validateId(String? value) {
    final v = value?.trim() ?? '';
    final isEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v);
    final isPhone = RegExp(r'^\+?\d{10,13}$').hasMatch(v);
    if (!isEmail && !isPhone) return 'Enter a valid email or phone number';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AuthBackground(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BrandHeader(top: const GradientBag(size: 88)),
              const SizedBox(height: 24),
              const Text(
                'Welcome Back!',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: ShopColors.navy),
              ),
              const SizedBox(height: 6),
              const Text(
                'Sign in to continue your shopping journey',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: ShopColors.greyText),
              ),
              const SizedBox(height: 24),
              AuthField(
                controller: _idController,
                hint: 'Email address or Phone number',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                validator: _validateId,
              ),
              const SizedBox(height: 14),
              AuthField(
                controller: _passwordController,
                hint: 'Password',
                icon: Icons.lock_outline,
                isPassword: true,
                validator: (v) =>
                (v == null || v.isEmpty) ? 'Enter your password' : null,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: Checkbox(
                      value: _rememberMe,
                      side: const BorderSide(
                          color: ShopColors.greyText, width: 1.5),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4)),
                      onChanged: (v) => setState(() => _rememberMe = v ?? false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Text('Remember me',
                      style: TextStyle(color: ShopColors.navy, fontSize: 16)),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Forgot password coming soon')),
                      );
                    },
                    child: const Text('Forgot Password?',
                        style: TextStyle(
                            color: ShopColors.blue,
                            fontSize: 16,
                            fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              PrimaryButton(label: 'Login', loading: _isLoading, onPressed: _login),
              const SizedBox(height: 18),
              const OrDivider(),
              const SizedBox(height: 18),
              SocialButton(
                label: 'Continue with Google',
                icon: const GoogleIcon(),
                onPressed: () {},
              ),
              const SizedBox(height: 12),
              SocialButton(
                label: 'Continue with Facebook',
                icon: const FacebookIcon(),
                onPressed: () {},
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? ",
                      style: TextStyle(color: ShopColors.greyText, fontSize: 16)),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SignupScreen()),
                    ),
                    child: const Text('Sign Up',
                        style: TextStyle(
                            color: ShopColors.blue,
                            fontSize: 17,
                            fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}