import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/helpers.dart';

// Read-only screen that displays the outcome of a single scan: the detected
// waste type, points earned, any newly awarded badges, disposal tips, and
// updated user stats. All data arrives via route arguments (no API call here).
class ScanResultScreen extends StatelessWidget {
  const ScanResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Pull the scan payload passed in as route arguments; bail out with an
    // error screen if it is missing or malformed.
    final args = ModalRoute.of(context)?.settings.arguments
        as Map<String, dynamic>?;
    if (args == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('No scan data available')),
      );
    }

    // Extract the individual sections from the payload, using safe defaults.
    final scan = args['scan'] as Map<String, dynamic>?;
    final detection = args['detection'] as Map<String, dynamic>?;
    final disposalTips = args['disposal_tips'] as Map<String, dynamic>?;
    final userStats = args['user_stats'] as Map<String, dynamic>?;
    final awardedBadges = (args['awarded_badges'] as List?) ?? const [];

    if (scan == null || detection == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: const Center(child: Text('Invalid scan data')),
      );
    }

    // Derive display values: waste label, points, tips, simulated flag, color.
    final wasteType =
        (detection['waste_type'] ?? 'Unknown').toString().toUpperCase();
    final pointsEarned = asInt(scan['points_earned']);
    final tips = (disposalTips?['tips'] as List?) ?? const [];
    final isSimulated = detection['simulated'] == true;
    final wColor = wasteColor(wasteType);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Result'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              // ---- Result hero card: waste icon + name (+ "simulated" note) ----
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 32),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: AppShadows.card,
                ),
                child: Column(
                  children: [
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          width: 110,
                          height: 110,
                          decoration: BoxDecoration(
                            color: wColor.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                        ),
                        Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color: wColor.withOpacity(0.2),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(wasteIcon(wasteType),
                              size: 42, color: wColor),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      prettyWasteName(wasteType),
                      style: AppText.h1.copyWith(color: AppColors.primary),
                    ),
                    if (isSimulated)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '(simulated — model not loaded)',
                          style: AppText.bodyLight.copyWith(
                              color: AppColors.accent,
                              fontStyle: FontStyle.italic),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ---- Points earned banner: highlights points from this scan ----
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.accentGradient,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: AppShadows.soft,
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.stars,
                          color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Text('Points Earned',
                        style: AppText.body.copyWith(color: Colors.white)),
                    const Spacer(),
                    Text('+$pointsEarned',
                        style: AppText.h1.copyWith(color: Colors.white)),
                  ],
                ),
              ),

              // ---- New badges unlocked by this scan (only shown if any) ----
              if (awardedBadges.isNotEmpty) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8E5BC9).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text('🎉 ', style: TextStyle(fontSize: 16)),
                          Text('New Badge Unlocked!',
                              style: AppText.label.copyWith(
                                  color: const Color(0xFF8E5BC9),
                                  fontWeight: FontWeight.w700)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ...awardedBadges
                          .whereType<Map<String, dynamic>>()
                          .map((m) {
                        return Text(
                          '${m['name']} (+${asInt(m['points_required'])} pts)',
                          style: AppText.body,
                        );
                      }),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // ---- Disposal tips for this waste type (only if provided) ----
              if (tips.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppShadows.soft,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.primarySoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.lightbulb_outline,
                                color: AppColors.primary, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Text('Disposal Tips', style: AppText.h2),
                        ],
                      ),
                      const SizedBox(height: 16),
                      ...tips.map((tip) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.check_circle,
                                    size: 18, color: AppColors.primary),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(tip.toString(),
                                      style: AppText.body),
                                ),
                              ],
                            ),
                          )),
                    ],
                  ),
                ),
              const SizedBox(height: 16),

              // ---- Updated lifetime stats: points / scans / accuracy ----
              if (userStats != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppShadows.soft,
                  ),
                  child: Column(
                    children: [
                      Text('Your Stats', style: AppText.h2),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _stat('Total Points',
                              '${asInt(userStats['total_points'])}'),
                          _statDivider(),
                          _stat('Total Scans',
                              '${asInt(userStats['total_scans'])}'),
                          _statDivider(),
                          _stat('Accuracy',
                              '${asDouble(userStats['accuracy']).toStringAsFixed(0)}%'),
                        ],
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 28),

              // ---- Actions: scan again or return to home ----
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () =>
                      Navigator.pushReplacementNamed(context, '/scan'),
                  child: const Text('Scan Again'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pushNamedAndRemoveUntil(
                      context, '/home', (r) => false),
                  child: const Text('Back to Home'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // A single labeled stat (value on top, caption below) for the stats row.
  Widget _stat(String label, String value) {
    return Column(
      children: [
        Text(value, style: AppText.h1.copyWith(color: AppColors.primary)),
        const SizedBox(height: 4),
        Text(label, style: AppText.bodyLight),
      ],
    );
  }

  // Thin vertical divider between stats.
  Widget _statDivider() {
    return Container(width: 1, height: 36, color: const Color(0xFFE0E8DD));
  }
}