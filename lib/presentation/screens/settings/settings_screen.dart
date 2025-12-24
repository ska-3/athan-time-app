import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/notification_provider.dart';
import '../../providers/prayer_provider.dart';
import '../../providers/location_provider.dart';
import '../../widgets/settings_tile.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/text_styles.dart';

class SettingsScreen extends StatelessWidget {/// Déclaration de la classe SettingsScreen  statefullwidget widget de changer l'etat
  const SettingsScreen({Key? key}) : super(key: key);///Constructeur de SettingScreen

  @override
  Widget build(BuildContext context) {///build de text parametre en haut de l interface setting
    return Scaffold(  ///scaffold est un modèle de page qui vous donne automatiquement les zones principales où placer votre contenu
      appBar: AppBar(/// text parametre en haut de l interface
        title: const Text('Paramètres'),
        centerTitle: true,
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          SettingsSection(///first title in setting 'apparence'
            title: 'Apparence',
            children: [
              Consumer<ThemeProvider>(
                builder: (context, themeProvider, child) {
                  return SettingsTile(/// apparence contient théme mode sembre ou mode clair
                    icon: themeProvider.isDarkMode ? Icons.dark_mode : Icons.light_mode,
                    title: 'Thème',
                    subtitle: themeProvider.isDarkMode ? 'Mode sombre' : 'Mode clair',
                    trailing: Switch(/// switch from mode clair vers mode sombre
                      value: themeProvider.isDarkMode,
                      onChanged: (value) {
                        themeProvider.setTheme(value);
                      },
                    ),
                  );
                },
              ),
            ],
          ),

          SettingsSection(///section horaire de priere en bas de apparence
            title: 'Horaires de prière',
            children: [
              Consumer<SettingsProvider>(
                builder: (context, settingsProvider, child) {///build l awel haja f section horaire de priere
                  return SettingsTile(/// methode de calcul
                    icon: Icons.calculate,///icon de methode de calcul
                    title: 'Méthode de calcul',
                    subtitle: settingsProvider.settings.getMethodName(),
                    trailing: const Icon(Icons.chevron_right),/// flache sghir eli yhezna lel diffenrent methode de calcul
                    onTap: () {///when u click in that flache
                      _showCalculationMethodDialog(context, settingsProvider);///showing for users all calculation methode
                    },
                  );
                },
              ),
              Consumer<SettingsProvider>(///cosumer setting provider
                builder: (context, settingsProvider, child) {///build for format 24 heures
                  return SettingsTile(
                    icon: Icons.schedule,///icon mtaa mongala
                    title: 'Format 24 heures',
                    subtitle: settingsProvider.settings.use24HourFormat
                        ? 'Activé'///reste 24hour format
                        : 'Désactivé',///changer become with a.m and p.m 12hour format
                    trailing: Switch(///barre d'activation et desactivation de format 24heures
                      value: settingsProvider.settings.use24HourFormat,
                      onChanged: (value) {/// when we desactived
                        settingsProvider.toggle24HourFormat(value);///change le format d'affichage des heures entre 12h
                      },
                    ),
                  );
                },
              ),
            ],
          ),

          SettingsSection(/// section notification
            title: 'Notifications',
            children: [/// chniya feha section notification
              Consumer<NotificationProvider>(///consumer notificaton provider
                builder: (context, notificationProvider, child) {///build mtaa awel haja f section notification
                  return SettingsTile(
                    icon: Icons.notifications,
                    title: 'Activer les notifications',
                    subtitle: notificationProvider.settings.notificationsEnabled
                        ? 'Activé'///receive notif
                        : 'Désactivé',///without notif
                    trailing: Switch(///how to changed from active to desactive
                      value: notificationProvider.settings.notificationsEnabled,///when the notif is active
                      onChanged: (value) {///click pour desactiver
                        notificationProvider.toggleNotifications(value);/// notif devient desactiver
                      },
                    ),
                  );
                },
              ),
              Consumer<NotificationProvider>(///notification for all prayer
                builder: (context, notificationProvider, child) {///build de 2éme chose dans le section notification
                  if (!notificationProvider.settings.notificationsEnabled) {
                    return const SizedBox.shrink();/// widget invisible qui ne prend aucun espace à l'écran
                  }

                  return Column(
                    children: [/// on va mettre tout les horaires de priéres avec ses icons
                      SettingsTile(
                        icon: Icons.wb_twilight,
                        title: 'Fajr',
                        trailing: Switch(///changer notif de active vers desactiver
                          value: notificationProvider.settings.fajrEnabled,///when notif active
                          onChanged: (value) {///changer notif
                            final newSettings = notificationProvider.settings.copyWith(
                              fajrEnabled: value,
                            );
                            notificationProvider.updateSettings(newSettings);///notif provider bch tetbadel ki naamlo desactiver lel priére de Fajr
                          },
                        ),
                      ),
                      SettingsTile(/// pour priére Dhuhr meme principe que Fajr
                        icon: Icons.wb_sunny_outlined,
                        title: 'Dhuhr',
                        trailing: Switch(
                          value: notificationProvider.settings.dhuhrEnabled,
                          onChanged: (value) {
                            final newSettings = notificationProvider.settings.copyWith(
                              dhuhrEnabled: value,
                            );
                            notificationProvider.updateSettings(newSettings);///bech yetbadl notif provider zeda ki nhoto desactiver lel priére Dhuhr
                          },
                        ),
                      ),
                      SettingsTile(///priére de Asr et meme principe de les priéres precedents
                        icon: Icons.light_mode,
                        title: 'Asr',
                        trailing: Switch(
                          value: notificationProvider.settings.asrEnabled,
                          onChanged: (value) {
                            final newSettings = notificationProvider.settings.copyWith(
                              asrEnabled: value,
                            );
                            notificationProvider.updateSettings(newSettings);
                          },
                        ),
                      ),
                      SettingsTile(
                        icon: Icons.wb_twilight,
                        title: 'Maghrib',
                        trailing: Switch(
                          value: notificationProvider.settings.maghribEnabled,
                          onChanged: (value) {
                            final newSettings = notificationProvider.settings.copyWith(
                              maghribEnabled: value,
                            );
                            notificationProvider.updateSettings(newSettings);
                          },
                        ),
                      ),
                      SettingsTile(
                        icon: Icons.nightlight,
                        title: 'Isha',
                        trailing: Switch(
                          value: notificationProvider.settings.ishaEnabled,
                          onChanged: (value) {
                            final newSettings = notificationProvider.settings.copyWith(
                              ishaEnabled: value,
                            );
                            notificationProvider.updateSettings(newSettings);
                          },
                        ),
                      ),
                      SettingsTile(/// text de rappels avnt la priére
                        icon: Icons.alarm,/// icon comme alarme
                        title: 'Rappels avant la prière',
                        subtitle: notificationProvider.settings.reminderEnabled///notif tfakroou apres l priére
                            ? '${notificationProvider.settings.reminderMinutes} minutes avant'
                            : 'Désactivé',
                        trailing: Switch(///bech nbadloha desactiver ken ma nhebouch tkon mawjouda notif heki
                          value: notificationProvider.settings.reminderEnabled,
                          onChanged: (value) {///when we changed it to desactiver
                            final newSettings = notificationProvider.settings.copyWith(
                              reminderEnabled: value,
                            );
                            notificationProvider.updateSettings(newSettings);///notification provider changed when we dasactivated this
                          },
                        ),
                      ),
                      if (notificationProvider.settings.reminderEnabled)
                        SettingsTile(/// l utilisateur va choisir combien des minutes d avance il veut
                          icon: Icons.timer,
                          title: 'Minutes d\'avance',
                          subtitle: '${notificationProvider.settings.reminderMinutes} minutes',
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () {/// waket nenzlo aal flache li kode minutes d'avance bech yaatina les minutes lkol
                            _showReminderMinutesDialog(context, notificationProvider);/// showing all times pour les minutes d'avance
                          },
                        ),
                    ],
                  );
                },
              ),
            ],
          ),

          SettingsSection(/// section localisation
            title: 'Localisation',
            children: [///lhajet li fel localisation
              Consumer<LocationProvider>(
                builder: (context, locationProvider, child) {///builder position actuelle
                  return SettingsTile(
                    icon: Icons.location_on,
                    title: 'Position actuelle',
                    subtitle: locationProvider.currentLocation?.address ?? 'Non définie', ///meloul tkon mech mawjouda
                    trailing: IconButton(///icon mtaa refresh li kodem position actuelle
                      icon: const Icon(Icons.refresh),
                      onPressed: () async {/// on click in it
                        await locationProvider.getCurrentLocation();///collecte localisation d'utilisateur dans ce moment là
                        if (context.mounted) {///une vérification de sécurité qui vérifie si un widget existe toujours avant de l'utiliser après une opération asynchrone
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Localisation mise à jour'),
                              duration: Duration(seconds: 2),///tabka 2secondes taaml fl mise à jour de location
                            ),
                          );
                        }
                      },
                    ),
                  );
                },
              ),
            ],
          ),

          SettingsSection(/// last section à propos
            title: 'À propos',
            children: [///chniya fiha section à propos
              SettingsTile(///first version de l app
                icon: Icons.info,
                title: 'Version de l\'application',
                subtitle: '1.0.0',
              ),
              SettingsTile(///second source de donnnées
                icon: Icons.api,
                title: 'Source des données',
                subtitle: 'Aladhan API',
                onTap: () {
                  _showAboutDialog(context);
                },
              ),
              SettingsTile(/// last one partager l app
                icon: Icons.share,
                title: 'Partager l\'application',
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Fonctionnalité à venir'),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  void _showCalculationMethodDialog(BuildContext context, SettingsProvider provider) {/// les noms de tous les methodes de calculs avec ses 'id'
    final methods = [
      {'id': 2, 'name': 'Islamic Society of North America (ISNA)'},
      {'id': 3, 'name': 'Muslim World League (MWL)'},
      {'id': 4, 'name': 'Umm al-Qura, Makkah'},
      {'id': 5, 'name': 'Egyptian General Authority'},
      {'id': 12, 'name': 'Union des Organisations Islamiques de France'},
      {'id': 13, 'name': 'Diyanet İşleri, Turkey'},
    ];

    showDialog(/// les listes de methodes de calcul ki nenzlou aal flache bch yodhhrolna
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Méthode de calcul'),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: methods.length,
              itemBuilder: (context, index) {
                final method = methods[index];

                return RadioListTile<int>(/// bech yaatik liste lkol de methode de calcul sous forme de radio liste
                  title: Text(
                    method['name'] as String,
                    style: AppTextStyles.bodyMedium,
                  ),
                  value: method['id'] as int,/// id de les methodes de calcul comme isna avait l id =2
                  groupValue: provider.settings.calculationMethod,
                  onChanged: (value) async {
                    if (value != null) {
                      await provider.setCalculationMethod(value);

                      if (context.mounted) {
                        final locationProvider = context.read<LocationProvider>();
                        final prayerProvider = context.read<PrayerProvider>();

                        if (locationProvider.currentLocation != null) {
                          await prayerProvider.loadPrayerTimes(
                            locationProvider.currentLocation!,
                          );
                        }

                        Navigator.pop(context);/// returne dans les interfaces

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Méthode de calcul mise à jour'),
                            duration: Duration(seconds: 2),///kif nbadel methode de callcul yaaml comme une mise à jour de 2 secondes
                          ),
                        );
                      }
                    }
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(/// button anuller ki permet de retourner despuis lees radios listes de methode de calcul vers l inteface parametre
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
          ],
        );
      },
    );
  }

  void _showReminderMinutesDialog(BuildContext context, NotificationProvider provider) {/// les minutes de champ minutes d avance
    final options = [5, 10, 15, 20, 30];

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Minutes d\'avance'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: options.map((minutes) {
              return RadioListTile<int>(///radio liste pour minutes d avnace
                title: Text('$minutes minutes'),
                value: minutes,
                groupValue: provider.settings.reminderMinutes,
                onChanged: (value) {
                  if (value != null) {///if value not null
                    final newSettings = provider.settings.copyWith(
                      reminderMinutes: value,///show for munites d'avance
                    );
                    provider.updateSettings(newSettings);
                    Navigator.pop(context);/// after selected des minnutes d avance yarjaa lel interface setting
                  }
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(/// button annuler pour retouner vers l interface setting
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
          ],
        );
      },
    );
  }

  void _showAboutDialog(BuildContext context) {///build de à propos
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('À propos d\'Athan Time'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [/// ki nenzlu ala  à propos d athan time
              Text(/// first text athan time h3
                'Athan Time',
                style: AppTextStyles.h3,
              ),
              const SizedBox(height: 8),
              Text(
                'Version 1.0.0',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 16),
              Text(
                'Application des horaires de prière musulmans avec boussole Qibla et calendrier islamique.',
                style: AppTextStyles.bodyMedium,
              ),
              const SizedBox(height: 16),
              Text(
                'Données fournies par:',
                style: AppTextStyles.bodyLarge.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Aladhan API (https://aladhan.com)',
                style: AppTextStyles.bodySmall,
              ),
            ],
          ),
          actions: [
            TextButton(/// button fermer bch yarjaana lel setting screen
              onPressed: () => Navigator.pop(context),
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }
}
