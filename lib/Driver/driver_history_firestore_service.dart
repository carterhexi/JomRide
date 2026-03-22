import 'package:cloud_firestore/cloud_firestore.dart';

class DriverHistoryFirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get historyRef =>
      _firestore.collection('driver_trip_history');

  static Stream<QuerySnapshot<Map<String, dynamic>>> historyStream() {
    return historyRef
        .where('driverId', isEqualTo: 'driver_001')
        .snapshots();
  }

  static Future<void> addHistory({
    required Map<String, dynamic> data,
    required String status,
  }) async {
    await historyRef.add({
      'driverId': 'driver_001',
      'customerName': data['customerName'] ?? '',
      'pickup': data['pickup'] ?? '',
      'dropoff': data['dropoff'] ?? '',
      'duration': data['duration'] ?? '',
      'fare': (data['fare'] as num?)?.toDouble() ?? 0.0,
      'phone': data['phone'] ?? '',
      'status': status,
      'date': 'Today',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<void> seedHistoryIfEmpty() async {
    final snapshot = await historyRef.limit(1).get();
    if (snapshot.docs.isNotEmpty) return;

    await historyRef.add({
      'driverId': 'driver_001',
      'customerName': 'Sample Passenger',
      'pickup': 'Sample Pickup',
      'dropoff': 'Sample Drop-off',
      'duration': '10 min',
      'fare': 18.0,
      'phone': '+60120000000',
      'status': 'completed',
      'date': 'Yesterday',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}