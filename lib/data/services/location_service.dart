import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import '../models/location.dart';

class LocationService {
  Future<UserLocation> getCurrentLocation() async {
    try {
      // Vérifier les permissions
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Les services de localisation sont désactivés');
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw Exception('Permission de localisation refusée');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw Exception('Permission de localisation refusée définitivement');
      }

      // Obtenir la position
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Obtenir l'adresse à partir des coordonnées
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      Placemark place = placemarks[0];

      return UserLocation(
        city: place.locality ?? 'Ville inconnue',
        country: place.country ?? 'Pays inconnu',
        address: '${place.street}, ${place.locality}',
        latitude: position.latitude,
        longitude: position.longitude,
        timezone: 'UTC',
      );
    } catch (e) {
      throw Exception('Erreur de localisation: $e');
    }
  }

  Future<double> getDistanceBetween(
      double startLat,
      double startLng,
      double endLat,
      double endLng,
      ) {
    return Future.value(
      Geolocator.distanceBetween(startLat, startLng, endLat, endLng),
    );
  }
}