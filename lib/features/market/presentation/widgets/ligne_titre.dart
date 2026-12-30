import 'package:flutter/material.dart';

import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_typo.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_section.dart';
import '../../../../core/widgets/indicateurs.dart';
import '../../domain/entities/cote.dart';

/// Un titre de la cote : code, nom, [detail] dessous, cours et variation.
class LigneTitre extends StatelessWidget {
  final TitreCote titre;
  final Widget? detail;

  /// Mini-courbe des derniers cours.
  final Widget? courbe;
  final bool favori;
  final bool derniere;
  final VoidCallback? onTap;

  const LigneTitre({super.key, required this.titre, this.detail, this.courbe, this.favori = false, this.derniere = false, this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return AppLigne(
      derniere: derniere,
      onTap: onTap,
      enfants: [
        MonogrammeTitre(titre.nom, code: titre.code),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                if (favori) ...[
                  Icon(Icons.star_rounded, size: 16, color: c.prudence, semanticLabel: 'Favori'),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(titre.nom,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypo.style(taille: 16, graisse: FontWeight.w600, couleur: c.texte)),
                ),
              ]),
              const SizedBox(height: 3),
              detail ??
                  Text(
                      switch (titre.volume) {
                        null => 'Volume inconnu',
                        0 => 'Aucun échange',
                        final v => '${Format.nombre(v)} titres échangés',
                      },
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypo.style(taille: 13, couleur: c.texteMoyen, tabulaire: true)),
            ],
          ),
        ),
        ?courbe,
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(Format.nombre(titre.cours),
                style: AppTypo.style(taille: 16, graisse: FontWeight.w600, couleur: c.texte, tabulaire: true)),
            const SizedBox(height: 3),
            ChangePill(valeur: titre.variation),
          ],
        ),
      ],
    );
  }
}

/// Champ de recherche d'un titre.
class RechercheTitre extends StatelessWidget {
  final ValueChanged<String> onChanged;
  final bool autofocus;
  const RechercheTitre({super.key, required this.onChanged, this.autofocus = false});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return TextField(
      onChanged: onChanged,
      autofocus: autofocus,
      autocorrect: false,
      textInputAction: TextInputAction.search,
      style: AppTypo.style(taille: 16, couleur: c.texte),
      decoration: InputDecoration(
        hintText: 'Chercher un titre',
        hintStyle: AppTypo.style(taille: 16, couleur: c.texteMoyen),
        prefixIcon: Icon(Icons.search_rounded, size: 22, color: c.texteMoyen),
        filled: true,
        fillColor: c.champ,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 13),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
      ),
    );
  }
}
