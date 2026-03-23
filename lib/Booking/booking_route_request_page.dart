import 'package:flutter/material.dart';
import '../services/location_geocoding_service.dart';
import '../services/route_summary_service.dart';

class BookingRouteRequestPage extends StatefulWidget {
  const BookingRouteRequestPage({super.key});

  @override
  State<BookingRouteRequestPage> createState() =>
      _BookingRouteRequestPageState();
}

class _BookingRouteRequestPageState extends State<BookingRouteRequestPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _customerNameController =
      TextEditingController(text: 'Jason');
  final TextEditingController _phoneController =
      TextEditingController(text: '+60111111111');
  final TextEditingController _pickupController =
      TextEditingController(text: 'Cheras, Kuala Lumpur');
  final TextEditingController _dropoffController =
      TextEditingController(text: 'Mid Valley Megamall, Kuala Lumpur');

  bool _isLoading = false;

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
          'customerName': _customerNameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'pickup': pickup,
          'dropoff': dropoff,
          'pickupLat': pickupCoords['lat'],
          'pickupLng': pickupCoords['lng'],
          'dropoffLat': dropoffCoords['lat'],
          'dropoffLng': dropoffCoords['lng'],
          'fare': route['fare'],
          'duration': route['durationText'],
          'distanceMeters': route['distanceMeters'],
          'status': 'pending',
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

  Widget _buildResultCard() {
    if (_result == null) return const SizedBox.shrink();

    final distanceKm =
        ((_result!['distanceMeters'] as double?) ?? 0.0) / 1000.0;

    return Card(
      margin: const EdgeInsets.only(top: 20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: SelectableText(
          '''
Driver Request Payload

customerName: ${_result!['customerName']}
phone: ${_result!['phone']}
pickup: ${_result!['pickup']}
dropoff: ${_result!['dropoff']}

pickupLat: ${_result!['pickupLat']}
pickupLng: ${_result!['pickupLng']}
dropoffLat: ${_result!['dropoffLat']}
dropoffLng: ${_result!['dropoffLng']}

distance: ${distanceKm.toStringAsFixed(2)} km
duration: ${_result!['duration']}
fare: RM ${_result!['fare']}
status: ${_result!['status']}
createdAt: Timestamp
''',
          style: const TextStyle(fontSize: 15, height: 1.6),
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
            const Text('Booking Preview',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Text('Customer: ${_result!['customerName']}'),
            Text('Phone: ${_result!['phone']}'),
            Text('Pickup: ${_result!['pickup']}'),
            Text('Dropoff: ${_result!['dropoff']}'),
            Text('Distance: ${distanceKm.toStringAsFixed(2)} km'),
            Text('Duration: ${_result!['duration']}'),
            Text('Estimated Fare: RM ${fare.toStringAsFixed(2)}'),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
                  onPressed: _isLoading ? null : _calculateRoute,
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
              _buildResultCard(),
            ],
          ),
        ),
      ),
    );
  }
}