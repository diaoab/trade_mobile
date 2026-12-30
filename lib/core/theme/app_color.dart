import 'package:flutter/material.dart';

/// app_color.dart — Jetons de couleur, nommés par rôle.
///
/// Style « lagune » : panneau bleu lagune en tête d'écran, feuille claire
/// dessous. Vert, ambre et rouge sont réservés à ce qui a un sens financier
/// (hausse, prudence, baisse) : jamais de décor.
@immutable
class AppColor extends ThemeExtension<AppColor> {
  /// Fond de l'écran.
  final Color fond;

  /// Blocs mis en avant, posés sur le fond.
  final Color surface;

  /// Fond des champs de saisie.
  final Color champ;
  final Color separateur;
  final Color texte;
  final Color texteMoyen;
  final Color texteFaible;

  /// Couleur d'action (boutons principaux, éléments actifs).
  final Color encre;

  /// Texte posé sur [encre].
  final Color surEncre;
  final Color hausse;
  final Color baisse;
  final Color prudence;
  final Color serie1;
  final Color serie2;
  final Color bande;

  const AppColor({
    required this.fond,
    required this.surface,
    required this.champ,
    required this.separateur,
    required this.texte,
    required this.texteMoyen,
    required this.texteFaible,
    required this.encre,
    required this.surEncre,
    required this.hausse,
    required this.baisse,
    required this.prudence,
    required this.serie1,
    required this.serie2,
    required this.bande,
  });

  /// Bleu lagune : fond des panneaux de tête et couleur de la marque.
  static const lagune = Color(0xFF0B3D46);

  /// Clair : feuille blanche, lagune pour l'action.
  static const clair = AppColor(
    fond: Color(0xFFFFFFFF),
    surface: Color(0xFFF0F5F5),
    champ: Color(0xFFE9F0F0),
    separateur: Color(0xFFDFE8E8),
    texte: Color(0xFF0C1F24),
    texteMoyen: Color(0xFF4C6167),
    texteFaible: Color(0xFF66797E),
    encre: lagune,
    surEncre: Color(0xFFFFFFFF),
    hausse: Color(0xFF0A7A4A),
    baisse: Color(0xFFC5332A),
    prudence: Color(0xFF9A5B00),
    serie1: Color(0xFF2B78C5),
    serie2: Color(0xFF8457B8),
    bande: Color(0x140B3D46),
  );

  /// Sombre : même lagune, plus profonde.
  static const nuit = AppColor(
    fond: Color(0xFF08181C),
    surface: Color(0xFF10262B),
    champ: Color(0xFF17333A),
    separateur: Color(0xFF1F3F47),
    texte: Color(0xFFEDF5F5),
    texteMoyen: Color(0xFFA0B6BA),
    texteFaible: Color(0xFF7E979C),
    encre: Color(0xFF8FE0DA),
    surEncre: Color(0xFF06262B),
    hausse: Color(0xFF45D08E),
    baisse: Color(0xFFFF8378),
    prudence: Color(0xFFF2B95C),
    serie1: Color(0xFF7DB8F2),
    serie2: Color(0xFFC3A2F0),
    bande: Color(0x1FFFFFFF),
  );

  /// Tout ce qui est posé sur un panneau lagune, en clair comme en sombre.
  static const surPanneau = AppColor(
    fond: lagune,
    surface: Color(0xFF124A54),
    champ: Color(0xFF1F5E69),
    separateur: Color(0xFF235F69),
    texte: Color(0xFFFFFFFF),
    texteMoyen: Color(0xFFB4D0D3),
    texteFaible: Color(0xFF93B6BA),
    encre: Color(0xFF8FE0DA),
    surEncre: Color(0xFF06262B),
    hausse: Color(0xFF6FE3A8),
    baisse: Color(0xFFFFA298),
    prudence: Color(0xFFFFCB70),
    serie1: Color(0xFF9CCBFA),
    serie2: Color(0xFFD3B8FA),
    bande: Color(0x1FFFFFFF),
  );

  /// Couleur d'une variation : neutre à zéro, verte en hausse, rouge en baisse.
  Color variation(num? valeur) {
    if (valeur == null || valeur == 0) return texteMoyen;
    return valeur > 0 ? hausse : baisse;
  }

  @override
  AppColor copyWith() => this;

  @override
  AppColor lerp(ThemeExtension<AppColor>? other, double t) => t < 0.5 || other is! AppColor ? this : other;
}

extension CouleursContexte on BuildContext {
  AppColor get couleurs => Theme.of(this).extension<AppColor>()!;
}
