import 'package:intl/intl.dart';

class CustomerInfoProvider {
  static String _readString(Map<String, dynamic> data, String key) {
    final v = data[key];
    return v is String ? v : (v?.toString() ?? '');
  }

  static bool _readBool(Map<String, dynamic> data, String key) {
    final v = data[key];
    if (v is bool) return v;
    if (v is String) return v.toLowerCase() == 'true';
    return false;
  }

  static int _readInt(Map<String, dynamic> data, String key) {
    final v = data[key];
    if (v is int) return v;
    if (v is double) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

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

  static Map<String, dynamic> buildCustomerInfo(
    Map<String, dynamic> data, {
    bool bookingTimeIso = true,
  }) {
    return {
      'customerId': _readString(data, 'customerId'),
      'name': _readString(data, 'name'),
      'phone': _readString(data, 'phone'),
      'pickup': _readString(data, 'pickup'),
      'dropoff': _readString(data, 'dropoff'),
      'bookingTime': getBookingTime(data, iso: bookingTimeIso),
      'isCancelled': _readBool(data, 'isCancelled'),
      'rating': _readInt(data, 'rating'),
    };
  }

  static Map<String, dynamic> fromValues({
    required String customerId,
    required String name,
    required String phone,
    required String pickup,
    required String dropoff,
    required DateTime bookingTime,
    bool isCancelled = false,
    int rating = 0,
    bool bookingTimeIso = true,
  }) {
    return buildCustomerInfo(
      {
        'customerId': customerId,
        'name': name,
        'phone': phone,
        'pickup': pickup,
        'dropoff': dropoff,
        'bookingTime': bookingTime,
        'isCancelled': isCancelled,
        'rating': rating,
      },
      bookingTimeIso: bookingTimeIso,
    );
  }
}