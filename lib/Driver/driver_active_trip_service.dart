import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DriverActiveTripService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static CollectionReference<Map<String, dynamic>> get activeTripRef =>
      _firestore.collection('driver_active_trip');

  static String get currentDriverId {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No logged-in user found');
    }
    return user.uid;
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> activeTripStream() {
    return activeTripRef
        .where('driverId', isEqualTo: currentDriverId)
        .limit(1)
        .snapshots();
  }

  static Future<void> createActiveTrip(Map<String, dynamic> data) async {
    await clearExistingActiveTrip();

    await activeTripRef.add({
      'driverId': currentDriverId,
      'customerName': data['customerName'] ?? '',
      'pickup': data['pickup'] ?? '',
      'dropoff': data['dropoff'] ?? '',
      'duration': data['duration'] ?? '',
      'fare': (data['fare'] as num?)?.toDouble() ?? 0.0,
      'phone': data['phone'] ?? '',
      'pickupLat': (data['pickupLat'] as num?)?.toDouble(),
      'pickupLng': (data['pickupLng'] as num?)?.toDouble(),
      'dropoffLat': (data['dropoffLat'] as num?)?.toDouble(),
      'dropoffLng': (data['dropoffLng'] as num?)?.toDouble(),
      'date': data['date'] ?? 'Today',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> clearExistingActiveTrip() async {
    final snapshot = await activeTripRef
        .where('driverId', isEqualTo: currentDriverId)
        .get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  static Future<void> deleteActiveTrip(String docId) async {
    await activeTripRef.doc(docId).delete();
  }
}