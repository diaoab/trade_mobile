import 'package:flutter/material.dart';

import '../theme/app_color.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typo.dart';

/// Bloc titré d'un écran : grand titre, action à droite, et contenu posé
/// directement sur la feuille. C'est le blanc qui sépare, pas un cadre.
class AppSection extends StatelessWidget {
  final String? titre;
  final Widget? action;
  final List<Widget> enfants;

  const AppSection({super.key, this.titre, this.action, required this.enfants});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final entete = titre != null || action != null;
    return Padding(
      padding: EdgeInsets.only(top: entete ? AppEspace.xxl : AppEspace.s),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (entete)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, 0, AppEspace.gouttiere, AppEspace.s),
              child: Row(
                children: [
                  if (titre != null)
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(titre!,
                            style: AppTypo.style(taille: 21, graisse: FontWeight.w700, couleur: c.texte, interlettre: -0.4)),
                      ),
                    ),
                  ?action,
                ],
              ),
            ),
          ...enfants,
        ],
      ),
    );
  }
}

/// Filet de séparation, décalé de la gouttière comme les listes iOS.
class AppFilet extends StatelessWidget {
  final double retrait;
  const AppFilet({super.key, this.retrait = AppEspace.gouttiere});

  @override
  Widget build(BuildContext context) =>
      Container(height: 0.5, margin: EdgeInsets.only(left: retrait), color: context.couleurs.separateur);
}

/// Ligne de liste : contenu en rangée, appui facultatif, filet dessous.
class AppLigne extends StatelessWidget {
  final List<Widget> enfants;
  final VoidCallback? onTap;
  final bool derniere;

  const AppLigne({super.key, required this.enfants, this.onTap, this.derniere = false});

  @override
  Widget build(BuildContext context) {
    final contenu = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppEspace.gouttiere, vertical: 14),
      child: Row(children: _espaces(enfants)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (onTap == null)
          contenu
        else
          InkWell(onTap: onTap, highlightColor: context.couleurs.champ, splashColor: Colors.transparent, child: contenu),
        if (!derniere) const AppFilet(),
      ],
    );
  }

  static List<Widget> _espaces(List<Widget> enfants) => [
        for (var i = 0; i < enfants.length; i++) ...[if (i > 0) const SizedBox(width: AppEspace.m), enfants[i]],
      ];
}
