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

  static Future<void> updatePendingRequestStatus({
    required String docId,
    required String status,
    String? driverId,
    bool? isCancelled,
    int? rating,
  }) async {
    final data = <String, dynamic>{
      'status': status,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    if (driverId != null) {
      data['driverId'] = driverId;
    }

    if (isCancelled != null) {
      data['isCancelled'] = isCancelled;
    }

    if (rating != null) {
      data['rating'] = rating;
    }

    await pendingRequestsRef.doc(docId).set(data, SetOptions(merge: true));
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>> requestStream(
    String docId,
  ) {
    return pendingRequestsRef.doc(docId).snapshots();
  }

  static Future<Map<String, dynamic>> acceptPendingRequest({
    required String docId,
    required String driverId,
  }) async {
    final docRef = pendingRequestsRef.doc(docId);

    return _firestore.runTransaction<Map<String, dynamic>>((transaction) async {
      final snapshot = await transaction.get(docRef);

      if (!snapshot.exists) {
        throw Exception('Ride request not found');
      }

      final data = snapshot.data() ?? {};
      final status = (data['status'] ?? '').toString().toLowerCase();
      final isCancelled = data['isCancelled'] == true;

      if (isCancelled) {
        throw Exception('This ride request was cancelled by customer');
      }

      if (status != 'pending') {
        throw Exception('This ride request has been accepted by another driver');
      }

      transaction.update(docRef, {
        'status': 'accepted',
        'driverId': driverId,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return {
        ...data,
        'docId': snapshot.id,
        'status': 'accepted',
        'driverId': driverId,
      };
    });
  }
}