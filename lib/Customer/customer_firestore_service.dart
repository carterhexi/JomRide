import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mae_assignment/Booking/customer_info_provider.dart';

class CustomerFirestoreService {
  static final _db = FirebaseFirestore.instance;

  /// Create / save a completed ride (customer side)
  static Future<void> createRide(Map<String, dynamic> bookingData) async {
    // Normalize data using your existing provider
    final payload =
        CustomerInfoProvider.buildCustomerInfo(bookingData);

    // This line CREATES the collection automatically if it doesn't exist
    await _db.collection('rides').add({
      ...payload,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}