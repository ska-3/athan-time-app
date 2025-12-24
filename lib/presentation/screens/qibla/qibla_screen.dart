import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:math' as math;
import '../../providers/location_provider.dart';
import '../../providers/compass_provider.dart';
import '../../../core/theme/colors.dart';
import '../../../core/theme/text_styles.dart';

class QiblaScreen extends StatefulWidget {///construction qibla sccreen StatefulWidget widget de changer l état
  const QiblaScreen({Key? key}) : super(key: key);

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();///state qui va gérer les données de HomeScreen
}

class _QiblaScreenState extends State<QiblaScreen> {///Classe d'état privée qui gère toute la logique du qiblascreen
  @override
  void initState() {///S'exécute UNE SEULE FOIS quand l'écran est créé
    super.initState();///Appelle d'abord le initState de la classe parente
    _initializeCompass();///debut qibla
  }

  Future<void> _initializeCompass() async {
    final compassProvider = context.read<CompassProvider>();
    await compassProvider.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Direction de la Qibla'),
        centerTitle: true,
      ),
      body: Consumer2<LocationProvider, CompassProvider>( /// consumer 2 contient location provider compasss
        builder: (context, locationProvider, compassProvider, child) {/// build contient location et compass
          if (locationProvider.currentLocation == null) {///when location vide
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(///icon location off
                    Icons.location_off,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(///text location non disponible
                    'Localisation non disponible',
                    style: AppTextStyles.h4,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Veuillez activer votre GPS',
                    style: AppTextStyles.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {///reessayer de charger location
                      locationProvider.getCurrentLocation();
                    },
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            );
          }

          if (!compassProvider.isAvailable) {///boussole non disponible
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(///icon boussole non disponible
                    Icons.explore_off,
                    size: 64,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Boussole non disponible',
                    style: AppTextStyles.h4,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Votre appareil ne supporte pas\nla boussole magnétique',
                    style: AppTextStyles.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          final qiblaDirection = locationProvider.getQiblaDirection();
          final qiblaAngle = compassProvider.getQiblaAngle(qiblaDirection);
          final isAligned = qiblaAngle.abs() < 5;

          return SingleChildScrollView(///Widget qui rend le contenu scrollable
            child: Column(
              children: [
                const SizedBox(height: 32),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(///icon location
                            Icons.location_on,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  locationProvider.currentLocation!.city,///city where u are right now
                                  style: AppTextStyles.h4,
                                ),
                                Text(
                                  '${locationProvider.currentLocation!.latitude.toStringAsFixed(4)}, ${locationProvider.currentLocation!.longitude.toStringAsFixed(4)}',///hedhom under location mtaak yhothom
                                  style: AppTextStyles.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                SizedBox(///box de location
                  height: 300,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 280,
                        height: 280,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withOpacity(0.1),
                        ),
                      ),

                      Transform.rotate(/// circle de Qibla
                        angle: (compassProvider.currentHeading * (math.pi / 180) * -1),
                        child: Container(
                          width: 260,
                          height: 260,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.primary,
                              width: 3,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                top: 8,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: Text(
                                    'N',
                                    style: AppTextStyles.h3.copyWith(
                                      color: AppColors.error,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 8,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: Text(
                                    'S',
                                    style: AppTextStyles.h4.copyWith(
                                      color: AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 8,
                                top: 0,
                                bottom: 0,
                                child: Center(
                                  child: Text(
                                    'E',
                                    style: AppTextStyles.h4.copyWith(
                                      color: AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 8,
                                top: 0,
                                bottom: 0,
                                child: Center(
                                  child: Text(
                                    'W',
                                    style: AppTextStyles.h4.copyWith(
                                      color: AppColors.textSecondaryLight,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      Transform.rotate(
                        angle: (qiblaDirection * (math.pi / 180)),
                        child: Icon(
                          Icons.navigation,
                          size: 80,
                          color: isAligned ? AppColors.success : AppColors.accent,
                        ),
                      ),

                      Container( ///sandou9 li f wost boussla
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.home,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Card(
                    color: isAligned ? AppColors.success.withOpacity(0.1) : null,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          if (isAligned)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle,
                                  color: AppColors.success,
                                  size: 32,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Aligné avec la Qibla',
                                  style: AppTextStyles.h4.copyWith(
                                    color: AppColors.success,
                                  ),
                                ),
                              ],
                            )
                          else
                            Column(
                              children: [
                                Text(///box eli tahet l boussla
                                  'Direction de la Qibla',
                                  style: AppTextStyles.bodyLarge,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  '${qiblaDirection.toStringAsFixed(1)}°',
                                  style: AppTextStyles.h2.copyWith(
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                          const SizedBox(height: 16),
                          Text(///box eli tahet distance del Qibla
                            'Distance vers La Mecque',
                            style: AppTextStyles.bodyMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_calculateDistanceToMecca(locationProvider.currentLocation!.latitude, locationProvider.currentLocation!.longitude).toStringAsFixed(0)} km', ///distance kifeh nehsboha
                            style: AppTextStyles.h4.copyWith(
                              color: AppColors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Card(
                    color: AppColors.info.withOpacity(0.1),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(///hedhi eli tahet l box li fih distance de la qibla mtaa icon outline
                            Icons.info_outline,
                            color: AppColors.info,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Tenez votre téléphone à plat et tournez-vous jusqu\'à ce que la flèche pointe vers le haut',
                              style: AppTextStyles.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  double _calculateDistanceToMecca(double lat, double lng) {/// intialisation des variables
    const kaabaLat = 21.4225;
    const kaabaLng = 39.8262;

    const earthRadius = 6371;
///les formules
    final dLat = _toRadians(kaabaLat - lat);
    final dLng = _toRadians(kaabaLng - lng);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_toRadians(lat)) * math.cos(_toRadians(kaabaLat)) *
            math.sin(dLng / 2) * math.sin(dLng / 2);

    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));

    return earthRadius * c;
  }

  double _toRadians(double degrees) {
    return degrees * math.pi / 180;
  }
}
