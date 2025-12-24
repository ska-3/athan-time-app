import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';  // ✅ AJOUTER
import 'presentation/providers/prayer_provider.dart';//gestion d etat
import 'presentation/providers/location_provider.dart';
import 'presentation/providers/theme_provider.dart';
import 'presentation/providers/notification_provider.dart';
import 'presentation/providers/compass_provider.dart';
import 'presentation/providers/calendar_provider.dart';
import 'presentation/providers/settings_provider.dart';
import 'presentation/screens/home/home_screen.dart';
import 'core/theme/app_theme.dart';
///main dart est le point d'entrée de toute l'application Athan Time  C'est le premier fichier qui s'exécute quand vous lancez l'application.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ CORRECTION: Initialiser les locales pour intl
  await initializeDateFormatting('fr_FR', null);
  await initializeDateFormatting('ar', null);
  await initializeDateFormatting('en_US', null);

  runApp(const AthanTimeApp());
}

class AthanTimeApp extends StatelessWidget {/// La structure de l'app ne change pas, seules les données internes changent
  const AthanTimeApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [/// bech naamlo unisialisation l kol haja fl interface
        ChangeNotifierProvider(create: (_) => ThemeProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => LocationProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => PrayerProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()..initialize()),
        ChangeNotifierProvider(create: (_) => CompassProvider()),
        ChangeNotifierProvider(create: (_) => CalendarProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()..initialize()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(/// title dans l homescreen
            title: 'Athan Time',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}