import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DriverFirestoreService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static CollectionReference<Map<String, dynamic>> get pendingRequestsRef =>
      _firestore.collection('driver_pending_requests');

  static String get currentDriverId {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('No logged-in user found');
    }
    return user.uid;
  }

  static Stream<QuerySnapshot<Map<String, dynamic>>> pendingRequestsStream() {
    return pendingRequestsRef
        .where('driverId', isEqualTo: currentDriverId)
        .snapshots();
  }

  static Future<void> deletePendingRequest(String docId) async {
    await pendingRequestsRef.doc(docId).delete();
  }
}