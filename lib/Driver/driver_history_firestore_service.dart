import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DriverHistoryFirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static CollectionReference<Map<String, dynamic>> get historyRef =>
      _firestore.collection('driver_trip_history');

  static String get currentDriverId {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No logged-in user found');
    }
    return user.uid;
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> historyStream() {
    return historyRef
        .where('driverId', isEqualTo: currentDriverId)
        .orderBy('date', descending: true)
        .snapshots();
  }

  static Future<void> addHistory({
    required Map<String, dynamic> data,
    required String status,
  }) async {
    await historyRef.add({
      'requestId': data['requestId'] ?? '',
      'driverId': currentDriverId,
      'customerId': data['customerId'] ?? '',
      'customerName': data['customerName'] ?? data['name'] ?? '',
      'pickup': data['pickup'] ?? '',
      'dropoff': data['dropoff'] ?? '',
      'duration': data['duration'] ?? '',
      'fare': (data['fare'] as num?)?.toDouble() ?? 0.0,
      'phone': data['phone'] ?? '',
      'pickupLat': (data['pickupLat'] as num?)?.toDouble(),
      'pickupLng': (data['pickupLng'] as num?)?.toDouble(),
      'dropoffLat': (data['dropoffLat'] as num?)?.toDouble(),
      'dropoffLng': (data['dropoffLng'] as num?)?.toDouble(),
      'rating': (data['rating'] as num?)?.toInt() ?? 0,
      'status': status.toLowerCase(),
      'date': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}