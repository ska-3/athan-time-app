import 'package:flutter/material.dart';
import '../../core/theme/colors.dart';
import '../../core/theme/text_styles.dart';

class CountdownTimer extends StatelessWidget {/// Déclaration de la classe CountdownTimer  statefullwidget widget de changer l'etat
  final Duration duration;
  final String prayerName;

  const CountdownTimer({
    Key? key,
    required this.duration,
    required this.prayerName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {/// box blue dans homescreen
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    return Container(///box mtaaha styles
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.primary.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(/// first texte dans le box
            'Temps restant jusqu\'à $prayerName',
            style: AppTextStyles.bodyLarge.copyWith(
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Row(/// tahet temps restant les 3 labels
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [/// li mwjoudin fl box
              _TimeUnit(
                value: hours,
                label: 'Heures',
              ),
              Text(
                ':',
                style: AppTextStyles.h1.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _TimeUnit(
                value: minutes,
                label: 'Minutes',
              ),
              Text(
                ':',
                style: AppTextStyles.h1.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _TimeUnit(
                value: seconds,
                label: 'Secondes',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeUnit extends StatelessWidget {/// Déclaration de la classe _TimeUnit  statefullwidget widget de changer l'etat
  final int value;
  final String label;

  const _TimeUnit({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {///build de box de temps restant
    return Column(
      children: [///li mwjoudin fl box
        Container(///mtaa lwaket l heures et minutes et seconde
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            value.toString().padLeft(2, '0'),
            style: AppTextStyles.h1.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 32,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: AppTextStyles.bodySmall.copyWith(
            color: Colors.white.withOpacity(0.9),
          ),
        ),
      ],
    );
  }
}
