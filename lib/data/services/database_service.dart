import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/prayer_times.dart';
import '../models/location.dart';

class DatabaseService {
  static Database? _database;
  static const String tablePrayerTimes = 'prayer_times';
  static const String tableLocations = 'locations';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'athan_time.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Table pour les horaires de prière
    await db.execute('''
      CREATE TABLE $tablePrayerTimes (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        fajr TEXT NOT NULL,
        sunrise TEXT NOT NULL,
        dhuhr TEXT NOT NULL,
        asr TEXT NOT NULL,
        maghrib TEXT NOT NULL,
        isha TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // Table pour les localisations sauvegardées
    await db.execute('''
      CREATE TABLE $tableLocations (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        city TEXT NOT NULL,
        country TEXT NOT NULL,
        address TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        timezone TEXT NOT NULL,
        is_current INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> savePrayerTimes(PrayerTimes prayerTimes) async {
    final db = await database;

    await db.insert(
      tablePrayerTimes,
      {
        'date': prayerTimes.date.toIso8601String(),
        'fajr': prayerTimes.fajr,
        'sunrise': prayerTimes.sunrise,
        'dhuhr': prayerTimes.dhuhr,
        'asr': prayerTimes.asr,
        'maghrib': prayerTimes.maghrib,
        'isha': prayerTimes.isha,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<PrayerTimes?> getTodayPrayerTimes() async {
    final db = await database;
    final today = DateTime.now().toIso8601String().split('T')[0];

    final List<Map<String, dynamic>> maps = await db.query(
      tablePrayerTimes,
      where: 'date LIKE ?',
      whereArgs: ['$today%'],
      orderBy: 'created_at DESC',
      limit: 1,
    );

    if (maps.isEmpty) return null;

    final map = maps.first;
    return PrayerTimes(
      date: DateTime.parse(map['date']),
      fajr: map['fajr'],
      sunrise: map['sunrise'],
      dhuhr: map['dhuhr'],
      asr: map['asr'],
      maghrib: map['maghrib'],
      isha: map['isha'],
    );
  }

  Future<PrayerTimes?> getPrayerTimesByDate(String date) async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      tablePrayerTimes,
      where: 'date LIKE ?',
      whereArgs: ['$date%'],
      orderBy: 'created_at DESC',
      limit: 1,
    );

    if (maps.isEmpty) return null;

    final map = maps.first;
    return PrayerTimes(
      date: DateTime.parse(map['date']),
      fajr: map['fajr'],
      sunrise: map['sunrise'],
      dhuhr: map['dhuhr'],
      asr: map['asr'],
      maghrib: map['maghrib'],
      isha: map['isha'],
    );
  }

  // Supprimer les anciennes données (plus de 30 jours)
  Future<void> cleanOldData() async {
    final db = await database;
    final thirtyDaysAgo = DateTime.now().subtract(const Duration(days: 30));
    final cutoffDate = thirtyDaysAgo.toIso8601String().split('T')[0];

    await db.delete(
      tablePrayerTimes,
      where: 'date < ?',
      whereArgs: [cutoffDate],
    );
  }

  // Sauvegarder une localisation
  Future<void> saveLocation(UserLocation location) async {
    final db = await database;

    await db.update(
      tableLocations,
      {'is_current': 0},
    );

    await db.insert(
      tableLocations,
      {
        'city': location.city,
        'country': location.country,
        'address': location.address,
        'latitude': location.latitude,
        'longitude': location.longitude,
        'timezone': location.timezone,
        'is_current': 1,
        'created_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Récupérer la localisation courante
  Future<UserLocation?> getCurrentLocation() async {
    final db = await database;

    final List<Map<String, dynamic>> maps = await db.query(
      tableLocations,
      where: 'is_current = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (maps.isEmpty) return null;

    final map = maps.first;
    return UserLocation(
      city: map['city'],
      country: map['country'],
      address: map['address'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      timezone: map['timezone'],
    );
  }

  // Fermer la base de données
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
