import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'admin_main_page.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: const AdminAppBar(title: 'Dashboard'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF4F46E5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome, Admin 👋',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'JomRide Control Panel',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                'Platform Overview',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),

              // Stats grid from Firestore
              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('drivers')
                    .snapshots(),
                builder: (context, driversSnap) {
                  if (driversSnap.connectionState == ConnectionState.waiting &&
                      !driversSnap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final driversDocs = driversSnap.data?.docs ?? [];

                  int activeDriversCount = 0;
                  int onlineDrivers = 0;
                  int pendingVerification = 0;
                  int totalTripsFromDrivers = 0;
                  double totalRevenueFromDrivers = 0.0;

                  for (var doc in driversDocs) {
                    final d = doc.data() as Map<String, dynamic>;

                    // Standard Logic: true = Suspended, false/null = Active
                    final isSuspended = d['isSuspended'] == true;

                    if (!isSuspended) {
                      activeDriversCount++; // Only count active drivers
                      if (d['isOnline'] == true)
                        onlineDrivers++; // Only count if active AND online
                    }

                    if (d['verificationStatus'] == 'pending' ||
                        d['verificationStatus'] == null) {
                      pendingVerification++;
                    }

                    totalTripsFromDrivers +=
                        (d['totalTrips'] as num?)?.toInt() ?? 0;

                    totalRevenueFromDrivers +=
                        (d['totalRevenue'] as num?)?.toDouble() ??
                        (d['revenue'] as num?)?.toDouble() ??
                        (d['earnings'] as num?)?.toDouble() ??
                        (d['totalEarnings'] as num?)?.toDouble() ??
                        0.0;
                  }

                  return StreamBuilder<QuerySnapshot>(
                    stream: FirebaseFirestore.instance
                        .collection('driver_trip_history')
                        .snapshots(),
                    builder: (context, tripsSnap) {
                      int finalTotalTrips = totalTripsFromDrivers > 0
                          ? totalTripsFromDrivers
                          : (tripsSnap.data?.docs.length ?? 0);

                      double finalTotalRevenue = totalRevenueFromDrivers;
                      if (finalTotalRevenue == 0.0) {
                        for (final doc in tripsSnap.data?.docs ?? []) {
                          final data = doc.data() as Map<String, dynamic>;
                          finalTotalRevenue +=
                              (data['fare'] as num?)?.toDouble() ?? 0.0;
                        }
                      }

                      return StreamBuilder<QuerySnapshot>(
                        stream: FirebaseFirestore.instance
                            .collection('users')
                            .snapshots(),
                        builder: (context, usersSnap) {
                          final totalCustomers =
                              usersSnap.data?.docs.length ?? 0;

                          return GridView.count(
                            crossAxisCount: 2,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.4,
                            children: [
                              _StatCard(
                                label: 'Active Drivers',
                                value: '$activeDriversCount',
                                icon: Icons.directions_car,
                                color: const Color(0xFF2563EB),
                              ),
                              _StatCard(
                                label: 'Total Customers',
                                value: '$totalCustomers',
                                icon: Icons.people,
                                color: const Color(0xFF8B5CF6),
                              ),
                              _StatCard(
                                label: 'Online Now',
                                value: '$onlineDrivers',
                                icon: Icons.circle,
                                color: const Color(0xFF22C55E),
                              ),
                              _StatCard(
                                label: 'Pending Verify',
                                value: '$pendingVerification',
                                icon: Icons.pending_actions,
                                color: const Color(0xFFF59E0B),
                              ),
                              _StatCard(
                                label: 'Total Trips',
                                value: '$finalTotalTrips',
                                icon: Icons.route,
                                color: const Color(0xFF4F46E5),
                              ),
                              _StatCard(
                                label: 'Total Revenue',
                                value:
                                    'RM${finalTotalRevenue.toStringAsFixed(0)}',
                                icon: Icons.attach_money,
                                color: const Color(0xFF0EA5E9),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  );
                },
              ),

              const SizedBox(height: 24),

              const Text(
                'Recent Trips',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),

              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('driver_trip_history')
                    .orderBy('completedAt', descending: true)
                    .limit(5)
                    .snapshots(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return _emptyCard('No trips recorded yet.');
                  }
                  return Column(
                    children: docs.map((doc) {
                      final d = doc.data() as Map<String, dynamic>;
                      final fare = (d['fare'] as num?)?.toDouble() ?? 0.0;
                      final status = d['status'] ?? 'completed';
                      final from = d['pickupAddress'] ?? d['from'] ?? 'Unknown';
                      final to =
                          d['destinationAddress'] ?? d['to'] ?? 'Unknown';
                      return _RecentTripCard(
                        from: from,
                        to: to,
                        fare: fare,
                        status: status,
                      );
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 24),

              const Text(
                'Driver Status',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 12),

              StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('drivers')
                    .limit(10)
                    .snapshots(),
                builder: (context, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  final docs = snap.data?.docs ?? [];
                  if (docs.isEmpty) {
                    return _emptyCard('No drivers registered yet.');
                  }
                  return Column(
                    children: docs.map((doc) {
                      final d = doc.data() as Map<String, dynamic>;
                      return _DriverStatusTile(
                        name: d['name'] ?? 'Unknown',
                        vehicle: d['vehicle'] ?? '-',
                        isOnline: d['isOnline'] == true,
                        rating: (d['rating'] as num?)?.toDouble() ?? 0.0,
                        isSuspended:
                            d['isSuspended'] == true, // Correct standard logic
                      );
                    }).toList(),
                  );
                },
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyCard(String msg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(msg, style: const TextStyle(color: Colors.black54)),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                label,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecentTripCard extends StatelessWidget {
  final String from;
  final String to;
  final double fare;
  final String status;

  const _RecentTripCard({
    required this.from,
    required this.to,
    required this.fare,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.route, color: Color(0xFF2563EB), size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  from,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '→ $to',
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'RM${fare.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF22C55E),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: status == 'completed'
                      ? const Color(0xFF22C55E).withOpacity(0.1)
                      : Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 11,
                    color: status == 'completed'
                        ? const Color(0xFF22C55E)
                        : Colors.orange,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DriverStatusTile extends StatelessWidget {
  final String name;
  final String vehicle;
  final bool isOnline;
  final double rating;
  final bool isSuspended;

  const _DriverStatusTile({
    required this.name,
    required this.vehicle,
    required this.isOnline,
    required this.rating,
    required this.isSuspended,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: isSuspended
            ? Border.all(color: Colors.red.withOpacity(0.3))
            : null,
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: isSuspended
                ? Colors.red.withOpacity(0.1)
                : const Color(0xFF2563EB).withOpacity(0.1),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : '?',
              style: TextStyle(
                color: isSuspended ? Colors.red : const Color(0xFF2563EB),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        style: const TextStyle(fontWeight: FontWeight.w600),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: isSuspended
                            ? Colors.red.withOpacity(0.1)
                            : const Color(0xFF22C55E).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        isSuspended ? 'Suspended' : 'Active',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: isSuspended
                              ? Colors.red
                              : const Color(0xFF22C55E),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  vehicle,
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
          Row(
            children: [
              const Icon(Icons.star, color: Colors.amber, size: 14),
              const SizedBox(width: 2),
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isOnline && !isSuspended
                      ? const Color(0xFF22C55E)
                      : Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                isOnline && !isSuspended ? 'Online' : 'Offline',
                style: TextStyle(
                  fontSize: 12,
                  color: isOnline && !isSuspended
                      ? const Color(0xFF22C55E)
                      : Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
