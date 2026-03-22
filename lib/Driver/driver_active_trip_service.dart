import 'package:cloud_firestore/cloud_firestore.dart';

class DriverActiveTripService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get activeTripRef =>
      _firestore.collection('driver_active_trip');

  static Stream<QuerySnapshot<Map<String, dynamic>>> activeTripStream() {
    return activeTripRef
        .where('driverId', isEqualTo: 'driver_001')
        .limit(1)
        .snapshots();
  }

  static Future<void> createActiveTrip(Map<String, dynamic> data) async {
    await clearExistingActiveTrip();

    await activeTripRef.add({
      'driverId': 'driver_001',
      'customerName': data['customerName'] ?? '',
      'pickup': data['pickup'] ?? '',
      'dropoff': data['dropoff'] ?? '',
      'duration': data['duration'] ?? '',
      'fare': (data['fare'] as num?)?.toDouble() ?? 0.0,
      'phone': data['phone'] ?? '',
      'date': data['date'] ?? 'Today',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> clearExistingActiveTrip() async {
    final snapshot =
        await activeTripRef.where('driverId', isEqualTo: 'driver_001').get();

    for (final doc in snapshot.docs) {
      await doc.reference.delete();
    }
  }

  static Future<void> deleteActiveTrip(String docId) async {
    await activeTripRef.doc(docId).delete();
  }
}