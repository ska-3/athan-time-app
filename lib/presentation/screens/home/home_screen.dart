import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../providers/prayer_provider.dart';
import '../../providers/location_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/notification_provider.dart';
import '../../widgets/prayer_card.dart';
import '../../widgets/countdown_timer.dart';
import '../qibla/qibla_screen.dart';
import '../calendar/calendar_screen.dart';
import '../settings/settings_screen.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/text_styles.dart';

class HomeScreen extends StatefulWidget {/// Déclaration de la classe HomeScreen  statefullwidget widget de changer l'etat
  const HomeScreen({Key? key}) : super(key: key); ///Constructeur de HomeScreen

  @override ///on remplace une méthode de la classe parent
  State<HomeScreen> createState() => _HomeScreenState();///l'etat qui va gérer les données de HomeScreen
}

class _HomeScreenState extends State<HomeScreen> {///Classe d'état privée qui gère toute la logique du HomeScreen
  Timer? _countdownTimer;///Variable qui stocke le Timer du compte

  @override
  void initState() {///S'exécute UNE SEULE FOIS quand l'écran est créé
    super.initState();///Appelle d'abord le initState de la classe parente
    _loadData();///Charge les données (horaires de prière, localisation, etc.)
    _startCountdownTimer();///Démarre le timer qui met à jour le compte à rebours chaque seconde
  }

  @override
  void dispose() {///s'exécute quand utilisateur quitte l'écran
    _countdownTimer?.cancel();///annule le timer s'il existe
    super.dispose();///Appelle le dispose de la classe parente
  }

