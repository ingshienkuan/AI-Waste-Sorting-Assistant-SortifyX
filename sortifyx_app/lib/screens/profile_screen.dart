import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/bottom_nav.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _user;
  Map<String, dynamic>? _stats;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        ApiService.get('/auth/me'),
        ApiService.get('/user/stats'),
      ]);
      if (!mounted) return;
      if (results[0].statusCode == 200) {
        _user = jsonDecode(results[0].body)['user'] as Map<String, dynamic>;
      }
      if (results[1].statusCode == 200) {
        _stats = jsonDecode(results[1].body) as Map<String, dynamic>;
      }
      setState(() => _isLoading = false);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _logout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Log out?', style: AppText.h2),
        content: Text('You will need to log in again to use the app.',
            style: AppText.body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: AppText.button
                    .copyWith(color: AppColors.textMedium, fontSize: 14)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Log Out',
                style: AppText.button
                    .copyWith(color: AppColors.error, fontSize: 14)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ApiService.clearToken();
    } catch (_) {
      // Even if clearing the cached token fails, continue to the login screen.
    }
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/login', (_) => false);
  }

  Future<void> _changePassword() async {
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Change Password', style: AppText.h2),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: currentCtrl,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Current password'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: newCtrl,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'New password'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                    labelText: 'Confirm new password'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Cancel',
                style: AppText.button
                    .copyWith(color: AppColors.textMedium, fontSize: 14)),
          ),
          ElevatedButton(
            onPressed: () {
              if (newCtrl.text.length < 6) {
                ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                    content:
                        Text('New password must be at least 6 chars')));
                return;
              }
              if (newCtrl.text != confirmCtrl.text) {
                ScaffoldMessenger.of(ctx).showSnackBar(const SnackBar(
                    content: Text('Passwords do not match')));
                return;
              }
              Navigator.pop(ctx, true);
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );

    if (result != true) {
      currentCtrl.dispose();
      newCtrl.dispose();
      confirmCtrl.dispose();
      return;
    }

    try {
      final response = await ApiService.post('/auth/change-password', {
        'current_password': currentCtrl.text,
        'new_password': newCtrl.text,
      });
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (!mounted) return;
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Password changed'),
            backgroundColor: AppColors.success));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(data['error']?.toString() ?? 'Failed'),
            backgroundColor: AppColors.error));
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.message), backgroundColor: AppColors.error));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Unexpected error: $e'),
          backgroundColor: AppColors.error));
    } finally {
      currentCtrl.dispose();
      newCtrl.dispose();
      confirmCtrl.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _userHeader(),
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        children: [
                          if (_error != null) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: AppColors.error.withOpacity(0.08),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(_error!,
                                  style: AppText.body
                                      .copyWith(color: AppColors.error)),
                            ),
                            const SizedBox(height: 16),
                          ],
                          Row(
                            children: [
                              Expanded(
                                child: _statCard(
                                    'Total Points',
                                    '${asInt(_stats?['total_points'])}',
                                    Icons.stars,
                                    AppColors.accent,
                                    AppColors.accentSoft),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _statCard(
                                    'Total Scans',
                                    '${asInt(_stats?['total_scans'])}',
                                    Icons.camera_alt,
                                    AppColors.primary,
                                    AppColors.primarySoft),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _statCard(
                                    'Accuracy',
                                    '${asDouble(_stats?['accuracy']).toStringAsFixed(0)}%',
                                    Icons.verified,
                                    AppColors.info,
                                    AppColors.info.withOpacity(0.1)),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _statCard(
                                    'Badges',
                                    '${asInt(_stats?['earned_badges'])}',
                                    Icons.military_tech,
                                    const Color(0xFF8E5BC9),
                                    const Color(0xFF8E5BC9)
                                        .withOpacity(0.1)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _actionTile(
                              icon: Icons.lock_outline,
                              title: 'Change Password',
                              onTap: _changePassword),
                          const SizedBox(height: 12),
                          _actionTile(
                              icon: Icons.logout,
                              title: 'Log Out',
                              iconColor: AppColors.error,
                              onTap: _logout),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: const UserBottomNavBar(currentIndex: 4),
    );
  }

  Widget _userHeader() {
    final username = _user?['username']?.toString() ?? '';
    final initials = username.isEmpty
        ? '?'
        : (username.length >= 2
            ? username.substring(0, 2).toUpperCase()
            : username[0].toUpperCase());

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
          24, MediaQuery.of(context).padding.top + 32, 24, 36),
      decoration: const BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border:
                  Border.all(color: Colors.white.withOpacity(0.3), width: 2),
            ),
            child: CircleAvatar(
              radius: 42,
              backgroundColor: Colors.white,
              child: Text(initials,
                  style: AppText.h1.copyWith(
                      color: AppColors.primary, fontSize: 28)),
            ),
          ),
          const SizedBox(height: 14),
          Text(username,
              style: AppText.h1.copyWith(color: Colors.white)),
          const SizedBox(height: 4),
          Text(_user?['email']?.toString() ?? '',
              style: AppText.body
                  .copyWith(color: Colors.white.withOpacity(0.85))),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon,
      Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: bg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 10),
          Text(value, style: AppText.h2),
          const SizedBox(height: 2),
          Text(label, style: AppText.bodyLight),
        ],
      ),
    );
  }

  Widget _actionTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    final c = iconColor ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppShadows.soft,
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: c.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: c, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(title,
                  style: AppText.body.copyWith(
                      fontWeight: FontWeight.w700,
                      color: iconColor ?? AppColors.textDark)),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textLight),
          ],
        ),
      ),
    );
  }
}