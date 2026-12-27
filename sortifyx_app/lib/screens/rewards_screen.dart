import 'dart:convert';

import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/helpers.dart';
import '../widgets/bottom_nav.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  Map<String, dynamic>? _summary;
  List<dynamic> _earnedBadges = [];
  List<dynamic> _rewards = [];
  bool _isLoading = true;
  bool _isRedeeming = false;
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
        ApiService.get('/rewards/summary'),
        ApiService.get('/badges/earned'),
        ApiService.get('/rewards/available'),
      ]);
      if (!mounted) return;
      if (results[0].statusCode == 200) {
        _summary = jsonDecode(results[0].body) as Map<String, dynamic>;
      }
      if (results[1].statusCode == 200) {
        _earnedBadges =
            (jsonDecode(results[1].body)['badges'] as List?) ?? [];
      }
      if (results[2].statusCode == 200) {
        _rewards =
            (jsonDecode(results[2].body)['rewards'] as List?) ?? [];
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

  Future<void> _redeem(Map<String, dynamic> reward) async {
    final cost = asInt(reward['points_required']);
    final balance = asInt(_summary?['total_points']);
    if (balance < cost) {
      _toast('Not enough points (you have $balance, need $cost)',
          isError: true);
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20)),
        title: Text('Redeem reward?', style: AppText.h2),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(reward['name']?.toString() ?? '',
                style: AppText.body.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark)),
            const SizedBox(height: 8),
            Text(reward['description']?.toString() ?? '',
                style: AppText.body),
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.stars, size: 16, color: AppColors.accent),
                const SizedBox(width: 4),
                Text('$cost points',
                    style: AppText.label.copyWith(
                        color: AppColors.accent,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text('Cancel',
                  style: AppText.button.copyWith(
                      color: AppColors.textMedium, fontSize: 14))),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Redeem')),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isRedeeming = true);
    try {
      final response = await ApiService.post('/rewards/redeem', {
        'points': cost,
        'reward_name': reward['name'],
      });
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() => _isRedeeming = false);

      if (response.statusCode == 200) {
        _toast('Redeemed! Check your email/account for the reward.');
        await _loadAll();
      } else {
        _toast(data['error']?.toString() ?? 'Redemption failed',
            isError: true);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _isRedeeming = false);
      _toast(e.message, isError: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isRedeeming = false);
      _toast('Unexpected error: $e', isError: true);
    }
  }

  void _toast(String msg, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? AppColors.error : AppColors.success,
    ));
  }

  IconData _rewardIcon(String? name) {
    switch (name) {
      case 'card_giftcard':
        return Icons.card_giftcard;
      case 'local_taxi':
        return Icons.local_taxi;
      case 'shopping_bag':
        return Icons.shopping_bag;
      case 'water_drop':
        return Icons.water_drop;
      case 'shopping_basket':
        return Icons.shopping_basket;
      case 'park':
        return Icons.park;
      default:
        return Icons.redeem;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadAll,
                  color: AppColors.primary,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ---- Gradient header with points ----
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.fromLTRB(24,
                              MediaQuery.of(context).padding.top + 24, 24, 32),
                          decoration: const BoxDecoration(
                            gradient: AppColors.primaryGradient,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(32),
                              bottomRight: Radius.circular(32),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Rewards',
                                      style: AppText.h1
                                          .copyWith(color: Colors.white)),
                                  IconButton(
                                    icon: const Icon(Icons.refresh,
                                        color: Colors.white),
                                    onPressed: _loadAll,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text('Total Points',
                                  style: AppText.body.copyWith(
                                      color:
                                          Colors.white.withOpacity(0.85))),
                              const SizedBox(height: 4),
                              Text('${asInt(_summary?['total_points'])}',
                                  style: AppText.display.copyWith(
                                      color: Colors.white, fontSize: 44)),
                              const SizedBox(height: 4),
                              Text('Keep scanning to earn more!',
                                  style: AppText.bodyLight.copyWith(
                                      color:
                                          Colors.white.withOpacity(0.75))),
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
                                    color:
                                        AppColors.error.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(_error!,
                                      style: AppText.body.copyWith(
                                          color: AppColors.error)),
                                ),
                                const SizedBox(height: 16),
                              ],
                              Text('Redeem Points', style: AppText.h2),
                              const SizedBox(height: 4),
                              Text('Use your earned points for real rewards',
                                  style: AppText.bodyLight),
                              const SizedBox(height: 16),
                              if (_rewards.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Center(
                                    child: Text(
                                        'No rewards available right now',
                                        style: AppText.body),
                                  ),
                                )
                              else
                                ..._rewards
                                    .whereType<Map<String, dynamic>>()
                                    .map((r) => _rewardCard(r)),
                              const SizedBox(height: 28),
                              Text('My Badges (${_earnedBadges.length})',
                                  style: AppText.h2),
                              const SizedBox(height: 16),
                              SizedBox(
                                height: 104,
                                child: _earnedBadges.isEmpty
                                    ? Center(
                                        child: Text(
                                            'No badges yet — keep scanning!',
                                            style: AppText.body),
                                      )
                                    : ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: _earnedBadges.length,
                                        itemBuilder: (_, i) {
                                          final ub = _earnedBadges[i];
                                          if (ub is! Map<String, dynamic>) {
                                            return const SizedBox.shrink();
                                          }
                                          final badge = ub['badge']
                                              as Map<String, dynamic>?;
                                          if (badge == null) {
                                            return const SizedBox.shrink();
                                          }
                                          return _badgePill(badge);
                                        },
                                      ),
                              ),
                              const SizedBox(height: 24),
                              _navTile(
                                icon: Icons.bar_chart,
                                iconColor: AppColors.accent,
                                iconBg: AppColors.accentSoft,
                                title: 'Points History',
                                subtitle: 'View all transactions',
                                onTap: () => Navigator.pushNamed(
                                    context, '/points-history'),
                              ),
                              const SizedBox(height: 12),
                              _navTile(
                                icon: Icons.military_tech,
                                iconColor: const Color(0xFF8E5BC9),
                                iconBg: const Color(0xFF8E5BC9)
                                    .withOpacity(0.1),
                                title: 'All Badges',
                                subtitle:
                                    '${asInt(_summary?['total_badges'])} badges available',
                                onTap: () => Navigator.pushNamed(
                                    context, '/badge-collection'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          if (_isRedeeming)
            Container(
              color: Colors.black.withOpacity(0.4),
              child: const Center(
                child:
                    CircularProgressIndicator(color: AppColors.primary),
              ),
            ),
        ],
      ),
      bottomNavigationBar: const UserBottomNavBar(currentIndex: 3),
    );
  }

  Widget _rewardCard(Map<String, dynamic> reward) {
    final cost = asInt(reward['points_required']);
    final balance = asInt(_summary?['total_points']);
    final affordable = balance >= cost;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: AppShadows.soft,
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: affordable
                  ? AppColors.primarySoft
                  : const Color(0xFFEDEFEB),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _rewardIcon(reward['icon']?.toString()),
              color: affordable ? AppColors.primary : AppColors.textLight,
              size: 26,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reward['name']?.toString() ?? '',
                    style: AppText.body.copyWith(
                        fontWeight: FontWeight.w700,
                        color: AppColors.textDark)),
                const SizedBox(height: 2),
                Text(reward['description']?.toString() ?? '',
                    style: AppText.bodyLight,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.stars,
                        size: 14,
                        color: affordable
                            ? AppColors.accent
                            : AppColors.textLight),
                    const SizedBox(width: 4),
                    Text('$cost pts',
                        style: AppText.label.copyWith(
                            color: affordable
                                ? AppColors.accent
                                : AppColors.textLight,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: affordable ? () => _redeem(reward) : null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              disabledBackgroundColor: const Color(0xFFD8DED4),
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              textStyle: AppText.button.copyWith(fontSize: 13),
            ),
            child: Text(affordable ? 'Redeem' : 'Locked'),
          ),
        ],
      ),
    );
  }

  Widget _badgePill(Map<String, dynamic> badge) {
    final name = badge['name']?.toString() ?? 'Badge';
    final iconName = badge['icon']?.toString() ?? '';
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, '/badge-details',
          arguments: {'badge_id': badge['id']}),
      child: Padding(
        padding: const EdgeInsets.only(right: 16),
        child: Column(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
                boxShadow: AppShadows.soft,
              ),
              child: Icon(iconFromName(iconName),
                  size: 28, color: AppColors.primary),
            ),
            const SizedBox(height: 8),
            Text(name, style: AppText.label),
          ],
        ),
      ),
    );
  }

  Widget _navTile({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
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
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                  color: iconBg, borderRadius: BorderRadius.circular(12)),
              child: Icon(icon, color: iconColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: AppText.body.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textDark)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: AppText.bodyLight),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.textLight),
          ],
        ),
      ),
    );
  }
}