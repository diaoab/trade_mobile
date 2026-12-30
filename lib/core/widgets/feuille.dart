import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../theme/app_color.dart';
import '../theme/app_dimensions.dart';
import '../theme/app_typo.dart';
import 'app_bouton.dart';

/// Ouvre [builder] en feuille modale, au-dessus du clavier.
Future<T?> ouvrirFeuille<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: context.couleurs.fond,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRayon.feuille))),
      builder: builder,
    );

/// Titre d'une feuille, avec « Annuler » ou « Fermer ».
class TitreFeuille extends StatelessWidget {
  final String titre;
  final String fermer;
  const TitreFeuille(this.titre, {super.key, this.fermer = 'Annuler'});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.xl, AppEspace.gouttiere, AppEspace.l),
      child: Row(children: [
        Expanded(
          child: Text(titre, style: AppTypo.style(taille: 22, graisse: FontWeight.w700, couleur: c.texte, interlettre: -0.5)),
        ),
        const SizedBox(width: AppEspace.m),
        AppLien(libelle: fermer, couleur: c.texteMoyen, onPressed: () => Navigator.of(context).pop()),
      ]),
    );
  }
}

/// Champ qui s'ouvre au toucher (titre, date) au lieu de se taper.
class ChampChoix extends StatelessWidget {
  final String libelle;
  final String? valeur;
  final String indication;
  final IconData icone;
  final VoidCallback? onTap;

  const ChampChoix({
    super.key,
    required this.libelle,
    required this.valeur,
    this.indication = '',
    this.icone = Icons.expand_more_rounded,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(libelle, style: AppTypo.style(taille: 14, graisse: FontWeight.w600, couleur: c.texte)),
        const SizedBox(height: AppEspace.s),
        Material(
          color: c.champ,
          borderRadius: BorderRadius.circular(AppRayon.l),
          child: InkWell(
            borderRadius: BorderRadius.circular(AppRayon.l),
            onTap: onTap == null
                ? null
                : () {
                    // Sinon le clavier revient en quittant le calendrier.
                    FocusManager.instance.primaryFocus?.unfocus();
                    onTap!();
                  },
            child: Container(
              constraints: const BoxConstraints(minHeight: 52),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                Expanded(
                  child: Text(valeur ?? indication,
                      style: AppTypo.style(taille: 17, couleur: valeur == null ? c.texteFaible : c.texte)),
                ),
                if (onTap != null) Icon(icone, size: 20, color: c.texteMoyen),
              ]),
            ),
          ),
        ),
      ],
    );
  }
}

/// Champ date : jamais après aujourd'hui.
class ChampDate extends StatelessWidget {
  final String libelle;
  final DateTime? date;
  final DateTime premiere;
  final ValueChanged<DateTime> onChanged;

  const ChampDate({super.key, required this.libelle, required this.date, required this.premiere, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final maintenant = DateTime.now();
    final aujourdhui = DateTime(maintenant.year, maintenant.month, maintenant.day);
    return ChampChoix(
      libelle: libelle,
      valeur: date == null ? null : DateFormat('d MMMM y', 'fr_FR').format(date!),
      indication: 'Choisir',
      icone: Icons.calendar_today_outlined,
      onTap: () async {
        final choix = await showDatePicker(
          context: context,
          initialDate: date ?? aujourdhui,
          firstDate: premiere.isAfter(aujourdhui) ? aujourdhui : premiere,
          lastDate: aujourdhui,
        );
        if (choix != null) onChanged(choix);
      },
    );
  }
}
