import 'package:flutter/material.dart';
import 'driver_active_trip_service.dart';
import 'driver_firestore_service.dart';
import 'driver_trip_page.dart';

class DriverRideRequestPage extends StatefulWidget {
  final Map<String, dynamic> request;

  const DriverRideRequestPage({
    super.key,
    required this.request,
  });

  @override
  State<DriverRideRequestPage> createState() => _DriverRideRequestPageState();
}

class _DriverRideRequestPageState extends State<DriverRideRequestPage> {
  static const primary = Color(0xFF2563EB);
  static const secondary = Color(0xFF4F46E5);
  static const dark = Color(0xFF334155);
  static const bg = Color(0xFFF5F7FB);

  bool _isAccepting = false;

  Map<String, dynamic> get request => widget.request;

  Future<void> _acceptRequest() async {
    if (_isAccepting) return;

    final String? docId = request['docId'] as String?;
    final String? driverId = DriverActiveTripService.currentDriverId;

    if (docId == null || docId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid ride request')),
      );
      return;
    }

    if (driverId == null || driverId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No logged-in driver found')),
      );
      return;
    }

    setState(() => _isAccepting = true);

    try {
      final acceptedRequest = await DriverFirestoreService.acceptPendingRequest(
        docId: docId,
        driverId: driverId,
      );

      await DriverActiveTripService.createActiveTrip(acceptedRequest);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const DriverTripPage(),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
        ),
      );

      Navigator.pop(context);
    } finally {
      if (mounted) {
        setState(() => _isAccepting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final double fare = (request['fare'] as num?)?.toDouble() ?? 0.0;
    final bool isBusy = _isAccepting;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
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
                        _buildActions(context, isBusy),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (isBusy)
              Container(
                color: Colors.black26,
                child: const Center(
                  child: CircularProgressIndicator(color: primary),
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
                  (request['customerName'] ??
                          request['name'] ??
                          '-')
                      .toString(),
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

  Widget _buildTripInfo() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          _info('Pickup', (request['pickup'] ?? '-').toString()),
          const SizedBox(height: 10),
          _info('Drop-off', (request['dropoff'] ?? '-').toString()),
          const SizedBox(height: 10),
          _info('Duration', (request['duration'] ?? '-').toString()),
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
            fare == fare.roundToDouble()
                ? 'RM ${fare.toStringAsFixed(0)}'
                : 'RM ${fare.toStringAsFixed(2)}',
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

  Widget _buildActions(BuildContext context, bool isBusy) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: isBusy ? null : () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
              side: const BorderSide(color: Color(0xFFCBD5F5)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            child: const Text(
              'Back',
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
            onPressed: isBusy ? null : _acceptRequest,
            child: isBusy
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  )
                : const Text(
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