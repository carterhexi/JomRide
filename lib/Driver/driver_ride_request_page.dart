// 升级版 DriverRideRequestPage

import 'package:flutter/material.dart';
import 'driver_active_trip_service.dart';
import 'driver_firestore_service.dart';
import 'driver_service.dart';
import 'driver_trip_page.dart';

class DriverRideRequestPage extends StatelessWidget {
  final Map<String, dynamic> request;

  const DriverRideRequestPage({
    super.key,
    required this.request,
  });

  static const primary = Color(0xFF2563EB);
  static const secondary = Color(0xFF4F46E5);
  static const dark = Color(0xFF334155);
  static const bg = Color(0xFFF5F7FB);

  @override
  Widget build(BuildContext context) {
    final double fare = (request['fare'] as num?)?.toDouble() ?? 0.0;
    final String? docId = request['docId'] as String?;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildPassengerCard(),
                    const SizedBox(height: 16),
                    _buildTripInfo(),
                    const SizedBox(height: 16),
                    _buildFareCard(fare),
                    const SizedBox(height: 28),
                    _buildActions(context, docId),
                  ],
                ),
              ),
            ),
          ],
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
            "Ride Request",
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

  /// 🔹 Passenger Card
  Widget _buildPassengerCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [primary, secondary],
              ),
            ),
            padding: const EdgeInsets.all(2),
            child: const CircleAvatar(
              radius: 26,
              backgroundColor: Colors.white,
              child: Icon(Icons.person, color: primary),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request['customerName'] ?? '-',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: dark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Passenger',
                  style: TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Trip Info
  Widget _buildTripInfo() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _info('Pickup', request['pickup'] ?? '-'),
          const SizedBox(height: 10),
          _info('Drop-off', request['dropoff'] ?? '-'),
          const SizedBox(height: 10),
          _info('Duration', request['duration'] ?? '-'),
        ],
      ),
    );
  }

  Widget _info(String title, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 13, color: Colors.black54)),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: dark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFareCard(double fare) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [primary, secondary],
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          const Text(
            'Estimated Fare',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 6),
          Text(
            DriverService.formatCurrency(fare),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  /// 🔹 Actions
  Widget _buildActions(BuildContext context, String? docId) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              side: const BorderSide(color: Color(0xFFCBD5F5)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Reject',
              style: TextStyle(color: dark),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              backgroundColor: primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: () async {
              await DriverActiveTripService.createActiveTrip(request);

              // if (docId != null && docId.isNotEmpty) {
              //   await DriverFirestoreService.deletePendingRequest(docId);
              // }

              if (context.mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DriverTripPage(),
                  ),
                );
              }
            },
            child: const Text(
              'Accept',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}