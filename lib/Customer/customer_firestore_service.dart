import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mae_assignment/Booking/customer_info_provider.dart';

class CustomerFirestoreService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static Future<void> createRide(Map<String, dynamic> bookingData) async {
    final payload =
        CustomerInfoProvider.buildCustomerInfo(bookingData);

    await _db.collection('rides').add({
      ...payload,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}