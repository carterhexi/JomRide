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
      backgroundColor: const Color(0xFFF5F5F5),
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
                      const SizedBox(height: 20),
                      _buildTabSelector(),
                      const SizedBox(height: 24),
                      const Text(
                        'Earnings Overview',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildSummaryGrid(
                        totalEarnings: totalEarnings,
                        totalTrips: totalTrips,
                        cancellationRate:
                            '${cancellationRate.toStringAsFixed(0)}%',
                      ),
                      const SizedBox(height: 28),
                      Text(
                        '$selectedTab Breakdown',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (breakdown.isEmpty)
                        _buildEmptyBreakdown()
                      else
                        ...breakdown.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _buildIncomeItem(
                              item['label']!,
                              item['amount']!,
                            ),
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

  Widget _buildTopBar(BuildContext context) {
    return Row(
      children: [
        Image.asset(
          'assets/images/JomRideLogo.png',
          height: 40,
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            if (context.mounted) {
              Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
            }
          },
          icon: const Icon(
            Icons.logout,
            color: Color(0xFF2563EB),
          ),
          label: const Text(
            'Logout',
            style: TextStyle(
              color: Color(0xFF2563EB),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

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
        const monthNames = [
          '',
          'January',
          'February',
          'March',
          'April',
          'May',
          'June',
          'July',
          'August',
          'September',
          'October',
          'November',
          'December',
        ];
        key = monthNames[date.month];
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

  Widget _buildTabSelector() {
    final tabs = ['Daily', 'Weekly', 'Monthly'];

    return Row(
      children: tabs.map((tab) {
        final isSelected = selectedTab == tab;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedTab = tab;
                });
              },
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF2563EB) : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    tab,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : const Color(0xFF334155),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSummaryGrid({
    required double totalEarnings,
    required int totalTrips,
    required String cancellationRate,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                'Total Earnings',
                DriverService.formatCurrency(totalEarnings),
                highlight: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                'Trips',
                '$totalTrips',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildSummaryCard(
          'Cancellation Rate',
          cancellationRate,
          fullWidth: true,
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    String title,
    String value, {
    bool fullWidth = false,
    bool highlight = false,
  }) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFF2563EB) : Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: highlight ? Colors.white70 : Colors.black54,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
              color: highlight ? Colors.white : const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeItem(String label, String amount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Color(0xFF334155),
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyBreakdown() {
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
              color: Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }
}