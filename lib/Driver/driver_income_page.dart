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
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('driver_trip_history')
              .where('driverId', isEqualTo: uid)
              .snapshots(),
          builder: (context, snapshot) {
            final docs = snapshot.data?.docs ?? [];

            double totalCompletedEarnings = 0.0;
            int completedTrips = 0;
            int cancelledTrips = 0;

            for (final doc in docs) {
              final data = doc.data();
              final status = (data['status'] ?? '').toString().toLowerCase();
              final fare = (data['fare'] as num?)?.toDouble() ?? 0.0;

              if (status == 'completed') {
                completedTrips++;
                totalCompletedEarnings += fare;
              } else if (status == 'cancelled') {
                cancelledTrips++;
              }
            }

            final totalTrips = completedTrips + cancelledTrips;
            final cancellationRate =
                totalTrips > 0 ? (cancelledTrips / totalTrips) * 100 : 0.0;

            final completedDocs = docs.where((doc) {
              final status = (doc.data()['status'] ?? '').toString().toLowerCase();
              return status == 'completed';
            }).toList();

            final breakdown = _buildBreakdown(completedDocs, selectedTab);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopBar(context),
                  const SizedBox(height: 18),
                  _buildHero(totalCompletedEarnings),
                  const SizedBox(height: 16),
                  _buildTabSelector(),
                  const SizedBox(height: 24),
                  _buildStats(completedTrips, cancellationRate),
                  const SizedBox(height: 26),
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
        ),
      ),
    );
  }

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
            'Total Earnings',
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

  DateTime? _extractDate(Map<String, dynamic> data) {
    final dynamic rawDate = data['date'];
    final dynamic rawCreatedAt = data['createdAt'];
    final dynamic rawBookingTime = data['bookingTime'];

    if (rawDate is Timestamp) return rawDate.toDate();
    if (rawDate is DateTime) return rawDate;

    if (rawCreatedAt is Timestamp) return rawCreatedAt.toDate();
    if (rawCreatedAt is DateTime) return rawCreatedAt;

    if (rawBookingTime is Timestamp) return rawBookingTime.toDate();
    if (rawBookingTime is DateTime) return rawBookingTime;
    if (rawBookingTime is String && rawBookingTime.isNotEmpty) {
      return DateTime.tryParse(rawBookingTime);
    }

    return null;
  }

  List<Map<String, String>> _buildBreakdown(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
    String tab,
  ) {
    final Map<String, double> grouped = {};
    final Map<String, DateTime> sortDates = {};

    for (final doc in docs) {
      final data = doc.data();
      final fare = (data['fare'] as num?)?.toDouble() ?? 0.0;
      final date = _extractDate(data);

      if (date == null) continue;

      String key;
      DateTime sortDate;

      if (tab == 'Daily') {
        key =
            '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        sortDate = DateTime(date.year, date.month, date.day);
      } else if (tab == 'Weekly') {
        final startOfWeek = date.subtract(Duration(days: date.weekday - 1));
        final endOfWeek = startOfWeek.add(const Duration(days: 6));
        key =
            '${startOfWeek.day}/${startOfWeek.month} - ${endOfWeek.day}/${endOfWeek.month}/${endOfWeek.year}';
        sortDate = DateTime(
          startOfWeek.year,
          startOfWeek.month,
          startOfWeek.day,
        );
      } else {
        key = '${date.year}-${date.month.toString().padLeft(2, '0')}';
        sortDate = DateTime(date.year, date.month);
      }

      grouped[key] = (grouped[key] ?? 0.0) + fare;
      sortDates[key] = sortDate;
    }

    final result = grouped.entries.map((entry) {
      return {
        'label': entry.key,
        'amount': DriverService.formatCurrency(entry.value),
      };
    }).toList();

    result.sort((a, b) {
      final da = sortDates[a['label']!] ?? DateTime(1970);
      final db = sortDates[b['label']!] ?? DateTime(1970);
      return db.compareTo(da);
    });

    return result;
  }
}