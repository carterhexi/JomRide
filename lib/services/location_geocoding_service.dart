import 'dart:convert';
import 'package:http/http.dart' as http;

class LocationGeocodingService {
  static const String _apiKey = 'AIzaSyAzFdUFNNgYKwTwqBEtmtiUKGhD3tu25I4';

  static Future<Map<String, double>> addressToLatLng(String address) async {
    final trimmed = address.trim();
    if (trimmed.isEmpty) {
      throw Exception('Address cannot be empty');
    }

    final url = Uri.parse(
      'https://maps.googleapis.com/maps/api/geocode/json'
      '?address=${Uri.encodeComponent(trimmed)}&key=$_apiKey',
    );

    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to call Geocoding API');
    }

    final Map<String, dynamic> body =
        jsonDecode(response.body) as Map<String, dynamic>;

    final status = body['status']?.toString() ?? 'UNKNOWN';

    if (status != 'OK') {
      throw Exception('Geocoding failed: $status');
    }

    final results = body['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) {
      throw Exception('No location found for: $trimmed');
    }

    final first = results.first as Map<String, dynamic>;
    final location = first['geometry']?['location'] as Map<String, dynamic>?;

    if (location == null) {
      throw Exception('Invalid geocoding result');
    }

    return {
      'lat': (location['lat'] as num).toDouble(),
      'lng': (location['lng'] as num).toDouble(),
    };
  }
}