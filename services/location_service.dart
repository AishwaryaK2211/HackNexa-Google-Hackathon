import 'dart:math' as math;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

class LocationService {
  static LocationService? _instance;
  static LocationService get instance => _instance ??= LocationService._();

  LocationService._();

  bool _isServiceEnabled = false;
  LocationPermission _permission = LocationPermission.denied;

  Future<bool> init() async {
    _isServiceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!_isServiceEnabled) {
      return false;
    }

    _permission = await Geolocator.checkPermission();
    if (_permission == LocationPermission.denied) {
      _permission = await Geolocator.requestPermission();
      if (_permission == LocationPermission.denied) {
        return false;
      }
    }

    if (_permission == LocationPermission.deniedForever) {
      return false;
    }

    return true;
  }

  Future<Position> getCurrentPosition() async {
    if (!_isServiceEnabled) {
      throw Exception('Location services are disabled.');
    }

    if (_permission == LocationPermission.denied ||
        _permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are denied.');
    }

    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

  Stream<Position> getPositionStream() {
    if (_permission == LocationPermission.denied ||
        _permission == LocationPermission.deniedForever) {
      throw Exception('Location permissions are denied.');
    }

    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Update every 10 meters
      ),
    );
  }

  Future<double> calculateDistance(double startLat, double startLon, double endLat, double endLon) async {
    return await Geolocator.distanceBetween(startLat, startLon, endLat, endLon);
  }

  Future<bool> isLocationServiceEnabled() async {
    return await Geolocator.isLocationServiceEnabled();
  }

  Future<LocationPermission> checkPermission() async {
    return await Geolocator.checkPermission();
  }

  Future<LocationPermission> requestPermission() async {
    return await Geolocator.requestPermission();
  }
  
  /// Get address from coordinates
  Future<String> getAddressFromCoordinates(double latitude, double longitude) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isNotEmpty) {
        Placemark place = placemarks[0];
        return '${place.street}, ${place.subLocality}, ${place.locality}, ${place.postalCode}, ${place.country}';
      }
      return 'Address not found';
    } catch (e) {
      return 'Error getting address: $e';
    }
  }

  /// Get coordinates from address
  Future<Position?> getCoordinatesFromAddress(String address) async {
    try {
      List<Location> locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        return Position(
          latitude: locations[0].latitude,
          longitude: locations[0].longitude,
          timestamp: DateTime.now(),
          accuracy: 0,
          altitude: 0,
          heading: 0,
          speed: 0,
          speedAccuracy: 0,
        );
      }
      return null;
    } catch (e) {
      print('Error getting coordinates: $e');
      return null;
    }
  }
  
  /// Check if position is in a circular area
  bool isPositionInArea({
    required Position position,
    required double centerLat,
    required double centerLon,
    required double radiusInMeters,
  }) {
    double distance = Geolocator.distanceBetween(
      centerLat,
      centerLon,
      position.latitude,
      position.longitude,
    );
    return distance <= radiusInMeters;
  }
  
  /// Calculate bearing between two points
  double calculateBearing(double startLat, double startLon, double endLat, double endLon) {
    double startLatRad = startLat * (3.141592653589793 / 180);
    double startLonRad = startLon * (3.141592653589793 / 180);
    double endLatRad = endLat * (3.141592653589793 / 180);
    double endLonRad = endLon * (3.141592653589793 / 180);
    
    double y = math.sin(endLonRad - startLonRad) * math.cos(endLatRad);
    double x = math.cos(startLatRad) * math.sin(endLatRad) - 
          math.sin(startLatRad) * math.cos(endLatRad) * math.cos(endLonRad - startLonRad);
    
    double bearing = math.atan2(y, x);
    bearing = bearing * (180 / 3.141592653589793);
    return (bearing + 360) % 360;
  }
}