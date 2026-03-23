import 'dart:convert';
import 'package:http/http.dart' as http;

class RouteSummaryService {
  static const String _apiKey = 'AIzaSyAzFdUFNNgYKwTwqBEtmtiUKGhD3tu25I4';

  static const String _endpoint =
      'https://routes.googleapis.com/directions/v2:computeRoutes';

  static Future<Map<String, dynamic>> computeRoute({
    required double originLat,
    required double originLng,
    required double destinationLat,
    required double destinationLng,
  }) async {
    final uri = Uri.parse(_endpoint);

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': _apiKey,
        'X-Goog-FieldMask':
            'routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline',
      },
      body: jsonEncode({
        'origin': {
          'location': {
            'latLng': {
              'latitude': originLat,
              'longitude': originLng,
            }
          }
        },
        'destination': {
          'location': {
            'latLng': {
              'latitude': destinationLat,
              'longitude': destinationLng,
            }
          }
        },
        'travelMode': 'DRIVE',
        'routingPreference': 'TRAFFIC_UNAWARE',
        'languageCode': 'en-US',
        'units': 'METRIC',
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to compute route: ${response.body}');
    }

    final Map<String, dynamic> body =
        jsonDecode(response.body) as Map<String, dynamic>;

    final routes = body['routes'] as List<dynamic>?;
    if (routes == null || routes.isEmpty) {
      throw Exception('No route found');
    }

    final route = routes.first as Map<String, dynamic>;

    final distanceMeters = (route['distanceMeters'] as num?)?.toDouble() ?? 0.0;
    final durationRaw = route['duration']?.toString() ?? '0s';

    return {
      'distanceMeters': distanceMeters,
      'durationSeconds': _parseGoogleDuration(durationRaw),
      'durationText': _formatDuration(_parseGoogleDuration(durationRaw)),
      'fare': _estimateFare(distanceMeters),
      'encodedPolyline': route['polyline']?['encodedPolyline'],
    };
  }

  static int _parseGoogleDuration(String value) {
    final cleaned = value.replaceAll('s', '').trim();
    return int.tryParse(cleaned) ?? 0;
  }

  static String _formatDuration(int totalSeconds) {
    if (totalSeconds <= 0) return '0 min';

    final totalMinutes = (totalSeconds / 60).ceil();

    if (totalMinutes < 60) {
      return '$totalMinutes mins';
    }

    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    if (minutes == 0) {
      return '$hours hr';
    }
    return '$hours hr $minutes mins';
  }

  static double _estimateFare(double distanceMeters) {
    const double baseFare = 5.0;
    const double perKmRate = 2.0;

    final distanceKm = distanceMeters / 1000.0;
    final fare = baseFare + (distanceKm * perKmRate);

    return double.parse(fare.toStringAsFixed(2));
  }
}