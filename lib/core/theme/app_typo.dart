import 'package:flutter/material.dart';

/// app_typo.dart — Styles de texte de l'application (police système :
/// San Francisco sur iOS, Roboto sur Android).
class AppTypo {
  AppTypo._();

  /// Chiffres à chasse fixe : les colonnes de cours restent alignées.
  static const List<FontFeature> chiffres = [FontFeature.tabularFigures()];

  static TextStyle style({
    double taille = 16,
    FontWeight graisse = FontWeight.w400,
    Color? couleur,
    double? interlettre,
    double? hauteur,
    bool tabulaire = false,
  }) =>
      TextStyle(
        fontSize: taille,
        fontWeight: graisse,
        color: couleur,
        // Sans valeur, Flutter hérite de l'espacement large de Material.
        letterSpacing: interlettre ?? (taille >= 15 ? -0.018 : -0.006) * taille,
        height: hauteur,
        fontFeatures: tabulaire ? chiffres : null,
      );
}
