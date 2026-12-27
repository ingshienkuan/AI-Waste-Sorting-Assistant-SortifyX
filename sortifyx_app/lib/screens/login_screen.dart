import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isUserTab = true;
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (email.isEmpty || password.isEmpty) {
      _toast('Please enter email and password', isError: true);
      return;
    }
    final emailOk = RegExp(r'^[\w.\-+]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(email);
    if (!emailOk) {
      _toast('Please enter a valid email address', isError: true);
      return;
    }

    setState(() => _isLoading = true);
    try {
      final response = await ApiService.post('/auth/login', {
        'email': email,
        'password': password,
        'is_admin': !_isUserTab,
      });

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() => _isLoading = false);

      if (response.statusCode == 200) {
        await ApiService.saveToken(data['access_token'] as String);
        final user = UserModel.fromJson(data['user'] as Map<String, dynamic>);
        if (!mounted) return;
        _toast('Welcome back, ${user.username}!');
        Navigator.pushReplacementNamed(
          context,
          user.isAdmin ? '/admin-dashboard' : '/home',
        );
      } else {
        _toast(data['error']?.toString() ?? 'Login failed', isError: true);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _toast(e.message, isError: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _toast('Unexpected error: $e', isError: true);
    }
  }

  Future<void> _forgotPassword() async {
  final controller = TextEditingController(text: _emailController.text.trim());
  final email = await showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Forgot Password'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
              'Enter your registered email. The admin will be notified to reset '
              'your password to the default password.'),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.email_outlined),
              hintText: 'you@example.com',
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel')),
        TextButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('Send Request')),
      ],
    ),
  );

  if (email == null || email.isEmpty) return;
  try {
    final response = await ApiService.requestPasswordReset(email);
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (!mounted) return;
    _toast(data['message']?.toString() ??
        'Request sent to the admin.');
  } catch (e) {
    if (!mounted) return;
    _toast('Could not send request. Please try again.', isError: true);
  }
}

  void _toast(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppColors.error : AppColors.success,
      duration: const Duration(seconds: 3),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final accentColor =
        _isUserTab ? AppColors.primary : AppColors.accent;
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
              24, MediaQuery.of(context).padding.top + 40, 24, 24),
          child: Column(
            children: [
              // Logo with gradient ring
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  gradient: AppColors.primaryGradient,
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.raised,
                ),
                child: const Icon(Icons.recycling,
                    size: 48, color: Colors.white),
              ),
              const SizedBox(height: 20),
              Text('SortifyX', style: AppText.display),
              const SizedBox(height: 4),
              Text('Welcome back', style: AppText.body),
              const SizedBox(height: 36),

              // User / Admin tabs
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  children: [
                    Expanded(child: _buildTab(label: 'User', isUser: true)),
                    Expanded(child: _buildTab(label: 'Admin', isUser: false)),
                  ],
                ),
              ),
              const SizedBox(height: 28),

              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  hintText: 'Email',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                keyboardType: TextInputType.emailAddress,
                enabled: !_isLoading,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  hintText: 'Password',
                  prefixIcon: Icon(Icons.lock_outline),
                ),
                obscureText: true,
                enabled: !_isLoading,
                onSubmitted: (_) => _login(),
              ),
              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text('LOGIN'),
                ),
              ),
              if (_isUserTab) ...[
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _isLoading
                        ? null
                        : () => Navigator.pushNamed(context, '/register'),
                    child: const Text('REGISTER'),
                  ),
                ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: _isLoading ? null : _forgotPassword,
                  child: const Text('Forgot Password? Contact admin'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab({required String label, required bool isUser}) {
    final selected = _isUserTab == isUser;
    final color = isUser ? AppColors.primary : AppColors.accent;
    return GestureDetector(
      onTap: () => setState(() => _isUserTab = isUser),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 13),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          boxShadow: selected ? AppShadows.soft : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isUser ? Icons.person_outline : Icons.shield_outlined,
              size: 18,
              color: selected ? color : AppColors.textLight,
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: AppText.label.copyWith(
                color: selected ? color : AppColors.textLight,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}