import 'package:flutter/foundation.dart';
import 'dart:async';
import '../../data/services/compass_service.dart';

class CompassProvider with ChangeNotifier {
  final CompassService _compassService = CompassService();

  double _currentHeading = 0.0;
  bool _isAvailable = false;
  StreamSubscription<double>? _subscription;

  double get currentHeading => _currentHeading;
  bool get isAvailable => _isAvailable;

  Future<void> initialize() async {
    _isAvailable = await _compassService.isCompassAvailable();

    if (_isAvailable) {
      _subscription = _compassService.getCompassStream().listen((heading) {
        _currentHeading = heading;
        notifyListeners();
      });
    }

    notifyListeners();
  }

  double getQiblaAngle(double qiblaDirection) {
    return _compassService.calculateQiblaAngle(_currentHeading, qiblaDirection);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _compassService.dispose();
    super.dispose();
  }
}
