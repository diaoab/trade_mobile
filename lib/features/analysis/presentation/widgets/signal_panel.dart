import 'package:flutter/material.dart';

import '../../../../core/constants/signaux.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_typo.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_section.dart';
import '../../../../core/widgets/jauge_score.dart';
import '../../../market/domain/entities/market_entry.dart';
import '../../domain/entities/analysis.dart';

/// Signal : décision, score, échelle 0-100 aux seuils du moteur, sous-scores.
class SignalPanel extends StatelessWidget {
  final ResultatDecision resultat;
  const SignalPanel({super.key, required this.resultat});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final signal = Signal.depuis(resultat.decision);
    final couleur = signal?.couleur(c) ?? c.texteFaible;
    final mesures = [
      ('Confiance', '${Format.nombre(resultat.confiance)} %'),
      ('Technique', Format.nombre(resultat.scoreTechnique)),
      ('Risque', Format.nombre(resultat.scoreRisque)),
    ];

    return AppSection(
      titre: 'Signal du moteur',
      enfants: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppEspace.gouttiere),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(signal?.libelle ?? '—',
                        style: AppTypo.style(taille: 40, graisse: FontWeight.w700, couleur: couleur, interlettre: -1.2)),
                  ),
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(text: Format.nombre(resultat.score)),
                      TextSpan(text: ' /100', style: AppTypo.style(taille: 15, graisse: FontWeight.w500, couleur: c.texteMoyen)),
                    ]),
                    style: AppTypo.style(taille: 28, graisse: FontWeight.w700, couleur: c.texte, interlettre: -0.6, tabulaire: true),
                  ),
                ],
              ),
              const SizedBox(height: AppEspace.m),
              JaugeScore(score: resultat.score.toDouble(), signal: signal),
              if (resultat.scoreSeance != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppEspace.l),
                  child: Text(_explicationLissage(resultat), style: AppTypo.style(taille: 14, couleur: c.texteMoyen, hauteur: 1.45)),
                ),
              const SizedBox(height: AppEspace.xl),
              Row(
                children: [
                  for (final (libelle, valeur) in mesures)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(valeur, style: AppTypo.style(taille: 21, graisse: FontWeight.w700, couleur: c.texte, tabulaire: true)),
                          const SizedBox(height: 2),
                          Text(libelle, style: AppTypo.style(taille: 14, couleur: c.texteMoyen)),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Remplace le signal quand il manque des cours récents.
class CarteHistoriqueIncomplet extends StatelessWidget {
  final HistoriqueIncomplet trou;
  const CarteHistoriqueIncomplet({super.key, required this.trou});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Container(
      margin: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.l, AppEspace.gouttiere, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(kHistoriqueIncomplet, style: AppTypo.style(taille: 22, graisse: FontWeight.w700, couleur: c.texte, interlettre: -0.4)),
          const SizedBox(height: AppEspace.s),
          Text(
            'Il manque les cours entre le ${Format.date(trou.depuis)} et le ${Format.date(trou.jusqua)}. '
            'Le signal reviendra quand l’historique sera complété.',
            style: AppTypo.style(taille: 15, couleur: c.texteMoyen, hauteur: 1.4),
          ),
        ],
      ),
    );
  }
}

/// Le signal repose sur le score lissé : un écart d'une seule séance ne le
/// fait pas basculer. Explique l'écart avec le score brut du jour.
String _explicationLissage(ResultatDecision r) {
  final duJour = Format.nombre(r.scoreSeance);
  final signalDuJour = Signal.depuis(r.decisionSeance);
  final base = 'Score lissé sur les dernières séances (séance du jour : $duJour/100).';
  if (signalDuJour == null || r.decisionSeance == r.decision) return base;
  return '$base À elle seule, la séance indiquerait « ${signalDuJour.libelle} » : '
      'le signal attend que la tendance se confirme avant de changer.';
}
