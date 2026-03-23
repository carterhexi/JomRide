import 'package:cloud_firestore/cloud_firestore.dart';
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
          child: Center(
            child: Text('No logged in driver'),
          ),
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
            final totalTrips =
                (driverData['totalTrips'] as num?)?.toInt() ?? 0;
            final totalIncentives =
                (driverData['totalIncentives'] as num?)?.toDouble() ?? 0.0;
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
                      _buildHeader(),
                      const SizedBox(height: 20),
                      const Text(
                        'Income Overview',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildTabSelector(),
                      const SizedBox(height: 20),
                      const Text(
                        'Earnings Overview',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildSummaryGrid(
                        totalEarnings: totalEarnings,
                        totalTrips: totalTrips,
                        totalIncentives:
                            DriverService.formatCurrency(totalIncentives),
                        cancellationRate:
                            '${cancellationRate.toStringAsFixed(0)}%',
                      ),
                      const SizedBox(height: 24),
                      Text(
                        '$selectedTab Breakdown',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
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

  Widget _buildHeader() {
    return const Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'JomRide',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        CircleAvatar(
          radius: 22,
          child: Icon(Icons.person),
        ),
      ],
    );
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
                  color: isSelected ? Colors.black : Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.black12),
                ),
                child: Center(
                  child: Text(
                    tab,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: isSelected ? Colors.white : Colors.black,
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
    required String totalIncentives,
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
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                'Number of Trips',
                '$totalTrips',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                'Cancellation Rate',
                cancellationRate,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                'Total Incentives',
                totalIncentives,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(String title, String value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            color: Colors.black12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            value,
            style: const TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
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
        boxShadow: const [
          BoxShadow(
            blurRadius: 8,
            color: Colors.black12,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            amount,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyBreakdown() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Center(
        child: Text(
          'No completed trip data',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}