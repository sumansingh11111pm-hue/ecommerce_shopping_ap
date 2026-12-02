import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:ecommerce_shopping_app/providers/auth_provider.dart';
import 'package:ecommerce_shopping_app/screens/auth/login_screen.dart';
import 'package:ecommerce_shopping_app/screens/home/home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return auth.isLoggedIn ? const HomeScreen() : const LoginScreen();
  }
}