  void _startCountdownTimer() {///Méthode qui démarre un timer qui se répète toutes les secondes
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {///timer execute dans chaque seconde
      if (mounted) {///Vérifie si le widget est encore affiché à l'écran
        context.read<PrayerProvider>().updateCountdown();///Accède au PrayerProvider
      }
    });
  }

  Future<void> _loadData() async {///Méthode asynchrone qui charge toutes les données nécessaires au HomeScreen
    final locationProvider = context.read<LocationProvider>();///Récupère le provider de localisation
    final prayerProvider = context.read<PrayerProvider>();///Récupère le provider des horaires de prière
    final notificationProvider = context.read<NotificationProvider>();

    try {
      if (locationProvider.currentLocation == null) {///Vérifie si la localisation existe déjà
        await locationProvider.getCurrentLocation();
      }

      if (locationProvider.currentLocation != null) {///Vérifie si la localisation existe
        await prayerProvider.loadPrayerTimes(locationProvider.currentLocation!);

        if (prayerProvider.prayerTimes != null) {///Vérifie si l'heure de priere existe
          await notificationProvider.scheduleNotifications(
            prayerProvider.prayerTimes!,
          );
        }
      }
    } catch (e) {///ereur de chargement de donnee
      print('Erreur lors du chargement des données: $e');
    }
  }

  @override
  Widget build(BuildContext context) {///Construction de l'interface (build)
    return Scaffold(
      appBar: AppBar(
        title: const Text('Athan Time'),///title de l app
        actions: [
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return IconButton(
                icon: Icon(
                  themeProvider.isDarkMode
                      ? Icons.light_mode
                      : Icons.dark_mode,
                ),
                onPressed: () {///ki nenzel aleha yetbadel el mode
                  themeProvider.toggleTheme();
                },
                tooltip: themeProvider.isDarkMode
                    ? 'Mode clair'
                    : 'Mode sombre',
              );
            },
          ),
          IconButton(///settings icon
            icon: const Icon(Icons.settings),
            onPressed: () {/// kifeh bch nemchiw mel homescreen lel parametre
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SettingsScreen(),
                ),
              );
            },
            tooltip: 'Paramètres',
          ),
        ],
      ),
      body: RefreshIndicator(///ki taaml actualisé
        onRefresh: _loadData,
        child: Consumer3<PrayerProvider, LocationProvider, ThemeProvider>(
          builder: (context, prayerProvider, locationProvider, themeProvider, child) {
            if (prayerProvider.isLoading || locationProvider.isLoading) {///when time prayer refresh location refresh too
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [///kif na3mlo refresh chniya ysir
                    const CircularProgressIndicator(),
                    const SizedBox(height: 16),
                    Text(
                      'Chargement des horaires...',
                      style: AppTextStyles.bodyLarge,
                    ),
                  ],
                ),
              );
            }

            if (prayerProvider.error != null || locationProvider.error != null) {///when timeprayer and location null
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [///bech ykolek ereur de chargement
                      Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppColors.error,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Erreur de chargement',
                        style: AppTextStyles.h3.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(/// ici il n a pas connue qu elle est le probeleme lors de refresh
                        prayerProvider.error ?? locationProvider.error ?? 'Erreur inconnue',
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(///icon pour refresh
                        icon: const Icon(Icons.refresh),
                        label: const Text('Réessayer'),
                        onPressed: _loadData,
                      ),
                    ],
                  ),
                ),
              );
            }

            if (prayerProvider.prayerTimes == null) {///base de donnee de prayer times null
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [///icon outline there no data
                      Icon(
                        Icons.info_outline,
                        size: 64,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Aucune donnée disponible',
                        style: AppTextStyles.h4,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tirez vers le bas pour rafraîchir',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            final prayerTimes = prayerProvider.prayerTimes!;
            final prayers = prayerTimes.getAllPrayers();
            final nextPrayer = prayerProvider.nextPrayer; ///next prayer
            final timeUntilNext = prayerProvider.timeUntilNextPrayer;/// time until next prayer

            return ListView(
              children: [///location dans homescreen meloul
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(///icon de location
                            Icons.location_on,
                            color: AppColors.primary,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(///vide location
                                  locationProvider.currentLocation?.city ?? 'Localisation inconnue',
                                  style: AppTextStyles.h4,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  locationProvider.currentLocation?.country ?? '',
                                  style: AppTextStyles.bodySmall.copyWith(
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          TextButton.icon(///button changer location
                            icon: const Icon(Icons.edit_location, size: 20),
                            label: const Text('Changer'),
                            onPressed: () {
                              locationProvider.getCurrentLocation();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                if (nextPrayer != null && timeUntilNext != null)///when next prayer and time until next prayer vide
                  CountdownTimer(
                    duration: timeUntilNext,///time eli tahet location
                    prayerName: _getPrayerNameInFrench(nextPrayer.name),///prayer name en français
                  ),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text(///format date until next prayer how
                    _formatDate(DateTime.now()),
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                Padding(/// horaire de priere li tahet time until next prayer
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Horaires de prière',
                    style: AppTextStyles.h4,
                  ),
                ),

                const SizedBox(height: 8),

                ...prayers.map((prayer) {
                  final isNext = nextPrayer?.name == prayer.name;///next prayer
                  final isPassed = _isPrayerPassed(prayer.time);///passed prayer

                  return PrayerCard(///return prayer card kifeh lformat mtaaha
                    prayer: prayer,
                    isNext: isNext,
                    isPassed: isPassed,
                  );
                }).toList(),

                const SizedBox(height: 24),///box de "Qibla"

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.explore),
                          label: const Text('Qibla'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: () {///acceder de homescreen vers Qibla
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const QiblaScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 16),///box de calendrier
                      Expanded(
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.calendar_month),
                          label: const Text('Calendrier'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: () {///acceder de homescreen vers calendrier
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CalendarScreen(),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                Padding(/// texte under qibla et calendrier
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    'Données fournies par Aladhan API',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: Colors.grey,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  bool _isPrayerPassed(String prayerTime) {
    final now = DateTime.now();///date de ce moment là
    final parts = prayerTime.split(':');///decouper de 14:00 vers 14  00  00
    final prayerDateTime = DateTime(///thot prayer passed w prayer next par rapport l heure de ce moment là
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
    return prayerDateTime.isBefore(now);///next prayer
  }

  String _getPrayerNameInFrench(String name) {
    switch (name.toLowerCase()) {
      case 'fajr':
        return 'Fajr';
      case 'sunrise':
        return 'Lever du soleil';
      case 'dhuhr':
        return 'Dhuhr';
      case 'asr':
        return 'Asr';
      case 'maghrib':
        return 'Maghrib';
      case 'isha':
        return 'Isha';
      default:
        return name;
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
      'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'
    ];

    final days = [
      'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
    ];

    final dayName = days[date.weekday - 1];///formé une date de 02-02-2025 a par exmple lundi=1 dimanche=7

    return '$dayName ${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
