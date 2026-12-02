import 'package:flutter/material.dart';
import '../../services/auth_service.dart';
import 'auth_widgets.dart';
import 'login_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _agreed = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _signup() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please accept Terms & Conditions and Privacy Policy'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final error = await LocalAuthService.signup(
      name: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error)));
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signup successful! Please login.')),
    );

    // Signup success -> Login screen
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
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
              const BrandHeader(top: ShopIllustration()),
              const SizedBox(height: 18),
              const Text(
                'Create Account',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  color: ShopColors.navy,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Join ShopEasy and start your shopping journey',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16, color: ShopColors.greyText),
              ),
              const SizedBox(height: 16),
              AuthField(
                controller: _nameController,
                hint: 'Full Name',
                icon: Icons.person_outline,
                validator: (v) => (v == null || v.trim().length < 2)
                    ? 'Enter your full name'
                    : null,
              ),
              const SizedBox(height: 10),
              AuthField(
                controller: _emailController,
                hint: 'Email address',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  final e = v?.trim() ?? '';
                  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)
                      ? null
                      : 'Enter a valid email address';
                },
              ),
              const SizedBox(height: 10),
              AuthField(
                controller: _phoneController,
                hint: 'Phone number',
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
                maxLength: 13,
                validator: (v) =>
                    RegExp(r'^\+?\d{10,13}$').hasMatch(v?.trim() ?? '')
                    ? null
                    : 'Enter a valid phone number',
              ),
              const SizedBox(height: 10),
              AuthField(
                controller: _passwordController,
                hint: 'Password',
                icon: Icons.lock_outline,
                isPassword: true,
                validator: (v) => (v == null || v.length < 6)
                    ? 'Password must be at least 6 characters'
                    : null,
              ),
              const SizedBox(height: 10),
              AuthField(
                controller: _confirmController,
                hint: 'Confirm Password',
                icon: Icons.lock_outline,
                isPassword: true,
                validator: (v) => v != _passwordController.text
                    ? 'Passwords do not match'
                    : null,
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  SizedBox(
                    width: 28,
                    height: 28,
                    child: Checkbox(
                      value: _agreed,
                      side: const BorderSide(
                        color: ShopColors.greyText,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      onChanged: (v) => setState(() => _agreed = v ?? false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: const [
                        Text(
                          'I agree to the ',
                          style: TextStyle(
                            color: ShopColors.greyText,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'Terms & Conditions',
                          style: TextStyle(
                            color: ShopColors.blue,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          ' and ',
                          style: TextStyle(
                            color: ShopColors.greyText,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'Privacy Policy',
                          style: TextStyle(
                            color: ShopColors.blue,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              PrimaryButton(
                label: 'Sign Up',
                loading: _isLoading,
                onPressed: _signup,
              ),
              const SizedBox(height: 14),
              const OrDivider(),
              const SizedBox(height: 14),
              SocialButton(
                label: 'Continue with Google',
                icon: const GoogleIcon(),
                onPressed: () {},
              ),
              const SizedBox(height: 10),
              SocialButton(
                label: 'Continue with Facebook',
                icon: const FacebookIcon(),
                onPressed: () {},
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Already have an account? ',
                    style: TextStyle(color: ShopColors.greyText, fontSize: 15),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text(
                      'Login',
                      style: TextStyle(
                        color: ShopColors.blue,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
