import 'package:flutter/material.dart';

import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_typo.dart';
import '../../../../core/utils/format.dart';
import '../../domain/entities/portfolio.dart';

/// Répartition par titre, sur le panneau de tête. Ni vert ni rouge : ces
/// couleurs restent réservées aux gains et pertes.
class Allocation extends StatelessWidget {
  final Portfolio portfolio;
  const Allocation({super.key, required this.portfolio});

  static const _nuances = [Color(0xFF8FE0DA), Color(0xFFD3B8FA), Color(0xFF9CCBFA), Color(0xFFF3D9A4), Color(0xFF4FA3AB), Color(0xFFE6EFEF)];

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final total = portfolio.totaux.valeur == 0 ? 1 : portfolio.totaux.valeur;
    final parts = [
      for (final (i, p) in portfolio.positions.where((p) => p.valorisation != null).indexed)
        (p.nom, p.valorisation!.valeur / total, _nuances[i % _nuances.length]),
    ];
    if (parts.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, 20, AppEspace.gouttiere, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: SizedBox(
              height: 10,
              child: Row(children: [
                for (final (_, part, couleur) in parts)
                  Expanded(
                    flex: (part * 1000).round().clamp(1, 1000),
                    child: Container(margin: const EdgeInsets.only(right: 2), color: couleur),
                  ),
              ]),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              for (final (nom, part, couleur) in parts)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 8, height: 8, decoration: BoxDecoration(color: couleur, borderRadius: BorderRadius.circular(2))),
                  const SizedBox(width: 6),
                  Text('$nom ${Format.nombre(part * 100)} %',
                      style: AppTypo.style(taille: 14, couleur: c.texteMoyen, tabulaire: true)),
                ]),
            ],
          ),
        ],
      ),
    );
  }
}
