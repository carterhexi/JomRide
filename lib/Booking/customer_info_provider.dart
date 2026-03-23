// lib/Customer/customer_info_provider.dart
import 'package:intl/intl.dart';

class CustomerInfoProvider {
  /// Safely read string fields from a map. Returns '' if null.
  static String _s(Map<String, dynamic> data, String key) {
    final v = data[key];
    return (v is String) ? v : (v?.toString() ?? '');
  }

  /// customerId (e.g., "CUST-0001")
  static String getCustomerId(Map<String, dynamic> data) {
    return _s(data, 'customerId');
  }

  /// name (e.g., "Wong Zhi Xian")
  static String getName(Map<String, dynamic> data) {
    return _s(data, 'name');
  }

  /// phone (e.g., "+60 12-345 6789")
  static String getPhone(Map<String, dynamic> data) {
    return _s(data, 'phone');
  }

  /// pickup location (string address or place name)
  static String getPickup(Map<String, dynamic> data) {
    return _s(data, 'pickup');
  }

  /// dropoff location (string address or place name)
  static String getDropoff(Map<String, dynamic> data) {
    return _s(data, 'dropoff');
  }

  /// bookingTime as ISO-8601 string or formatted fallback.
  /// Accepts either a DateTime instance or a String in data['bookingTime'].
  /// If missing, returns ''.
  static String getBookingTime(Map<String, dynamic> data, {bool iso = true}) {
    final raw = data['bookingTime'];
    DateTime? dt;
    if (raw is DateTime) {
      dt = raw;
    } else if (raw is String && raw.isNotEmpty) {
      // Try parse ISO-8601 or common formats.
      try {
        dt = DateTime.tryParse(raw);
      } catch (_) {
        dt = null;
      }
    }

    if (dt == null) return '';

    if (iso) {
      // Send in ISO-8601 for backend/driver apps.
      return dt.toIso8601String();
    } else {
      // Human-readable fallback (e.g., "23 Mar 2026, 10:12 PM")
      final f = DateFormat('d MMM yyyy, h:mm a');
      return f.format(dt);
    }
  }

  /// Build a normalized payload for sending to driver.
  /// Expected keys in [data]:
  ///   - customerId, name, phone, pickup, dropoff, bookingTime (DateTime or String)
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
    };
  }

  /// Convenience: if your UI collects fields separately.
  static Map<String, dynamic> fromValues({
    required String customerId,
    required String name,
    required String phone,
    required String pickup,
    required String dropoff,
    required DateTime bookingTime,
    bool bookingTimeIso = true,
  }) {
    return buildCustomerInfo({
      'customerId': customerId,
      'name': name,
      'phone': phone,
      'pickup': pickup,
      'dropoff': dropoff,
      'bookingTime': bookingTime,
    }, bookingTimeIso: bookingTimeIso);
  }
}