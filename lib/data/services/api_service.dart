import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/prayer_times.dart';

class ApiService {
  static const String baseUrl = 'https://api.aladhan.com/v1';

  Future<PrayerTimes> getTodayPrayerTimes({ ///recuperer les horaires de prieres d aujourd'hui en fonction de GPS donée
    required double latitude,
    required double longitude,
    int method = 2,
  }) async {
    //  CORRECTION: Format de date correct DD-MM-YYYY
    final now = DateTime.now();
    final day = now.day.toString().padLeft(2, '0');
    final month = now.month.toString().padLeft(2, '0');
    final year = now.year.toString();
    final dateStr = '$day-$month-$year';

    final url = Uri.parse( /// construction de l'url
      '$baseUrl/timings/$dateStr' /// l heure actuelle en seconde
          '?latitude=$latitude&longitude=$longitude&method=$method',/// methode de calcul
    );

    try {
      final response = await http.get(url);///attend reponse de serveur et get envoie requete get au serveur

      if (response.statusCode == 200) { ///reponse succees 200
        final jsonData = json.decode(response.body); ///convertir text json en map dart
        return PrayerTimes.fromJson(jsonData['data']); ///return object prayer times
      } else {
        throw Exception('Échec du chargement des horaires de prière');///return error
      }
    } catch (e) {///catch error
      throw Exception('Erreur de connexion: $e');///lancer une exception avec un message d error
    }
  }

  Future<List<PrayerTimes>> getMonthlyCalendar({///recuperer les horaires de prieres d un mois en fonction de GPS donée
    required double latitude,
    required double longitude,
    required int month,
    required int year,
    int method = 2,
  }) async {
    final url = Uri.parse(/// construction de l'url
      '$baseUrl/calendar/$year/$month'/// l heure actuelle en seconde
          '?latitude=$latitude&longitude=$longitude&method=$method',/// methode de calcul
    );

    try {///attend reponse de serveur et get envoie requete get au serveur
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final jsonData = json.decode(response.body);
        final List<dynamic> data = jsonData['data'];

        return data.map((item) => PrayerTimes.fromJson(item)).toList();///return list object prayer times
      } else {
        throw Exception('Échec du chargement du calendrier');///lancer une exception avec un message d error
      }
    } catch (e) {
      throw Exception('Erreur de connexion: $e');///lancer une exception avec un message d error
    }
  }
}