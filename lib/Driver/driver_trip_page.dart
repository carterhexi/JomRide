import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'driver_active_trip_service.dart';
import 'driver_header.dart';
import 'driver_history_firestore_service.dart';
import 'driver_history_page.dart';
import 'driver_service.dart';
import 'driver_sos_page.dart';
import 'driver_support_chat_page.dart';
import 'driver_trip_actions_section.dart';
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

            final pickupLat = (trip['pickupLat'] as num?)?.toDouble();
            final pickupLng = (trip['pickupLng'] as num?)?.toDouble();
            final dropoffLat = (trip['dropoffLat'] as num?)?.toDouble();
            final dropoffLng = (trip['dropoffLng'] as num?)?.toDouble();

            final hasValidMapData = pickupLat != null &&
                pickupLng != null &&
                dropoffLat != null &&
                dropoffLng != null;

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const DriverHeader(
                    title: 'JomRide',
                    showBackButton: true,
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          DriverTripRouteSection(
                            pickup: (trip['pickup'] as String?) ?? '-',
                            dropoff: (trip['dropoff'] as String?) ?? '-',
                            fare: DriverService.formatCurrency(fare),
                          ),
                          const SizedBox(height: 16),
                          if (hasValidMapData)
                            DriverTripMapSection(
                              pickupLatLng: LatLng(pickupLat, pickupLng),
                              dropoffLatLng: LatLng(dropoffLat, dropoffLng),
                            )
                          else
                            Container(
                              width: double.infinity,
                              height: 220,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade300,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Center(
                                child: Text(
                                  'Map data unavailable',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),
                          DriverTripCustomerSection(
                            name: (trip['customerName'] as String?) ?? '-',
                            phone: (trip['phone'] as String?) ?? '-',
                          ),
                          const SizedBox(height: 16),
                          DriverTripActionsSection(
                            onCustomerSupport: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      const DriverSupportChatPage(),
                                ),
                              );
                            },
                            onSos: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const DriverSosPage(),
                                ),
                              );
                            },
                            onCompleteTrip: () async {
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
                                await DriverActiveTripService.deleteActiveTrip(
                                  docId,
                                );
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
}