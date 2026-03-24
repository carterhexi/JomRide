import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'admin_main_page.dart';

class AdminReportsPage extends StatefulWidget {
  const AdminReportsPage({super.key});

  @override
  State<AdminReportsPage> createState() => _AdminReportsPageState();
}

class _AdminReportsPageState extends State<AdminReportsPage> {
  String _selectedPeriod = 'All Time';
  final List<String> _periods = ['All Time', 'This Week', 'This Month'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AdminAppBar(
        title: 'Reports',
        actions: [
          PopupMenuButton<String>(
            initialValue: _selectedPeriod,
            onSelected: (v) => setState(() => _selectedPeriod = v),
            itemBuilder: (_) => _periods
                .map((p) => PopupMenuItem(value: p, child: Text(p)))
                .toList(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Text(
                    _selectedPeriod,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down, color: Colors.black54),
                ],
              ),
            ),
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('driver_trip_history')
            .snapshots(),
        builder: (context, tripsSnap) {
          return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection('drivers')
                .snapshots(),
            builder: (context, driversSnap) {
              return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: FirebaseFirestore.instance
                    .collection('complaints')
                    .snapshots(),
                builder: (context, complaintsSnap) {
                  final allTrips = tripsSnap.data?.docs ?? [];
                  final allDrivers = driversSnap.data?.docs ?? [];
                  final allComplaints = complaintsSnap.data?.docs ?? [];

                  final trips = _filterByPeriod(allTrips);

                  double totalRevenue = 0;
                  int completedTrips = 0;
                  int cancelledTrips = 0;
                  double totalRating = 0;
                  int ratedCount = 0;
                  final Map<String, _DriverStat> driverStats = {};

                  // استخدمنا منطق لوحة التحكم: جلب الأرقام من ملف السائق لحل مشكلة الرحلات المفقودة
                  if (_selectedPeriod == 'All Time') {
                    for (final driverDoc in allDrivers) {
                      final d = driverDoc.data();
                      final name = d['name'] ?? 'Unknown';

                      final driverTrips =
                          (d['totalTrips'] as num?)?.toInt() ?? 0;
                      final driverRev =
                          (d['totalRevenue'] as num?)?.toDouble() ??
                          (d['revenue'] as num?)?.toDouble() ??
                          (d['earnings'] as num?)?.toDouble() ??
                          (d['totalEarnings'] as num?)?.toDouble() ??
                          0.0;
                      final rating = (d['rating'] as num?)?.toDouble();

                      totalRevenue += driverRev;
                      completedTrips += driverTrips;

                      if (rating != null && rating > 0) {
                        totalRating += rating;
                        ratedCount++;
                      }

                      if (driverTrips > 0 || driverRev > 0) {
                        driverStats[driverDoc.id] = _DriverStat(name: name)
                          ..totalTrips = driverTrips
                          ..totalEarnings = driverRev;
                      }
                    }

                    // حساب الرحلات الملغاة من السجل
                    for (final doc in allTrips) {
                      if (doc.data()['status'] == 'cancelled') cancelledTrips++;
                    }
                  } else {
                    // إذا اختار "This Week" أو "This Month" نقرأ فقط من السجل في تلك الفترة المحددة
                    for (final doc in trips) {
                      final d = doc.data();
                      final fare = (d['fare'] as num?)?.toDouble() ?? 0.0;
                      final status = d['status'] ?? '';
                      final rating = (d['rating'] as num?)?.toDouble();

                      if (status == 'completed') {
                        totalRevenue += fare;
                        completedTrips++;

                        final driverId = d['driverId'] as String? ?? '';
                        final driverName =
                            d['driverName'] as String? ?? 'Unknown';
                        if (driverId.isNotEmpty) {
                          driverStats.putIfAbsent(
                            driverId,
                            () => _DriverStat(name: driverName),
                          );
                          driverStats[driverId]!.totalEarnings += fare;
                          driverStats[driverId]!.totalTrips++;
                        }
                      } else if (status == 'cancelled') {
                        cancelledTrips++;
                      }

                      if (rating != null) {
                        totalRating += rating;
                        ratedCount++;
                      }
                    }
                  }

                  final avgRating = ratedCount > 0
                      ? totalRating / ratedCount
                      : 0.0;

                  // إخفاء السائقين الموقوفين من قائمة المتصلين
                  final onlineDrivers = allDrivers.where((d) {
                    final data = d.data();
                    return data['isOnline'] == true &&
                        data['isSuspended'] != true;
                  }).length;

                  final resolvedComplaints = allComplaints
                      .where((d) => d.data()['status'] == 'resolved')
                      .length;

                  final topDrivers = driverStats.values.toList()
                    ..sort(
                      (a, b) => b.totalEarnings.compareTo(a.totalEarnings),
                    );

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Summary stats
                        _SectionTitle(title: 'Summary — $_selectedPeriod'),
                        const SizedBox(height: 12),
                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 1.35,
                          children: [
                            _ReportCard(
                              label: 'Total Revenue',
                              value: 'RM ${totalRevenue.toStringAsFixed(2)}',
                              icon: Icons.payments_outlined,
                              color: const Color(0xFF22C55E),
                            ),
                            _ReportCard(
                              label: 'Total Trips',
                              value: '$completedTrips',
                              icon: Icons.route_outlined,
                              color: const Color(0xFF2563EB),
                            ),
                            _ReportCard(
                              label: 'Cancelled Trips',
                              value: '$cancelledTrips',
                              icon: Icons.cancel_outlined,
                              color: Colors.red,
                            ),
                            _ReportCard(
                              label: 'Avg Rating',
                              value: ratedCount > 0
                                  ? '⭐ ${avgRating.toStringAsFixed(1)}'
                                  : 'N/A',
                              icon: Icons.star_outline,
                              color: const Color(0xFFF59E0B),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        // Platform health
                        const _SectionTitle(title: 'Platform Health'),
                        const SizedBox(height: 12),
                        _HealthRow(
                          label: 'Drivers Online Now',
                          value: '$onlineDrivers / ${allDrivers.length}',
                          percentage: allDrivers.isEmpty
                              ? 0
                              : (onlineDrivers / allDrivers.length * 100)
                                    .round(),
                          color: const Color(0xFF22C55E),
                        ),
                        const SizedBox(height: 10),
                        _HealthRow(
                          label: 'Completion Rate',
                          value: (completedTrips + cancelledTrips) == 0
                              ? '0%'
                              : '${(completedTrips / (completedTrips + cancelledTrips) * 100).round()}%',
                          percentage: (completedTrips + cancelledTrips) == 0
                              ? 0
                              : (completedTrips /
                                        (completedTrips + cancelledTrips) *
                                        100)
                                    .round(),
                          color: const Color(0xFF2563EB),
                        ),
                        const SizedBox(height: 10),
                        _HealthRow(
                          label: 'Complaints Resolved',
                          value:
                              '$resolvedComplaints / ${allComplaints.length}',
                          percentage: allComplaints.isEmpty
                              ? 100
                              : (resolvedComplaints /
                                        allComplaints.length *
                                        100)
                                    .round(),
                          color: const Color(0xFF4F46E5),
                        ),

                        const SizedBox(height: 24),

                        // Driver Breakdown
                        const _SectionTitle(title: 'Driver Breakdown'),
                        const SizedBox(height: 12),

                        for (final driver in driversSnap.data?.docs ?? [])
                          _DriverReportTile(driver: driver),

                        if ((driversSnap.data?.docs ?? []).isEmpty)
                          _emptyCard('No drivers registered yet.'),

                        const SizedBox(height: 24),

                        // Top earners
                        if (topDrivers.isNotEmpty) ...[
                          const _SectionTitle(title: 'Top Earners'),
                          const SizedBox(height: 12),
                          ...topDrivers
                              .take(5)
                              .map((stat) => _TopEarnerTile(stat: stat)),
                        ],

                        const SizedBox(height: 20),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _filterByPeriod(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    if (_selectedPeriod == 'All Time') return docs;

    final now = DateTime.now();
    final cutoff = _selectedPeriod == 'This Week'
        ? now.subtract(const Duration(days: 7))
        : DateTime(now.year, now.month, 1);

    return docs.where((doc) {
      final ts = doc.data()['completedAt'] as Timestamp?;
      if (ts == null) return false;
      return ts.toDate().isAfter(cutoff);
    }).toList();
  }

  Widget _emptyCard(String msg) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(msg, style: const TextStyle(color: Colors.black54)),
    );
  }
}

class _DriverStat {
  final String name;
  double totalEarnings = 0;
  int totalTrips = 0;
  _DriverStat({required this.name});
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _ReportCard({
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
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 18),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 18,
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

class _HealthRow extends StatelessWidget {
  final String label;
  final String value;
  final int percentage;
  final Color color;

  const _HealthRow({
    required this.label,
    required this.value,
    required this.percentage,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: color.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }
}

class _DriverReportTile extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> driver;

  const _DriverReportTile({required this.driver});

  @override
  Widget build(BuildContext context) {
    final d = driver.data();
    final name = d['name'] ?? 'Unknown';
    final totalTrips = (d['totalTrips'] as num?)?.toInt() ?? 0;
    // دعم مسميات الحقول المختلفة للإيرادات
    final totalEarnings =
        (d['totalEarnings'] as num?)?.toDouble() ??
        (d['totalRevenue'] as num?)?.toDouble() ??
        (d['revenue'] as num?)?.toDouble() ??
        (d['earnings'] as num?)?.toDouble() ??
        0.0;
    final rating = (d['rating'] as num?)?.toDouble() ?? 0.0;
    final isSuspended = d['isSuspended'] == true;
    final isOnline = d['isOnline'] == true && !isSuspended;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        // تم إضافة إطار أحمر لتمييز السائق الموقوف
        border: isSuspended
            ? Border.all(color: Colors.red.withOpacity(0.3))
            : null,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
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
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 6),
                    // شارة السائق (نشط أو موقوف)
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
                          fontSize: 9,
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
                  '$totalTrips trips • RM ${totalEarnings.toStringAsFixed(2)}',
                  style: const TextStyle(color: Colors.black54, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 13),
                  const SizedBox(width: 2),
                  Text(
                    rating.toStringAsFixed(1),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Container(
                margin: const EdgeInsets.only(top: 2),
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: isOnline ? const Color(0xFF22C55E) : Colors.grey,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TopEarnerTile extends StatelessWidget {
  final _DriverStat stat;
  const _TopEarnerTile({required this.stat});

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
              color: const Color(0xFF22C55E).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.emoji_events,
              color: Color(0xFF22C55E),
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              stat.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'RM ${stat.totalEarnings.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF22C55E),
                  fontSize: 13,
                ),
              ),
              Text(
                '${stat.totalTrips} trips',
                style: const TextStyle(color: Colors.black54, fontSize: 11),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
