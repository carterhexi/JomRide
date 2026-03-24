import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DriverActiveTripService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static CollectionReference<Map<String, dynamic>> get activeTripRef =>
      _firestore.collection('driver_active_trip');

  static String? get currentDriverId => _auth.currentUser?.uid;

  static Stream<QuerySnapshot<Map<String, dynamic>>> activeTripStream() {
    final driverId = currentDriverId;
    if (driverId == null) {
      return const Stream.empty();
    }

    return activeTripRef
        .where('driverId', isEqualTo: driverId)
        .limit(1)
        .snapshots();
  }

  static Future<DocumentReference<Map<String, dynamic>>> createActiveTrip(
    Map<String, dynamic> data,
  ) async {
    final driverId = currentDriverId;
    if (driverId == null) {
      throw Exception('No logged-in user found');
    }

    await clearExistingActiveTrip();

    return activeTripRef.add({
      'requestId': data['requestId'] ?? data['docId'] ?? '',
      'driverId': driverId,
      'customerId': data['customerId'] ?? '',
      'name': data['name'] ?? '',
      'customerName': data['customerName'] ?? data['name'] ?? '',
      'pickup': data['pickup'] ?? '',
      'dropoff': data['dropoff'] ?? '',
      'duration': data['duration'] ?? '',
      'fare': (data['fare'] as num?)?.toDouble() ?? 0.0,
      'phone': data['phone'] ?? '',
      'bookingTime': data['bookingTime'] ?? '',
      'isCancelled': data['isCancelled'] ?? false,
      'rating': data['rating'] ?? 0,
      'pickupLat': (data['pickupLat'] as num?)?.toDouble(),
      'pickupLng': (data['pickupLng'] as num?)?.toDouble(),
      'dropoffLat': (data['dropoffLat'] as num?)?.toDouble(),
      'dropoffLng': (data['dropoffLng'] as num?)?.toDouble(),
      'status': 'active',
      'date': FieldValue.serverTimestamp(),
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> clearExistingActiveTrip() async {
    final driverId = currentDriverId;
    if (driverId == null) {
      throw Exception('No logged-in user found');
    }

    final snapshot =
        await activeTripRef.where('driverId', isEqualTo: driverId).get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  static Future<void> deleteActiveTrip(String docId) async {
    await activeTripRef.doc(docId).delete();
  }
}