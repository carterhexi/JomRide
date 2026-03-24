import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'driver_history_firestore_service.dart';
import 'driver_service.dart';

class DriverHistoryPage extends StatefulWidget {
  const DriverHistoryPage({super.key});

  @override
  State<DriverHistoryPage> createState() => _DriverHistoryPageState();
}

class _DriverHistoryPageState extends State<DriverHistoryPage> {
  String selectedFilter = 'All';

  static const primary = Color(0xFF2563EB);
  static const secondary = Color(0xFF4F46E5);
  static const dark = Color(0xFF334155);
  static const success = Color(0xFF22C55E);
  static const danger = Colors.red;
  static const bg = Color(0xFFF5F7FB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              const Text(
                'Trip History',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
              const SizedBox(height: 16),
              _buildFilterRow(),
              const SizedBox(height: 20),
              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: DriverHistoryFirestoreService.historyStream(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'History error: ${snapshot.error}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    );
                  }

                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(color: primary),
                      ),
                    );
                  }

                  final docs = snapshot.data?.docs ?? [];

                  final allHistory = docs.map((doc) {
                    return {
                      ...doc.data(),
                      'docId': doc.id,
                    };
                  }).toList();

                  final filteredList = allHistory.where((item) {
                    if (selectedFilter == 'All') return true;
                    return (item['status'] ?? '').toString().toLowerCase() ==
                        selectedFilter.toLowerCase();
                  }).toList();

                  filteredList.sort((a, b) {
                    final da = _extractDate(a) ?? DateTime(1970);
                    final db = _extractDate(b) ?? DateTime(1970);
                    return db.compareTo(da);
                  });

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _buildGroupedHistory(filteredList),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
        Expanded(
          child: Image.asset(
            'assets/images/JomRideLogo.png',
            height: 28,
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }

  Widget _buildFilterRow() {
    final filters = ['All', 'Completed', 'Cancelled'];

    return Row(
      children: filters.map((filter) {
        final isSelected = selectedFilter == filter;

        return Expanded(
          child: GestureDetector(
            onTap: () {
              setState(() {
                selectedFilter = filter;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              height: 44,
              decoration: BoxDecoration(
                color: isSelected ? primary : Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  filter,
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

  DateTime? _extractDate(Map<String, dynamic> item) {
    final dynamic rawDate = item['date'];
    final dynamic rawCreatedAt = item['createdAt'];
    final dynamic rawBookingTime = item['bookingTime'];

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

  List<Widget> _buildGroupedHistory(List<Map<String, dynamic>> list) {
    final Map<String, List<Map<String, dynamic>>> grouped = {};
    final List<String> orderedKeys = [];

    for (final item in list) {
      final dt = _extractDate(item);
      final String dateKey = dt == null
          ? 'Unknown'
          : '${dt.day}/${dt.month}/${dt.year}';

      if (!grouped.containsKey(dateKey)) {
        grouped[dateKey] = [];
        orderedKeys.add(dateKey);
      }

      grouped[dateKey]!.add(item);
    }

    final widgets = <Widget>[];

    for (final date in orderedKeys) {
      final items = grouped[date] ?? [];

      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            date,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
        ),
      );

      for (final item in items) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildCard(item),
          ),
        );
      }
    }

    if (widgets.isEmpty) {
      widgets.add(_buildEmpty());
    }

    return widgets;
  }

  Widget _buildCard(Map<String, dynamic> item) {
    final status = (item['status'] ?? '').toString().toLowerCase();
    final isCompleted = status == 'completed';
    final fare = (item['fare'] as num?)?.toDouble() ?? 0.0;
    final time = _formatDetailDate(item);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [primary, secondary],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.person, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  (item['customerName'] ?? item['name'] ?? '-').toString(),
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item['pickup'] ?? '-'} → ${item['dropoff'] ?? '-'}',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 6),
                Text(
                  time,
                  style: const TextStyle(fontSize: 12, color: Colors.black45),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                DriverService.formatCurrency(fare),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: secondary,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? success.withOpacity(0.15)
                      : danger.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  isCompleted ? 'Completed' : 'Cancelled',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isCompleted ? success : danger,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        children: [
          Icon(Icons.inbox_outlined, size: 40, color: Color(0xFF94A3B8)),
          SizedBox(height: 10),
          Text(
            'No trip history',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),
        ],
      ),
    );
  }

  String _formatDetailDate(Map<String, dynamic> item) {
    final dt = _extractDate(item);
    if (dt == null) return 'Unknown time';
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}