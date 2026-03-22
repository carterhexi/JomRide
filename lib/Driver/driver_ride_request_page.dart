import 'package:flutter/material.dart';
import 'driver_active_trip_service.dart';
import 'driver_firestore_service.dart';
import 'driver_history_firestore_service.dart';
import 'driver_service.dart';
import 'driver_trip_page.dart';

class DriverRideRequestPage extends StatelessWidget {
  final Map<String, dynamic> request;

  const DriverRideRequestPage({
    super.key,
    required this.request,
  });

  @override
  Widget build(BuildContext context) {
    final fare = (request['fare'] as num).toDouble();
    final String? docId = request['docId'];

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Incoming Request',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildInfoRow('Customer Name', request['customerName']),
                    const SizedBox(height: 12),
                    _buildInfoRow('Pickup Point', request['pickup']),
                    const SizedBox(height: 12),
                    _buildInfoRow('Drop-off Point', request['dropoff']),
                    const SizedBox(height: 12),
                    _buildInfoRow('Estimated Duration', request['duration']),
                    const SizedBox(height: 12),
                    _buildInfoRow(
                      'Fare',
                      DriverService.formatCurrency(fare),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () async {
                              await DriverActiveTripService.createActiveTrip(
                                request,
                              );

                              if (docId != null) {
                                await DriverFirestoreService.deletePendingRequest(
                                  docId,
                                );
                              }

                              if (context.mounted) {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const DriverTripPage(),
                                  ),
                                );
                              }
                            },
                            child: const Text('Accept'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () async {
                              await DriverHistoryFirestoreService.addHistory(
                                data: request,
                                status: 'cancelled',
                              );

                              if (docId != null) {
                                await DriverFirestoreService.deletePendingRequest(
                                  docId,
                                );
                              }

                              if (context.mounted) {
                                Navigator.pop(context);
                              }
                            },
                            child: const Text('Reject'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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
        const Expanded(
          child: Text(
            'JomRide',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ),
        const CircleAvatar(child: Icon(Icons.person)),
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
          Text(title, style: const TextStyle(fontSize: 13)),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}