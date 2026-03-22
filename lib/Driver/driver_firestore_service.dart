import 'package:cloud_firestore/cloud_firestore.dart';

class DriverFirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get pendingRequestsRef =>
      _firestore.collection('driver_pending_requests');

  static Stream<QuerySnapshot<Map<String, dynamic>>> pendingRequestsStream() {
    return pendingRequestsRef.snapshots();
  }

  static Future<void> seedPendingRequestsIfEmpty() async {
    final snapshot = await pendingRequestsRef.get();
    if (snapshot.docs.isNotEmpty) return;

    final initialData = [
      {
        'customerName': 'Anna',
        'pickup': 'Jalan Bukit Bintang',
        'dropoff': 'KLCC',
        'duration': '12 min',
        'fare': 25.0,
        'phone': '+60 12-345 6789',
        'date': 'Today',
      },
      {
        'customerName': 'Beego',
        'pickup': 'Cheras',
        'dropoff': 'Mid Valley',
        'duration': '15 min',
        'fare': 22.0,
        'phone': '+60 11-888 1234',
        'date': 'Today',
      },
    ];

    for (final item in initialData) {
      await pendingRequestsRef.add(item);
    }
  }

  static Future<void> deletePendingRequest(String docId) async {
    await pendingRequestsRef.doc(docId).delete();
  }
}