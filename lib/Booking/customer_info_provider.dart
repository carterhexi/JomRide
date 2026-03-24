// lib/Customer/customer_info_provider.dart
import 'package:intl/intl.dart';

class CustomerInfoProvider {
  /// Safely read string fields from a map. Returns '' if null.
  static String _s(Map<String, dynamic> data, String key) {
    final v = data[key];
    return (v is String) ? v : (v?.toString() ?? '');
  }

  /// Safely read bool fields. Defaults to false.
  static bool _b(Map<String, dynamic> data, String key) {
    final v = data[key];
    if (v is bool) return v;
    if (v is String) return v.toLowerCase() == 'true';
    return false;
  }

  /// Safely read int fields. Defaults to 0.
  static int _i(Map<String, dynamic> data, String key) {
    final v = data[key];
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  /// customerId (e.g., "CUST-0001")
  static String getCustomerId(Map<String, dynamic> data) =>
      _s(data, 'customerId');

  /// name (e.g., "Wong Zhi Xian")
  static String getName(Map<String, dynamic> data) =>
      _s(data, 'name');

  /// phone (e.g., "+60 12-345 6789")
  static String getPhone(Map<String, dynamic> data) =>
      _s(data, 'phone');

  /// pickup location
  static String getPickup(Map<String, dynamic> data) =>
      _s(data, 'pickup');

  /// dropoff location
  static String getDropoff(Map<String, dynamic> data) =>
      _s(data, 'dropoff');

  /// bookingTime as ISO-8601 or formatted string
  static String getBookingTime(
    Map<String, dynamic> data, {
    bool iso = true,
  }) {
    final raw = data['bookingTime'];
    DateTime? dt;

    if (raw is DateTime) {
      dt = raw;
    } else if (raw is String && raw.isNotEmpty) {
      dt = DateTime.tryParse(raw);
    }

    if (dt == null) return '';

    return iso
        ? dt.toIso8601String()
        : DateFormat('d MMM yyyy, h:mm a').format(dt);
  }

  // =======================
  // Cancel & Rating
  // =======================

  /// Whether booking is cancelled
  static bool getIsCancelled(Map<String, dynamic> data) =>
      _b(data, 'isCancelled');

  /// Rating (1–5). Returns 0 if not rated.
  static int getRating(Map<String, dynamic> data) =>
      _i(data, 'rating');

  /// Build normalized customer info payload
  static Map<String, dynamic> buildCustomerInfo(
    Map<String, dynamic> data, {
    bool bookingTimeIso = true,
  }) {
    return {
      'customerId': getCustomerId(data),
      'name': getName(data),
      'phone': getPhone(data),
      'pickup': getPickup(data),
      'dropoff': getDropoff(data),
      'bookingTime': getBookingTime(data, iso: bookingTimeIso),
      'isCancelled': getIsCancelled(data),
      'rating': getRating(data),
    };
  }

  /// Convenience helper when values come directly from UI
  static Map<String, dynamic> fromValues({
    required String customerId,
    required String name,
    required String phone,
    required String pickup,
    required String dropoff,
    required DateTime bookingTime,
    bool isCancelled = false,
    int rating = 0, // 1–5
    bool bookingTimeIso = true,
  }) {
    return buildCustomerInfo({
      'customerId': customerId,
      'name': name,
      'phone': phone,
      'pickup': pickup,
      'dropoff': dropoff,
      'bookingTime': bookingTime,
      'isCancelled': isCancelled,
      'rating': rating,
    }, bookingTimeIso: bookingTimeIso);
  }
}