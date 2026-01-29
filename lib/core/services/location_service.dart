import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

class LocationModel {
  final String name;
  final double latitude;
  final double longitude;
  final String source; // 'gps' or 'manual'

  LocationModel({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.source,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'lat': latitude,
      'lng': longitude,
      'source': source,
    };
  }

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      name: json['name'] ?? '',
      latitude: (json['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['lng'] as num?)?.toDouble() ?? 0.0,
      source: json['source'] ?? 'manual',
    );
  }
}

class LocationService {
  static const String _nominatimUrl = 'https://nominatim.openstreetmap.org';
  static const String _userAgent = 'NeighborhoodHelperApp/1.0';

  Future<LocationModel?> getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Test if location services are enabled.
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      // Location services are not enabled don't continue
      // accessing the position and request users of the 
      // App to enable the location services.
      return null;
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return null;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return null;
    } 

    final position = await Geolocator.getCurrentPosition();
    
    // Reverse Geocode to get name
    final name = await _getNameFromCoordinates(position.latitude, position.longitude);
    
    return LocationModel(
      name: name ?? '${position.latitude.toStringAsFixed(2)}, ${position.longitude.toStringAsFixed(2)}',
      latitude: position.latitude,
      longitude: position.longitude,
      source: 'gps',
    );
  }

  Future<String?> _getNameFromCoordinates(double lat, double lng) async {
    try {
      final url = Uri.parse('$_nominatimUrl/reverse?format=json&lat=$lat&lon=$lng&zoom=10&addressdetails=1');
      final response = await http.get(url, headers: {'User-Agent': _userAgent});
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return _formatLocationName(data);
      }
    } catch (e) {
      debugPrint('Error reverse geocoding: $e');
    }
    return null;
  }

  String? _formatLocationName(dynamic data) {
    if (data == null) return null;
    final address = data['address'];
    if (address != null) {
      final city = address['city'] ?? 
             address['town'] ?? 
             address['village'] ?? 
             address['suburb'] ??
             address['county'] ??
             address['city_district'] ??
             data['display_name']?.split(',').first;
      
      final countryCode = address['country_code']?.toString().toUpperCase();
      
      if (city != null && countryCode != null) {
        return "$city, $countryCode";
      }
      return city ?? data['display_name'];
    }
    return data['display_name'];
  }

  Future<List<LocationModel>> searchPlaces(String query) async {
    if (query.length < 3) return [];

    try {
      final url = Uri.parse('$_nominatimUrl/search?format=json&q=$query&limit=5&addressdetails=1');
      final response = await http.get(url, headers: {'User-Agent': _userAgent});

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((item) => LocationModel(
          name: _formatLocationName(item) ?? item['display_name'],
          latitude: double.parse(item['lat']),
          longitude: double.parse(item['lon']),
          source: 'manual',
        )).toList();
      }
    } catch (e) {
      debugPrint('Error searching places: $e');
    }
    return [];
  }
}
