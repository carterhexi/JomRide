import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'driver_firestore_service.dart';
import 'driver_ride_request_page.dart';
import 'driver_service.dart';

class DriverHomePage extends StatelessWidget {
  const DriverHomePage({super.key});

  static const Color primaryBlue = Color(0xFF2563EB);
  static const Color secondaryIndigo = Color(0xFF4F46E5);
  static const Color accentCyan = Color(0xFF06B6D4);
  static const Color darkSlate = Color(0xFF334155);
  static const Color successGreen = Color(0xFF22C55E);
  static const Color pageBg = Color(0xFFF5F7FB);

  @override
  Widget build(BuildContext context) {
    final uid = DriverService.currentUid;

    if (uid == null) {
      return const Scaffold(
        backgroundColor: pageBg,
        body: SafeArea(
          child: Center(
            child: Text('No logged in driver'),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: pageBg,
      body: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: DriverService.driverStream(uid),
          builder: (context, snapshot) {
            final data = snapshot.data?.data() ?? {};

            final isOnline = data['isOnline'] as bool? ?? false;
            final totalEarnings =
                (data['totalEarnings'] as num?)?.toDouble() ?? 0.0;
            final totalTrips = (data['totalTrips'] as num?)?.toInt() ?? 0;
            final rating = (data['rating'] as num?)?.toDouble() ?? 0.0;
            final driverName =
                ((data['name'] as String?)?.trim().isNotEmpty ?? false)
                    ? (data['name'] as String).trim()
                    : 'Driver';

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildTopBar(context),
                  const SizedBox(height: 18),
                  _buildHeroCard(
                    driverName: driverName,
                    isOnline: isOnline,
                    totalEarnings: totalEarnings,
                  ),
                  const SizedBox(height: 16),
                  _buildStatsRow(
                    totalTrips: totalTrips,
                    rating: rating,
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: const [
                      Text(
                        'New Ride Requests',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: darkSlate,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    isOnline
                        ? 'Available requests for you right now'
                        : 'Go online to start receiving ride requests',
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (!isOnline) _buildOfflineCard() else _buildPendingRequests(),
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
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                blurRadius: 10,
                color: Color(0x14000000),
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Image.asset(
            'assets/images/JomRideLogo.png',
            height: 28,
          ),
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: () async {
            await FirebaseAuth.instance.signOut();
            if (context.mounted) {
              Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
            }
          },
          style: TextButton.styleFrom(
            foregroundColor: primaryBlue,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          icon: const Icon(Icons.logout),
          label: const Text(
            'Logout',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroCard({
    required String driverName,
    required bool isOnline,
    required double totalEarnings,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primaryBlue, secondaryIndigo],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            blurRadius: 18,
            color: Color(0x222563EB),
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: Color(0x33FFFFFF),
                child: Icon(
                  Icons.person,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Welcome back, $driverName',
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: isOnline
                      ? const Color(0x26FFFFFF)
                      : const Color(0x1A000000),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: isOnline ? successGreen : Colors.white30,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isOnline ? successGreen : Colors.white54,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      isOnline ? 'Online' : 'Offline',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            "Today's Earnings",
            style: TextStyle(
              fontSize: 14,
              color: Color(0xCCFFFFFF),
            ),
          ),
          const SizedBox(height: 6),
          StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('driver_trip_history')
                .where('driverId', isEqualTo: DriverService.currentUid)
                .where('status', isEqualTo: 'completed')
                .snapshots(),
            builder: (context, snapshot) {
              double todayEarnings = 0.0;

              if (snapshot.hasData) {
                final now = DateTime.now();

                for (final doc in snapshot.data!.docs) {
                  final data = doc.data();

                  final fare = (data['fare'] as num?)?.toDouble() ?? 0.0;
                  final timestamp = data['createdAt'];

                  if (timestamp is Timestamp) {
                    final date = timestamp.toDate();

                    final isToday =
                        date.year == now.year &&
                        date.month == now.month &&
                        date.day == now.day;

                    if (isToday) {
                      todayEarnings += fare;
                    }
                  }
                }
              }

              return Text(
                DriverService.formatCurrency(todayEarnings),
                style: const TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  height: 1,
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0x1FFFFFFF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: const [
                Icon(
                  Icons.trending_up,
                  color: Colors.white,
                  size: 18,
                ),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Keep going — more trips mean higher daily earnings.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow({
    required int totalTrips,
    required double rating,
  }) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            title: 'Completed Trips',
            value: '$totalTrips',
            icon: Icons.local_taxi_outlined,
            iconBg: const Color(0xFFE0F2FE),
            iconColor: accentCyan,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            title: 'Driver Rating',
            value: rating > 0 ? '${rating.toStringAsFixed(1)} ★' : '5.0 ★',
            icon: Icons.star_rounded,
            iconBg: const Color(0xFFEEF2FF),
            iconColor: secondaryIndigo,
          ),
        ),
      ],
    );
  }

  Widget _buildOfflineCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            color: Color(0x10000000),
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.power_settings_new,
              size: 30,
              color: primaryBlue,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'You are currently offline',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: darkSlate,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Turn on Working Status from your profile to start receiving ride requests.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: Colors.black54,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPendingRequests() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: DriverFirestoreService.pendingRequestsStream(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: primaryBlue,
              ),
            ),
          );
        }

        final docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: const [
                Icon(
                  Icons.inbox_outlined,
                  size: 42,
                  color: Color(0xFF94A3B8),
                ),
                SizedBox(height: 10),
                Text(
                  'No ride requests available',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: darkSlate,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'New requests will appear here when customers book a ride.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          );
        }

        return Column(
          children: docs.map((doc) {
            final request = {...doc.data(), 'docId': doc.id};

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildRequestCard(request, context),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildRequestCard(Map<String, dynamic> request, BuildContext context) {
    final fare = (request['fare'] as num?)?.toDouble() ?? 0.0;

    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DriverRideRequestPage(request: request),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              blurRadius: 10,
              color: Color(0x10000000),
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [primaryBlue, accentCyan],
                ),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.person,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (request['customerName'] as String?) ?? '-',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: darkSlate,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${request['pickup'] ?? '-'} → ${request['dropoff'] ?? '-'}',
                    style: const TextStyle(
                      fontSize: 13.5,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          request['duration']?.toString() ?? '-',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: primaryBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        DriverService.formatCurrency(fare),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: secondaryIndigo,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: darkSlate,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconBg;
  final Color iconColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            blurRadius: 10,
            color: Color(0x10000000),
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: iconColor,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: DriverHomePage.darkSlate,
            ),
          ),
        ],
      ),
    );
  }
}