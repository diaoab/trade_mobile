import 'package:flutter/material.dart';

import '../constants/signaux.dart';
import '../theme/app_color.dart';
import '../theme/app_typo.dart';

/// Échelle 0-100 en trois zones (Vente, Conserver, Achat) aux seuils du
/// moteur, avec un repère au score. La zone du signal est pleine.
class JaugeScore extends StatelessWidget {
  final double score;
  final Signal? signal;
  const JaugeScore({super.key, required this.score, required this.signal});

  static const _zones = [
    (Signal.vente, kSeuilConserver),
    (Signal.conserver, kSeuilAchat - kSeuilConserver),
    (Signal.achat, 100 - kSeuilAchat),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Column(
      children: [
        LayoutBuilder(
          builder: (context, k) => SizedBox(
            height: 26,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Row(
                  children: [
                    for (final (zone, etendue) in _zones)
                      Expanded(
                        flex: etendue.round(),
                        child: Container(
                          height: 12,
                          margin: EdgeInsets.only(left: zone == Signal.vente ? 0 : 3),
                          decoration: BoxDecoration(
                            color: zone.couleur(c).withValues(alpha: zone == signal ? 1 : 0.2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                  ],
                ),
                Positioned(
                  left: (k.maxWidth * score.clamp(0, 100) / 100 - 4).clamp(0, k.maxWidth - 8),
                  child: Container(
                    width: 8,
                    height: 26,
                    decoration: BoxDecoration(
                      color: c.texte,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: c.fond, width: 2),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            for (final (zone, etendue) in _zones)
              Expanded(
                flex: etendue.round(),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(zone.libelle,
                      style: AppTypo.style(
                          taille: 13,
                          graisse: zone == signal ? FontWeight.w700 : FontWeight.w500,
                          couleur: zone == signal ? zone.couleur(c) : c.texteFaible)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
