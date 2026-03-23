import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DriverService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseAuth _auth = FirebaseAuth.instance;

  static String? get currentUid => _auth.currentUser?.uid;

  static DocumentReference<Map<String, dynamic>> driverRef(String uid) =>
      _firestore.collection('drivers').doc(uid);

  static Stream<DocumentSnapshot<Map<String, dynamic>>> driverStream(String uid) {
    return driverRef(uid).snapshots();
  }

  static Future<void> createOrUpdateDriverProfile({
    required String uid,
    required String email,
    required String name,
    required double rating,
    required String vehicle,
    required String plateNumber,
    required String color,
    required String workingArea,
    String? driverLicenseUrl,
    String? insuranceUrl,
    String? vehicleRegistrationUrl,
  }) async {
    final doc = await driverRef(uid).get();

    final data = <String, dynamic>{
      'uid': uid,
      'role': 'driver',
      'email': email,
      'name': name,
      'rating': rating,
      'vehicle': vehicle,
      'plateNumber': plateNumber,
      'color': color,
      'workingArea': workingArea,
      'updatedAt': FieldValue.serverTimestamp(),
    };

    data['documents'] = {
      'driverLicenseUrl': driverLicenseUrl ?? '',
      'insuranceUrl': insuranceUrl ?? '',
      'vehicleRegistrationUrl': vehicleRegistrationUrl ?? '',
    };

    if (!doc.exists) {
      data.addAll({
        'isOnline': false,
        'totalTrips': 0,
        'totalEarnings': 0.0,
        'profileImageUrl': '',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await driverRef(uid).set(data, SetOptions(merge: true));
  }

  static Future<DocumentSnapshot<Map<String, dynamic>>> getDriverDoc(
    String uid,
  ) async {
    return driverRef(uid).get();
  }

  static Future<void> updateWorkingStatus({
    required String uid,
    required bool isOnline,
  }) async {
    await driverRef(uid).set({
      'isOnline': isOnline,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> incrementDriverStats({
    required String uid,
    required double fare,
  }) async {
    await driverRef(uid).set({
      'totalTrips': FieldValue.increment(1),
      'totalEarnings': FieldValue.increment(fare),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static Future<void> updateDriverProfileImage({
    required String uid,
    required String profileImageUrl,
  }) async {
    await driverRef(uid).set({
      'profileImageUrl': profileImageUrl,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  static String formatCurrency(double value) {
    if (value == value.roundToDouble()) {
      return 'RM ${value.toStringAsFixed(0)}';
    }
    return 'RM ${value.toStringAsFixed(2)}';
  }
}