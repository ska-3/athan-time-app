import 'package:flutter/foundation.dart';
import 'dart:math' as math;
import '../../data/models/location.dart';
import '../../data/services/location_service.dart';

class LocationProvider with ChangeNotifier {
  final LocationService _locationService = LocationService();

  UserLocation? _currentLocation;
  bool _isLoading = false;
  String? _error;

  UserLocation? get currentLocation => _currentLocation;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> initialize() async {
    await getCurrentLocation();
  }

  Future<void> getCurrentLocation() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentLocation = await _locationService.getCurrentLocation();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  double getQiblaDirection() {
    if (_currentLocation == null) return 0.0;

    const kaabaLat = 21.4225;
    const kaabaLng = 39.8262;

    final lat1 = _toRadians(_currentLocation!.latitude);
    final lng1 = _toRadians(_currentLocation!.longitude);
    final lat2 = _toRadians(kaabaLat);
    final lng2 = _toRadians(kaabaLng);

    final dLng = lng2 - lng1;

    final y = math.sin(dLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLng);

    final bearing = math.atan2(y, x);
    final qiblaDirection = (bearing * 180 / math.pi + 360) % 360;

    return qiblaDirection;
  }

  double _toRadians(double degrees) {
    return degrees * math.pi / 180;
  }
}
