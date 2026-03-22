import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'driver_active_trip_service.dart';
import 'driver_history_firestore_service.dart';
import 'driver_history_page.dart';
import 'driver_service.dart';

class DriverTripPage extends StatelessWidget {
  const DriverTripPage({super.key});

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
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: DriverActiveTripService.activeTripStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  'Failed to load active trip',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            }

            final docs = snapshot.data?.docs ?? [];

            if (docs.isEmpty) {
              return Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('No Active Trip - Go Back'),
                ),
              );
            }

            final trip = {
              ...docs.first.data(),
              'docId': docs.first.id,
            };

            final fare = (trip['fare'] as num?)?.toDouble() ?? 0.0;

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 20),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildRouteCard(
                            trip['pickup'] ?? '',
                            trip['dropoff'] ?? '',
                            DriverService.formatCurrency(fare),
                          ),
                          const SizedBox(height: 16),
                          _buildMapPlaceholder(),
                          const SizedBox(height: 16),
                          _buildCustomerCard(
                            trip['customerName'] ?? '',
                            trip['phone'] ?? '',
                          ),
                          const SizedBox(height: 16),
                          _buildActionButtons(
                            context: context,
                            trip: trip,
                            uid: uid,
                          ),
                        ],
                      ),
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

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new),
        ),
        const Expanded(
          child: Text(
            'JomRide',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const CircleAvatar(
          radius: 22,
          child: Icon(Icons.person),
        ),
      ],
    );
  }

  Widget _buildRouteCard(String pickup, String dropoff, String fare) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
          const Text(
            'Current Trip',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow('Pickup Point', pickup),
          const SizedBox(height: 12),
          _buildInfoRow('Drop-off Point', dropoff),
          const SizedBox(height: 12),
          _buildInfoRow('Fare', fare),
        ],
      ),
    );
  }

  Widget _buildMapPlaceholder() {
    return Container(
      width: double.infinity,
      height: 220,
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.map, size: 48),
            SizedBox(height: 8),
            Text(
              'Map Placeholder',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerCard(String name, String phone) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
        children: [
          const CircleAvatar(
            radius: 26,
            child: Icon(Icons.person),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  phone,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons({
    required BuildContext context,
    required Map<String, dynamic> trip,
    required String uid,
  }) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Customer service contacted'),
                    ),
                  );
                },
                child: const Text('Customer Service'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Emergency support activated'),
                    ),
                  );
                },
                child: const Text('SOS'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(54),
            ),
            onPressed: () async {
              await DriverHistoryFirestoreService.addHistory(
                data: trip,
                status: 'completed',
              );

              await DriverService.incrementDriverStats(
                uid: uid,
                fare: (trip['fare'] as num?)?.toDouble() ?? 0.0,
              );

              final docId = trip['docId'];
              if (docId != null) {
                await DriverActiveTripService.deleteActiveTrip(docId);
              }

              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DriverHistoryPage(),
                  ),
                );
              }
            },
            child: const Text('Complete Trip'),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7F7),
        borderRadius: BorderRadius.circular(14),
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
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}