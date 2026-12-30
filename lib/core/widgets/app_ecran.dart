import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_color.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typo.dart';
import 'panneau.dart';

/// Écran défilant : un panneau lagune en tête ([titre], [entete]), puis une
/// feuille arrondie avec le contenu ([enfants]). Tirer pour actualiser quand
/// [onActualiser] est fourni.
class AppEcran extends StatelessWidget {
  final String? titre;
  final String? sousTitre;
  final Widget? action;

  /// L'information principale de l'écran, sur le panneau, sous le titre.
  final List<Widget> entete;
  final List<Widget> enfants;
  final Future<void> Function()? onActualiser;

  const AppEcran({
    super.key,
    this.titre,
    this.sousTitre,
    this.action,
    this.entete = const [],
    required this.enfants,
    this.onActualiser,
  });

  /// Hauteur lagune derrière la liste : visible quand on tire vers le bas.
  static const double _fondHaut = 220;

  Widget _colonne(List<Widget> contenu) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: kLargeurMax),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: contenu),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final liste = ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      children: [
        Panneau(
          child: _colonne([
            if (titre != null) _Titre(titre: titre!, sousTitre: sousTitre, action: action),
            ...entete,
            const SizedBox(height: AppEspace.xl),
          ]),
        ),
        // Lagune derrière les coins arrondis, quelle que soit la hauteur de l'en-tête.
        ColoredBox(
          color: AppColor.lagune,
          child: Container(
            constraints: const BoxConstraints(minHeight: _fondHaut),
            padding: const EdgeInsets.only(top: AppEspace.m, bottom: 48),
            decoration: BoxDecoration(
              color: c.fond,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRayon.feuille)),
            ),
            // Les lignes appuyables ont besoin d'un Material pour leur retour.
            child: Material(type: MaterialType.transparency, child: _colonne(enfants)),
          ),
        ),
      ],
    );
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Column(
        children: [
          // Sous la barre d'état, toujours lagune, même après défilement.
          Container(height: MediaQuery.paddingOf(context).top, color: AppColor.lagune),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(child: ColoredBox(color: c.fond)),
                const Positioned(top: 0, left: 0, right: 0, height: _fondHaut, child: ColoredBox(color: AppColor.lagune)),
                MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: onActualiser == null
                      ? liste
                      : RefreshIndicator(onRefresh: onActualiser!, color: c.encre, backgroundColor: c.fond, child: liste),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Titre extends StatelessWidget {
  final String titre;
  final String? sousTitre;
  final Widget? action;
  const _Titre({required this.titre, this.sousTitre, this.action});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.m, AppEspace.m, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(titre,
                      style: AppTypo.style(taille: 28, graisse: FontWeight.w700, couleur: c.texte, interlettre: -0.7)),
                ),
                if (sousTitre != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(sousTitre!, style: AppTypo.style(taille: 15, couleur: c.texteMoyen, hauteur: 1.35)),
                  ),
              ],
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
