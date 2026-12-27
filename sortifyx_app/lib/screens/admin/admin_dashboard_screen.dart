import 'dart:convert';

import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/helpers.dart';
import '../../widgets/bottom_nav.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  Map<String, dynamic>? _stats;
  List<dynamic> _recentUsers = [];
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
        ApiService.get('/admin/dashboard'),
        ApiService.get('/admin/users', query: {'per_page': 3}),
      ]);
      if (!mounted) return;
      if (results[0].statusCode == 200) {
        _stats = jsonDecode(results[0].body) as Map<String, dynamic>;
      }
      if (results[1].statusCode == 200) {
        _recentUsers =
            (jsonDecode(results[1].body)['users'] as List?) ?? [];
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              color: AppColors.adminPrimary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---- Deep teal-blue gradient header ----
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(24,
                          MediaQuery.of(context).padding.top + 24, 24, 28),
                      decoration: const BoxDecoration(
                        gradient: AppColors.adminGradient,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(32),
                          bottomRight: Radius.circular(32),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(Icons.shield,
                                      color: Colors.white, size: 22),
                                  const SizedBox(width: 8),
                                  Text('Admin Panel',
                                      style: AppText.h1
                                          .copyWith(color: Colors.white)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text('System overview & management',
                                  style: AppText.body.copyWith(
                                      color:
                                          Colors.white.withOpacity(0.85))),
                            ],
                          ),
                          IconButton(
                            icon: const Icon(Icons.refresh,
                                color: Colors.white),
                            onPressed: _load,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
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
                          Text('Overview', style: AppText.h2),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _metric(
                                  icon: Icons.people,
                                  color: AppColors.adminPrimary,
                                  bg: AppColors.adminSoft,
                                  label: 'Total Users',
                                  value: '${asInt(_stats?['total_users'])}',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _metric(
                                  icon: Icons.person_pin_circle,
                                  color: AppColors.primary,
                                  bg: AppColors.primarySoft,
                                  label: 'Active',
                                  value:
                                      '${asInt(_stats?['active_users'])}',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _metric(
                                  icon: Icons.camera_alt,
                                  color: const Color(0xFF8E5BC9),
                                  bg: const Color(0xFF8E5BC9)
                                      .withOpacity(0.1),
                                  label: 'Total Scans',
                                  value:
                                      '${asInt(_stats?['total_scans'])}',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _metric(
                                  icon: Icons.today,
                                  color: AppColors.accent,
                                  bg: AppColors.accentSoft,
                                  label: 'Scans Today',
                                  value:
                                      '${asInt(_stats?['scans_today'])}',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _metric(
                                  icon: Icons.verified,
                                  color: AppColors.primary,
                                  bg: AppColors.primarySoft,
                                  label: 'Avg Accuracy',
                                  value:
                                      '${asDouble(_stats?['accuracy']).toStringAsFixed(0)}%',
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _metric(
                                  icon: Icons.trending_up,
                                  color: AppColors.clay,
                                  bg: AppColors.clay.withOpacity(0.1),
                                  label: 'Growth',
                                  value:
                                      '${asDouble(_stats?['growth_percentage']).toStringAsFixed(0)}%',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 28),
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Recent Users', style: AppText.h2),
                              GestureDetector(
                                onTap: () => Navigator.pushNamed(context,
                                    '/admin-user-statistics'),
                                child: Text('See All →',
                                    style: AppText.label.copyWith(
                                        color: AppColors.adminPrimary,
                                        fontWeight: FontWeight.w700)),
                              ),

                              GestureDetector(
  onTap: () => Navigator.pushNamed(context, '/admin-reset-requests'),
  child: Text('Reset Requests →',
      style: AppText.label.copyWith(
          color: AppColors.adminPrimary, fontWeight: FontWeight.w700)),
),
                              
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (_recentUsers.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(24),
                              child: Center(
                                child: Text('No users yet',
                                    style: AppText.body),
                              ),
                            )
                          else
                            ..._recentUsers
                                .whereType<Map<String, dynamic>>()
                                .map((u) => _userTile(u)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: const AdminBottomNavBar(currentIndex: 0),
    );
  }

  Widget _metric({
    required IconData icon,
    required Color color,
    required Color bg,
    required String label,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
                color: bg, borderRadius: BorderRadius.circular(12)),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 14),
          Text(value, style: AppText.h1),
          const SizedBox(height: 2),
          Text(label, style: AppText.bodyLight),
        ],
      ),
    );
  }

  Widget _userTile(Map<String, dynamic> u) {
    final username = u['username']?.toString() ?? '';
    final initials = username.isEmpty
        ? '?'
        : (username.length >= 2
            ? username.substring(0, 2).toUpperCase()
            : username[0].toUpperCase());
    final isActive = u['is_active'] == true;
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/admin-user-details',
          arguments: u),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: AppShadows.soft,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.adminPrimary,
              child: Text(initials,
                  style: AppText.body.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(username,
                      style: AppText.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text(u['email']?.toString() ?? '',
                      style: AppText.bodyLight),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: isActive
                    ? AppColors.primarySoft
                    : AppColors.error.withOpacity(0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                isActive ? 'Active' : 'Inactive',
                style: AppText.label.copyWith(
                  fontSize: 10,
                  color: isActive ? AppColors.primary : AppColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}