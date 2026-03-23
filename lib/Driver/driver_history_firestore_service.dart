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
        .snapshots();
  }

  static Future<void> addHistory({
    required Map<String, dynamic> data,
    required String status,
  }) async {
    await historyRef.add({
      'driverId': currentDriverId,
      'customerName': data['customerName'] ?? '',
      'pickup': data['pickup'] ?? '',
      'dropoff': data['dropoff'] ?? '',
      'duration': data['duration'] ?? '',
      'fare': (data['fare'] as num?)?.toDouble() ?? 0.0,
      'phone': data['phone'] ?? '',
      'status': status,
      'date': Timestamp.now(), // 或你要存格式化字符串也可以
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}