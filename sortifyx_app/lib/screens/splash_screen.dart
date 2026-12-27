import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final delay = Future.delayed(const Duration(seconds: 2));
    String nextRoute = '/login';

    final token = await ApiService.getToken();
    if (token != null && token.isNotEmpty) {
      try {
        final res = await ApiService.get('/auth/me');
        if (res.statusCode == 200) {
          final user = jsonDecode(res.body)['user'] as Map<String, dynamic>;
          nextRoute = (user['is_admin'] == true) ? '/admin-dashboard' : '/home';
        } else {
          await ApiService.clearToken();
        }
      } catch (_) {}
    }

    await delay;
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, nextRoute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/sortifyx_logo.png',
                width: 120,
                height: 120,
              ),
              const SizedBox(height: 28),
              Text(
                'SortifyX',
                style:
                    AppText.display.copyWith(color: Colors.white, fontSize: 34),
              ),
              const SizedBox(height: 48),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
