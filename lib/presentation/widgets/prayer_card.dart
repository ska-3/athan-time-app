import 'package:flutter/material.dart';
import '../../data/models/prayer_times.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';

class PrayerCard extends StatelessWidget {/// Déclaration de la classe PrayerCard  statefullwidget widget de changer l'etat
  final Prayer prayer;
  final bool isNext;
  final bool isPassed;

  const PrayerCard({
    Key? key,
    required this.prayer,
    this.isNext = false,
    this.isPassed = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {/// build box horaires de priéres
    final color = _getPrayerColor(prayer.name);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: isNext
            ? Border.all(color: color, width: 2)
            : null,
        boxShadow: isNext
            ? [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ]
            : null,
      ),
      child: Card(
        elevation: isNext ? 4 : 1,
        margin: EdgeInsets.zero,
        child: Opacity(
          opacity: isPassed ? 0.6 : 1.0,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                // Icône
                Container(/// box de chacuun de priére
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getPrayerIcon(prayer.name),
                    color: color,
                    size: 28,
                  ),
                ),

                const SizedBox(width: 16),

                // Nom de la prière
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(/// bech yakho esm kol priére
                        _getPrayerNameInFrench(prayer.name),
                        style: AppTextStyles.h4.copyWith(
                          decoration: isPassed ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (isNext)/// if priére is next on va voir un petit text au dessus de nom de priére procheine priére
                        Text(
                          'Prochaine prière',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: color,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),

                // Heure
                Text(/// if priére is passed bech nchatbou aleha
                  prayer.time,
                  style: AppTextStyles.h3.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                    decoration: isPassed ? TextDecoration.lineThrough : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getPrayerColor(String name) {
    switch (name.toLowerCase()) {///chacun de priére avec son coleur
      case 'fajr':
        return AppColors.fajrColor;
      case 'sunrise':
        return AppColors.primary;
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

  IconData _getPrayerIcon(String name) {
    switch (name.toLowerCase()) {///chaque priére avec son icon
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

  String _getPrayerNameInFrench(String name) {
    switch (name.toLowerCase()) {///every priére et son nom en français juste une traduction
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
}
