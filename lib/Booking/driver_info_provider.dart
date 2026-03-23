import 'dart:math';

class DriverInfoProvider {
  static final Random _random = Random();

  static const List<String> _traits = [
    'Talkative',
    'Friendly',
    'Polite',
    'Punctual',
    'Helpful',
    'Patient',
    'Professional',
    'Safe Driver',
    'Clean Car',
    'Good Navigation'
  ];

  static String getDriverName(Map<String, dynamic> data) {
    return data['name'] ?? 'Unknown';
  }

  static String getCarModel(Map<String, dynamic> data) {
    return data['carModel'] ?? 'Unknown';
  }

  static double getRating(Map<String, dynamic> data) {
    return (data['rating'] as num?)?.toDouble() ?? 0.0;
  }
  
  static String getTrait() {
    return _traits[_random.nextInt(_traits.length)];
  }

  static Map<String, dynamic> buildDriverInfo(
    Map<String, dynamic> data,
  ) {
    return {
      'driverName': getDriverName(data),
      'carModel': getCarModel(data),
      'rating': getRating(data),
      'trait': getTrait(),
    };
  }
}