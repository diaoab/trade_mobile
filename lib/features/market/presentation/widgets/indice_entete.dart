import 'package:flutter/material.dart';

import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_typo.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/panneau.dart';
import '../../domain/entities/cote.dart';

/// Indice général de la BRVM et nombre de titres en hausse, en baisse et
/// inchangés, sur le panneau de tête.
class IndiceEntete extends StatelessWidget {
  final Cote cote;
  const IndiceEntete({super.key, required this.cote});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final indice = cote.composite;
    final hausses = cote.hausses.length, baisses = cote.baisses.length;
    final inchanges = cote.titres.length - hausses - baisses;
    TextSpan compte(int n, String libelle, Color couleur) => TextSpan(children: [
          TextSpan(text: '$n', style: AppTypo.style(taille: 15, graisse: FontWeight.w700, couleur: couleur)),
          TextSpan(text: ' $libelle'),
        ]);
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.l, AppEspace.gouttiere, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (indice != null) ...[
            Text('Indice ${indice.nom}', style: AppTypo.style(taille: 15, couleur: c.texteMoyen)),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Flexible(child: GrandMontant(Format.nombre(indice.valeur, decimales: 2), unite: null)),
                const SizedBox(width: AppEspace.m),
                Text(Format.pourcentage(indice.variation),
                    style: AppTypo.style(
                        taille: 18, graisse: FontWeight.w700, couleur: c.variation(indice.variation), tabulaire: true)),
              ],
            ),
          ],
          Text.rich(
            TextSpan(children: [
              compte(hausses, 'en hausse  ', c.hausse),
              compte(baisses, 'en baisse  ', c.baisse),
              compte(inchanges, inchanges > 1 ? 'inchangés' : 'inchangé', c.texte),
            ]),
            style: AppTypo.style(taille: 15, couleur: c.texteMoyen, tabulaire: true),
          ),
        ],
      ),
    );
  }
}
