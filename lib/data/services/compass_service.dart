import 'dart:async';
import 'package:flutter_compass/flutter_compass.dart';

class CompassService {
  StreamSubscription<CompassEvent>? _subscription;
  final StreamController<double> _headingController = StreamController<double>.broadcast();

  Future<bool> isCompassAvailable() async {
    try {
      final stream = FlutterCompass.events;
      return stream != null;
    } catch (e) {
      return false;
    }
  }

  Stream<double> getCompassStream() {
    final compassStream = FlutterCompass.events;

    if (compassStream != null) {
      _subscription = compassStream.listen((CompassEvent event) {
        double heading = event.heading ?? 0;
        _headingController.add(heading);
      });
    }

    return _headingController.stream;
  }

  double calculateQiblaAngle(double currentHeading, double qiblaDirection) {
    double angle = qiblaDirection - currentHeading;

    // Normaliser l'angle entre -180 et 180
    if (angle > 180) {
      angle -= 360;
    } else if (angle < -180) {
      angle += 360;
    }

    return angle;
  }

  void dispose() {
    _subscription?.cancel();
    _headingController.close();
  }
}