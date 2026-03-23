// 来源你的原文件（已重构UI） :contentReference[oaicite:0]{index=0}

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'driver_service.dart';

class DriverIncomePage extends StatefulWidget {
  const DriverIncomePage({super.key});

  @override
  State<DriverIncomePage> createState() => _DriverIncomePageState();
}

class _DriverIncomePageState extends State<DriverIncomePage> {
  String selectedTab = 'Daily';

  /// 🎨 JomRide Colors
  static const primary = Color(0xFF2563EB);
  static const secondary = Color(0xFF4F46E5);
  static const accent = Color(0xFF06B6D4);
  static const dark = Color(0xFF334155);
  static const success = Color(0xFF22C55E);
  static const bg = Color(0xFFF5F7FB);

  @override
  Widget build(BuildContext context) {
    final uid = DriverService.currentUid;

    if (uid == null) {
      return const Scaffold(
        body: SafeArea(
          child: Center(child: Text('No logged in driver')),
        ),
      );
    }

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: DriverService.driverStream(uid),
          builder: (context, driverSnapshot) {
            final driverData = driverSnapshot.data?.data() ?? {};

            final totalEarnings =
                (driverData['totalEarnings'] as num?)?.toDouble() ?? 0.0;
            final totalTrips = (driverData['totalTrips'] as num?)?.toInt() ?? 0;
            final cancellationRate =
                (driverData['cancellationRate'] as num?)?.toDouble() ?? 0.0;

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('driver_trip_history')
                  .where('driverId', isEqualTo: uid)
                  .where('status', isEqualTo: 'completed')
                  .snapshots(),
              builder: (context, historySnapshot) {
                final docs = historySnapshot.data?.docs ?? [];
                final breakdown = _buildBreakdown(docs, selectedTab);

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTopBar(context),
                      const SizedBox(height: 18),

                      /// 🔥 HERO CARD（重点视觉）
                      _buildHero(totalEarnings),
                      const SizedBox(height: 16),

                      /// 🔹 Tabs
                      _buildTabSelector(),
                      const SizedBox(height: 24),

                      /// 🔹 Stats
                      _buildStats(totalTrips, cancellationRate),
                      const SizedBox(height: 26),

                      /// 🔹 Breakdown
                      Text(
                        '$selectedTab Breakdown',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: dark,
                        ),
                      ),
                      const SizedBox(height: 12),

                      if (breakdown.isEmpty)
                        _buildEmpty()
                      else
                        ...breakdown.map(
                          (e) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildItem(e['label']!, e['amount']!),
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  /// 🔹 Top Bar
  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Image.asset('assets/images/JomRideLogo.png', height: 28),
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            if (context.mounted) {
              Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
            }
          },
          icon: const Icon(Icons.logout, color: primary),
          label: const Text(
            'Logout',
            style: TextStyle(color: primary, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  /// 🔥 Hero Earnings Card
  Widget _buildHero(double earnings) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primary, secondary],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            blurRadius: 16,
            color: Color(0x332563EB),
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Total Earnings",
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 8),
          Text(
            DriverService.formatCurrency(earnings),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Tabs
  Widget _buildTabSelector() {
    final tabs = ['Daily', 'Weekly', 'Monthly'];

    return Row(
      children: tabs.map((tab) {
        final isSelected = selectedTab == tab;

        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => selectedTab = tab),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              height: 44,
              decoration: BoxDecoration(
                color: isSelected ? primary : Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  tab,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.white : dark,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// 🔹 Stats Row
  Widget _buildStats(int trips, double cancelRate) {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            'Trips',
            '$trips',
            accent,
            Icons.local_taxi,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _statCard(
            'Cancellation',
            '${cancelRate.toStringAsFixed(0)}%',
            success,
            Icons.cancel,
          ),
        ),
      ],
    );
  }

  Widget _statCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Breakdown Item
  Widget _buildItem(String label, String amount) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: dark)),
          Text(
            amount,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: secondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        children: [
          Icon(Icons.inbox, size: 40, color: Color(0xFF94A3B8)),
          SizedBox(height: 10),
          Text(
            'No trips yet',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Breakdown Logic（原封不动）
  List<Map<String, String>> _buildBreakdown(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    String tab,
  ) {
    final Map<String, double> grouped = {};

    for (final doc in docs) {
      final data = doc.data();
      final fare = (data['fare'] as num?)?.toDouble() ?? 0.0;
      final timestamp = data['createdAt'];

      if (timestamp is! Timestamp) continue;

      final date = timestamp.toDate();
      String key;

      if (tab == 'Daily') {
        key = '${date.year}-${date.month}-${date.day}';
      } else if (tab == 'Weekly') {
        final firstDayOfYear = DateTime(date.year, 1, 1);
        final weekNumber =
            ((date.difference(firstDayOfYear).inDays) / 7).floor() + 1;
        key = 'Week $weekNumber';
      } else {
        key = '${date.month}/${date.year}';
      }

      grouped[key] = (grouped[key] ?? 0.0) + fare;
    }

    final result = grouped.entries.map((entry) {
      return {
        'label': entry.key,
        'amount': DriverService.formatCurrency(entry.value),
      };
    }).toList();

    result.sort((a, b) => a['label']!.compareTo(b['label']!));
    return result;
  }
}