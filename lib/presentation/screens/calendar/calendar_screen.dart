import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../providers/calendar_provider.dart';
import '../../providers/location_provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/text_styles.dart';

class CalendarScreen extends StatefulWidget {///Un écran qui peut changer (afficher différentes dates, horaires)
  const CalendarScreen({Key? key}) : super(key: key);///Crée un état `_CalendarScreenState` qui gère les données de l'écran

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  @override
  void initState() {///Fonction qui s'exécute une seule fois quand l'écran s'ouvre
    super.initState();
    _loadCalendar();///Appelle `_loadCalendar()` pour charger les horaires du mois
  }

  Future<void> _loadCalendar() async {///Chargement du calendrier
    final locationProvider = context.read<LocationProvider>();///Récupère la localisation de l'utilisateur
    final calendarProvider = context.read<CalendarProvider>();///Récupère le provider du calendrier (qui gère les données)

    if (locationProvider.currentLocation != null) {///Vérifie si la localisation existe
      await calendarProvider.loadMonthlyCalendar(
        locationProvider.currentLocation!,
        calendarProvider.focusedDay,///Charge les horaires de tout le mois depuis l'API pour cette localisation
      );
    }
  }

  @override
  Widget build(BuildContext context) {///Construction de l'interface (build)
    return Scaffold(///La structure de base (barre du haut + corps)
      appBar: AppBar(///Barre du haut avec le titre "Calendrier des prières"
        title: const Text('Calendrier des prières'),
        centerTitle: true,
      ),
      body: Consumer2<CalendarProvider, LocationProvider>(/// a cause de 2 provider (calendar et location) il peut mettre à jour auto quand les données changent
        builder: (context, calendarProvider, locationProvider, child) {/// build yemchi m3a calendar et location
          if (calendarProvider.isLoading) {///État de chargement c est Un cercle qui tourne (spinner) pendant que les données se chargen
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (calendarProvider.error != null) {///Gestion des erreurs de calendar
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: AppColors.error, ///Icône d'erreur rouge
                  ),
                  const SizedBox(height: 16),
                  Text(
                    calendarProvider.error!, ///Message d'erreur
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bodyLarge,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton( ///Bouton Réessayer pour recharger
                    onPressed: _loadCalendar,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          final selectedPrayers = calendarProvider.getPrayerTimesForDay(///Récupération des horaires du jour sélectionné
            calendarProvider.selectedDay,///Récupère les horaires de prière pour le jour que l'utilisateur a cliqué dans le calendrier
          );

          return Column(
            children: [
              Card(
                margin: const EdgeInsets.all(16),
                child: TableCalendar(
                  firstDay: DateTime.utc(2020, 1, 1),///debut du calendrier 2020
                  lastDay: DateTime.utc(2030, 12, 31),///fin de calendrier 2030
                  focusedDay: calendarProvider.focusedDay,///Le mois actuellement affiché
                  selectedDayPredicate: (day) {///Vérifie quel jour est sélectionné (pour le colorer)
                    return isSameDay(calendarProvider.selectedDay, day);///return sameDay selected
                  },
                  onDaySelected: (selectedDay, focusedDay) {///Enregistre le jour cliqué et met à jour l'affichage
                    calendarProvider.selectDay(selectedDay);
                    calendarProvider.changeFocusedDay(focusedDay);
                  },///Utilisateur clique sur "25 décembre" → Le jour devient coloré et les horaires du 25 s'affichent en bas
                  onPageChanged: (focusedDay) {///Changement de mois
                    calendarProvider.changeFocusedDay(focusedDay);///changement de jour
                    if (locationProvider.currentLocation != null) {///quand il est vide location
                      calendarProvider.loadMonthlyCalendar(
                        locationProvider.currentLocation!,
                        focusedDay,///Chargement du calendrier
                      );
                    }
                  },
                  calendarStyle: CalendarStyle(///style de calendrier
                    selectedDecoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    todayDecoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    weekendTextStyle: TextStyle(color: AppColors.error),
                  ),
                  headerStyle: HeaderStyle(
                    formatButtonVisible: false,
                    titleCentered: true,
                    titleTextStyle: AppTextStyles.h4,
                  ),
                  locale: 'fr_FR',
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),///Crée un espace de 16 pixels à gauche et à droite du texte
                child: Text(///Évite que le texte touche les bords de l'écran
                  calendarProvider.getHijriDate(calendarProvider.selectedDay),/// La méthode convertit : "25/12/2024" → "13 Jumada al-Akhirah 1446"
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: AppColors.accent,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              if (selectedPrayers != null)///Vérifie si des horaires de prière existent pour le jour sélectionné
                Expanded(
                  child: ListView(///Crée une liste scrollable (défilable)
                    padding: const EdgeInsets.all(16),///espacement de 16 pixels
                    children: [///Liste de tous les widgets à afficher dans le ListView
                      Text(
                        'Horaires de prière',
                        style: AppTextStyles.h4,
                      ),
                      const SizedBox(height: 16),///Espace vertical de 16 pixels entre le titre et la liste
                      ...selectedPrayers.getAllPrayers().map((prayer) {///Transforme chaque prière en un widget PrayerTimeRow
                        return _PrayerTimeRow(
                          prayerName: _getPrayerNameInFrench(prayer.name),
                          time: prayer.time,
                          icon: _getPrayerIcon(prayer.name),
                          color: _getPrayerColor(prayer.name),
                        );
                      }).toList(),/// Convertit le résultat du map en List<Widget>
                    ],
                  ),
                )
              else
                Expanded(///Prend tout l'espace vertical disponible
                  child: Center(///Centre le contenu horizontalement et verticalement
                    child: Text(///Message affiché quand aucune donnée n'existe pour ce jour
                      'Aucune donnée disponible pour ce jour',
                      style: AppTextStyles.bodyLarge,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String _getPrayerNameInFrench(String name) {/// names of prayer in french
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

  IconData _getPrayerIcon(String name) {/// kol salat wel icon mta3ha
    switch (name.toLowerCase()) {
      case 'fajr':
        return Icons.wb_twilight;
      case 'sunrise':
        return Icons.wb_sunny;
      case 'dhuhr':
        return Icons.wb_sunny_outlined;
      case 'asr':
        return Icons.light_mode;
      case 'maghrib':
        return Icons.wb_twilight;
      case 'isha':
        return Icons.nightlight;
      default:
        return Icons.access_time;
    }
  }

  Color _getPrayerColor(String name) {///color
    switch (name.toLowerCase()) {
      case 'fajr':
        return AppColors.fajrColor;
      case 'dhuhr':
        return AppColors.dhuhrColor;
      case 'asr':
        return AppColors.asrColor;
      case 'maghrib':
        return AppColors.maghribColor;
      case 'isha':
        return AppColors.ishaColor;
      default:
        return AppColors.primary;
    }
  }
}

class _PrayerTimeRow extends StatelessWidget {/// horraire de priere dans l ecran d acceuil
  final String prayerName;
  final String time;
  final IconData icon;
  final Color color;

  const _PrayerTimeRow({
    required this.prayerName,
    required this.time,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {///appelée automatiquement par Flutter pour afficher le widget
    return Card(///Crée une carte avec ombre et coins arrondis
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(///Le contenu à l'intérieur de la carte
        padding: const EdgeInsets.all(16),///Ajoute un espace INTÉRIEUR de 16 pixels de tous les côtés
        child: Row(///Organise les éléments horizontalement (en ligne)
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                prayerName,
                style: AppTextStyles.bodyLarge,
              ),
            ),
            Text(
              time,
              style: AppTextStyles.h4.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
