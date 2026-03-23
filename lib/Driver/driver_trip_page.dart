import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'driver_active_trip_service.dart';
import 'driver_history_firestore_service.dart';
import 'driver_history_page.dart';
import 'driver_service.dart';
import 'driver_sos_page.dart';
import 'driver_support_chat_page.dart';
import 'driver_trip_customer_section.dart';
import 'driver_trip_map_section.dart';
import 'driver_trip_route_section.dart';

class DriverTripPage extends StatelessWidget {
  const DriverTripPage({super.key});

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
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: DriverActiveTripService.activeTripStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            final docs = snapshot.data?.docs ?? [];

            if (docs.isEmpty) {
              return Center(
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('No Active Trip'),
                ),
              );
            }

            final trip = {
              ...docs.first.data(),
              'docId': docs.first.id,
            };

            final fare = (trip['fare'] as num?)?.toDouble() ?? 0.0;

            final pickupLat = (trip['pickupLat'] as num?)?.toDouble();
            final pickupLng = (trip['pickupLng'] as num?)?.toDouble();
            final dropoffLat = (trip['dropoffLat'] as num?)?.toDouble();
            final dropoffLng = (trip['dropoffLng'] as num?)?.toDouble();

            final hasMap = pickupLat != null &&
                pickupLng != null &&
                dropoffLat != null &&
                dropoffLng != null;

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/images/JomRideLogo.png',
                        height: 32,
                      ),
                    ],
                  ),
                ),
                if (hasMap)
                  DriverTripMapSection(
                    pickupLatLng: LatLng(pickupLat, pickupLng),
                    dropoffLatLng: LatLng(dropoffLat, dropoffLng),
                  )
                else
                  Container(
                    height: 220,
                    width: double.infinity,
                    color: Colors.grey.shade300,
                    child: const Center(child: Text('Map unavailable')),
                  ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        DriverTripRouteSection(
                          pickup: (trip['pickup'] as String?) ?? '-',
                          dropoff: (trip['dropoff'] as String?) ?? '-',
                          fare: DriverService.formatCurrency(fare),
                        ),
                        const SizedBox(height: 16),
                        DriverTripCustomerSection(
                          name: (trip['customerName'] as String?) ?? '-',
                          phone: (trip['phone'] as String?) ?? '-',
                        ),
                        const SizedBox(height: 20),
                        _buildActions(context, trip, uid),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildActions(
    BuildContext context,
    Map<String, dynamic> trip,
    String uid,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DriverSupportChatPage(),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.support_agent,
                  color: Color(0xFF334155),
                ),
                label: const Text(
                  'Support',
                  style: TextStyle(
                    color: Color(0xFF334155),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DriverSosPage(),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.warning,
                  color: Colors.white,
                ),
                label: const Text(
                  'SOS',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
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

              final String? docId = trip['docId'] as String?;
              if (docId != null && docId.isNotEmpty) {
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
            child: const Text(
              'Complete Trip',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}