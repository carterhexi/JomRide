import 'package:cloud_firestore/cloud_firestore.dart';

class DriverFirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get pendingRequestsRef =>
      _firestore.collection('driver_pending_requests');

  static Stream<QuerySnapshot<Map<String, dynamic>>> pendingRequestsStream() {
    return pendingRequestsRef
        .where('status', isEqualTo: 'pending')
        .snapshots();
  }

  static Future<void> deletePendingRequest(String docId) async {
    await pendingRequestsRef.doc(docId).delete();
  }

  static Future<void> createTestPendingRequest() async {
    await pendingRequestsRef.add({
      'customerName': 'Jason',
      'pickup': 'Cheras',
      'dropoff': 'Mid Valley',
      'duration': '10 mins',
      'fare': 25.0,
      'phone': '+60111111111',
      'status': 'pending',
      'pickupLat': 3.1019,
      'pickupLng': 101.7117,
      'dropoffLat': 3.1181,
      'dropoffLng': 101.6770,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}