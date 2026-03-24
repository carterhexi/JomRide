import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../services/location_geocoding_service.dart';
import '../services/route_summary_service.dart';
import 'customer_info_provider.dart';

class BookingRouteRequestPage extends StatefulWidget {
  const BookingRouteRequestPage({super.key});

  @override
  State<BookingRouteRequestPage> createState() =>
      _BookingRouteRequestPageState();
}

class _BookingRouteRequestPageState extends State<BookingRouteRequestPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _customerNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _pickupController = TextEditingController();
  final TextEditingController _dropoffController = TextEditingController();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isLoading = false;
  bool _isSubmitting = false;

  Map<String, dynamic>? _result;

  @override
  void dispose() {
    _customerNameController.dispose();
    _phoneController.dispose();
    _pickupController.dispose();
    _dropoffController.dispose();
    super.dispose();
  }

  String? _requiredValidator(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'This field is required';
    }
    return null;
  }

  String _fallbackCustomerId() {
    return 'guest_${DateTime.now().millisecondsSinceEpoch}';
  }

  String get _currentCustomerId => _auth.currentUser?.uid ?? _fallbackCustomerId();

  Future<void> _calculateRoute() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _result = null;
    });

    try {
      final pickup = _pickupController.text.trim();
      final dropoff = _dropoffController.text.trim();

      final pickupCoords =
          await LocationGeocodingService.addressToLatLng(pickup);
      final dropoffCoords =
          await LocationGeocodingService.addressToLatLng(dropoff);

      final route = await RouteSummaryService.computeRoute(
        originLat: pickupCoords['lat']!,
        originLng: pickupCoords['lng']!,
        destinationLat: dropoffCoords['lat']!,
        destinationLng: dropoffCoords['lng']!,
      );

      setState(() {
        _result = {
          'name': _customerNameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'pickup': pickup,
          'dropoff': dropoff,
          'bookingTime': DateTime.now(),
          'pickupLat': pickupCoords['lat'],
          'pickupLng': pickupCoords['lng'],
          'dropoffLat': dropoffCoords['lat'],
          'dropoffLng': dropoffCoords['lng'],
          'fare': (route['fare'] as num?)?.toDouble() ?? 0.0,
          'duration': route['durationText'] ?? '',
          'distanceMeters':
              (route['distanceMeters'] as num?)?.toDouble() ?? 0.0,
          'status': 'pending',
          'driverId': null,
          'isCancelled': false,
          'rating': 0,
        };
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Calculation failed: $e')),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _submitRideRequest() async {
    if (_result == null) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final docRef = _firestore.collection('driver_pending_requests').doc();

      final customerInfo = CustomerInfoProvider.fromValues(
        customerId: _currentCustomerId,
        name: (_result!['name'] as String?) ?? '',
        phone: (_result!['phone'] as String?) ?? '',
        pickup: (_result!['pickup'] as String?) ?? '',
        dropoff: (_result!['dropoff'] as String?) ?? '',
        bookingTime: (_result!['bookingTime'] as DateTime?) ?? DateTime.now(),
        isCancelled: false,
        rating: 0,
        bookingTimeIso: true,
      );

      final payload = {
        ...customerInfo,
        'requestId': docRef.id,
        'customerName': customerInfo['name'] ?? '',
        'pickupLat': (_result!['pickupLat'] as num?)?.toDouble(),
        'pickupLng': (_result!['pickupLng'] as num?)?.toDouble(),
        'dropoffLat': (_result!['dropoffLat'] as num?)?.toDouble(),
        'dropoffLng': (_result!['dropoffLng'] as num?)?.toDouble(),
        'fare': (_result!['fare'] as num?)?.toDouble() ?? 0.0,
        'duration': _result!['duration'] ?? '',
        'distanceMeters':
            (_result!['distanceMeters'] as num?)?.toDouble() ?? 0.0,
        'status': 'pending',
        'driverId': null,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      await docRef.set(payload);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ride request created successfully')),
      );

      setState(() {
        _result = null;
      });

      _customerNameController.clear();
      _phoneController.clear();
      _pickupController.clear();
      _dropoffController.clear();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to create ride request: $e')),
      );
    } finally {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  Future<void> _cancelRequest(String docId) async {
    try {
      await _firestore.collection('driver_pending_requests').doc(docId).set({
        'status': 'cancelled',
        'isCancelled': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order cancelled')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to cancel order: $e')),
      );
    }
  }

  Future<void> _submitRating({
    required String requestId,
    required String driverId,
    required int rating,
  }) async {
    try {
      final requestRef = _firestore.collection('driver_pending_requests').doc(requestId);

      await requestRef.set({
        'rating': rating,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final historySnapshot = await _firestore
          .collection('driver_trip_history')
          .where('requestId', isEqualTo: requestId)
          .limit(1)
          .get();

      if (historySnapshot.docs.isNotEmpty) {
        await historySnapshot.docs.first.reference.set({
          'rating': rating,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      final ratedHistory = await _firestore
          .collection('driver_trip_history')
          .where('driverId', isEqualTo: driverId)
          .where('status', isEqualTo: 'completed')
          .get();

      double total = 0;
      int count = 0;

      for (final doc in ratedHistory.docs) {
        final data = doc.data();
        final value = (data['rating'] as num?)?.toDouble() ?? 0.0;
        if (value > 0) {
          total += value;
          count++;
        }
      }

      final average = count > 0 ? total / count : 0.0;

      await _firestore.collection('drivers').doc(driverId).set({
        'rating': average,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Rating submitted')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit rating: $e')),
      );
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _buildPreviewSection() {
    if (_result == null) return const SizedBox.shrink();

    final fare = (_result!['fare'] as num?)?.toDouble() ?? 0.0;
    final distanceKm =
        ((_result!['distanceMeters'] as double?) ?? 0.0) / 1000.0;

    return Card(
      margin: const EdgeInsets.only(top: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Booking Preview',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Customer: ${_result!['name']}'),
            Text('Phone: ${_result!['phone']}'),
            Text('Pickup: ${_result!['pickup']}'),
            Text('Dropoff: ${_result!['dropoff']}'),
            Text('Distance: ${distanceKm.toStringAsFixed(2)} km'),
            Text('Duration: ${_result!['duration']}'),
            Text('Estimated Fare: RM ${fare.toStringAsFixed(2)}'),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitRideRequest,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Confirm Booking'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMyLatestOrderSection() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _firestore
          .collection('driver_pending_requests')
          .where('customerId', isEqualTo: uid)
          .orderBy('createdAt', descending: true)
          .limit(1)
          .snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) return const SizedBox.shrink();

        final doc = docs.first;
        final data = doc.data();

        final status = (data['status'] ?? '').toString().toLowerCase();
        final driverId = (data['driverId'] ?? '').toString();
        final rating = (data['rating'] as num?)?.toInt() ?? 0;

        final canCancel = status == 'pending' || status == 'accepted';
        final canRate = status == 'completed' && driverId.isNotEmpty && rating == 0;

        return Card(
          margin: const EdgeInsets.only(top: 20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'My Latest Order',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text('Customer: ${(data['customerName'] ?? data['name'] ?? '-').toString()}'),
                Text('Pickup: ${(data['pickup'] ?? '-').toString()}'),
                Text('Dropoff: ${(data['dropoff'] ?? '-').toString()}'),
                Text('Status: ${status.isEmpty ? '-' : status}'),
                Text('Fare: RM ${((data['fare'] as num?)?.toDouble() ?? 0.0).toStringAsFixed(2)}'),
                const SizedBox(height: 16),
                if (canCancel)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _cancelRequest(doc.id),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text(
                        'Cancel Order',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                if (canRate) ...[
                  const Text(
                    'Rate Driver',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: List.generate(5, (index) {
                      final value = index + 1;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: OutlinedButton(
                            onPressed: () => _submitRating(
                              requestId: doc.id,
                              driverId: driverId,
                              rating: value,
                            ),
                            child: Text('$value ★'),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
                if (!canCancel && !canRate && rating > 0)
                  Text('Your rating: $rating ★'),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isBusy = _isLoading || _isSubmitting;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Route Calculator'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildTextField(
                label: 'Customer Name',
                controller: _customerNameController,
                validator: _requiredValidator,
              ),
              _buildTextField(
                label: 'Phone',
                controller: _phoneController,
                validator: _requiredValidator,
                keyboardType: TextInputType.phone,
              ),
              _buildTextField(
                label: 'Pickup',
                controller: _pickupController,
                validator: _requiredValidator,
              ),
              _buildTextField(
                label: 'Dropoff',
                controller: _dropoffController,
                validator: _requiredValidator,
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: isBusy ? null : _calculateRoute,
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Convert Address + Calculate Fare/Duration'),
                ),
              ),
              _buildPreviewSection(),
              _buildMyLatestOrderSection(),
            ],
          ),
        ),
      ),
    );
  }
}