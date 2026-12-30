import 'package:equatable/equatable.dart';

/// Prochain dividende d'un titre : date butoir d'achat et détachement.
class Dividende extends Equatable {
  final String dateButoir;
  final String detachement;
  final double montant;
  final int joursRestants;

  const Dividende({required this.dateButoir, required this.detachement, required this.montant, required this.joursRestants});

  @override
  List<Object?> get props => [dateButoir, detachement, montant, joursRestants];
}

/// Trou dans les cours d'un titre, trop récent pour calculer un signal.
class HistoriqueIncomplet extends Equatable {
  /// Dernière séance connue avant le trou, première séance après.
  final String depuis;
  final String jusqua;

  const HistoriqueIncomplet({required this.depuis, required this.jusqua});

  @override
  List<Object?> get props => [depuis, jusqua];
}

class MarketEntry extends Equatable {
  final String symbol;
  final String nom;
  final double cours;
  final double? variation;
  final String? date;
  final String? decision;

  /// Signal de la séance précédente, pour repérer les bascules.
  final String? decisionPrecedente;
  final double? score;

  /// Changements notables depuis la séance précédente (« RSI en survente »…).
  final List<String> changements;
  final Dividende? dividende;

  /// Non null : cours manquants, le signal est masqué.
  final HistoriqueIncomplet? incomplet;

  /// Clôtures récentes, pour la mini-courbe.
  final List<double?> spark;

  const MarketEntry({
    required this.symbol,
    required this.nom,
    required this.cours,
    this.variation,
    this.date,
    this.decision,
    this.decisionPrecedente,
    this.score,
    this.changements = const [],
    this.dividende,
    this.incomplet,
    this.spark = const [],
  });

  @override
  List<Object?> get props => [symbol, nom, cours, variation, date, decision, decisionPrecedente, score, changements, dividende, incomplet, spark];
}
