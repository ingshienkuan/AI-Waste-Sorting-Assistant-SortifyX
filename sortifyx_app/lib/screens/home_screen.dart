import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/bottom_nav.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, dynamic>? _stats;
  String? _username;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final results = await Future.wait([
        ApiService.get('/user/stats'),
        ApiService.get('/auth/me'),
      ]);
      if (!mounted) return;
      if (results[0].statusCode == 200) {
        _stats = jsonDecode(results[0].body) as Map<String, dynamic>;
      }
      if (results[1].statusCode == 200) {
        final user =
            jsonDecode(results[1].body)['user'] as Map<String, dynamic>;
        _username = user['username']?.toString();
      }
      setState(() => _isLoading = false);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadAll,
              color: AppColors.primary,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ---- Gradient header with greeting + points ----
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.fromLTRB(
                          24, MediaQuery.of(context).padding.top + 24, 24, 32),
                      decoration: const BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.only(
                          bottomLeft: Radius.circular(32),
                          bottomRight: Radius.circular(32),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Hello${_username == null ? '' : ', $_username'} 👋',
                                      style: AppText.h1.copyWith(
                                          color: Colors.white),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Let's sort waste today",
                                      style: AppText.body.copyWith(
                                          color: Colors.white
                                              .withOpacity(0.85)),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.refresh,
                                    color: Colors.white),
                                onPressed: _loadAll,
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          // Points "glass" card
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                  color: Colors.white.withOpacity(0.2)),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    borderRadius:
                                        BorderRadius.circular(14),
                                  ),
                                  child: const Icon(Icons.eco,
                                      color: Colors.white, size: 26),
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Your Points',
                                      style: AppText.body.copyWith(
                                          color: Colors.white
                                              .withOpacity(0.85)),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${asInt(_stats?['total_points'])}',
                                      style: AppText.display
                                          .copyWith(color: Colors.white),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(24.0),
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
                                  style: AppText.body.copyWith(
                                      color: AppColors.error)),
                            ),
                            const SizedBox(height: 20),
                          ],

                          // ---- Big scan button with depth ----
                          Center(
                            child: GestureDetector(
                              onTap: () =>
                                  Navigator.pushNamed(context, '/scan'),
                              child: Container(
                                width: 180,
                                height: 180,
                                decoration: BoxDecoration(
                                  gradient: AppColors.primaryGradient,
                                  shape: BoxShape.circle,
                                  boxShadow: AppShadows.raised,
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(18),
                                      decoration: BoxDecoration(
                                        color:
                                            Colors.white.withOpacity(0.15),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.camera_alt,
                                          size: 44, color: Colors.white),
                                    ),
                                    const SizedBox(height: 10),
                                    Text('SCAN',
                                        style: AppText.button.copyWith(
                                            color: Colors.white,
                                            fontSize: 18,
                                            letterSpacing: 1.5)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Center(
                            child: Text(
                              'Tap to scan waste',
                              style: AppText.bodyLight,
                            ),
                          ),
                          const SizedBox(height: 32),

                          // ---- Stat cards ----
                          Row(
                            children: [
                              Expanded(
                                child: _statCard(
                                  icon: Icons.recycling,
                                  iconColor: AppColors.primary,
                                  iconBg: AppColors.primarySoft,
                                  value:
                                      '${asInt(_stats?['total_scans'])}',
                                  label: 'Total Scans',
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _statCard(
                                  icon: Icons.verified,
                                  iconColor: AppColors.accent,
                                  iconBg: AppColors.accentSoft,
                                  value:
                                      '${asDouble(_stats?['accuracy']).toStringAsFixed(0)}%',
                                  label: 'Accuracy',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // ---- Scans today ----
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: AppShadows.soft,
                            ),
                            child: Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: AppColors.primarySoft,
                                        borderRadius:
                                            BorderRadius.circular(12),
                                      ),
                                      child: const Icon(Icons.today,
                                          color: AppColors.primary,
                                          size: 22),
                                    ),
                                    const SizedBox(width: 14),
                                    Text('Scans Today',
                                        style: AppText.h2
                                            .copyWith(fontSize: 15)),
                                  ],
                                ),
                                Text(
                                  '${asInt(_stats?['scans_today'])}',
                                  style: AppText.h1
                                      .copyWith(color: AppColors.primary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: const UserBottomNavBar(currentIndex: 0),
    );
  }

  Widget _statCard({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String value,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(height: 14),
          Text(value, style: AppText.h1),
          const SizedBox(height: 2),
          Text(label, style: AppText.bodyLight),
        ],
      ),
    );
  }
}