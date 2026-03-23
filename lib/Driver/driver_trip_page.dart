import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'driver_active_trip_service.dart';
import 'driver_history_firestore_service.dart';
import 'driver_history_page.dart';
import 'driver_service.dart';
import 'driver_trip_customer_section.dart';
import 'driver_trip_map_section.dart';
import 'driver_trip_route_section.dart';
import 'driver_sos_page.dart';
import 'driver_support_chat_page.dart';

class DriverTripPage extends StatelessWidget {
  const DriverTripPage({super.key});

  static const primary = Color(0xFF2563EB);
  static const secondary = Color(0xFF4F46E5);
  static const dark = Color(0xFF334155);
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
          stream: DriverActiveTripService.activeTripStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: primary),
              );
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
                _buildHeader(),

                /// 🗺 MAP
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

                /// 📦 CONTENT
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

                        const SizedBox(height: 24),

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

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Image.asset(
              'assets/images/JomRideLogo.png',
              height: 28,
            ),
          ),
          const Spacer(),
          const Text(
            'Active Trip',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: dark,
            ),
          ),
          const Spacer(),
        ],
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
                icon: const Icon(Icons.support_agent, color: dark),
                label: const Text(
                  'Support',
                  style: TextStyle(
                    color: dark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DriverSosPage(),
                    ),
                  );
                },
                icon: const Icon(Icons.warning, color: Colors.white),
                label: const Text(
                  'SOS',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),

        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: primary,
              minimumSize: const Size.fromHeight(56),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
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