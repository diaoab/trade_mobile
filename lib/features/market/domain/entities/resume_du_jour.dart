import 'package:equatable/equatable.dart';

import 'market_entry.dart';

/// Bascule d'un signal entre la séance précédente et la dernière.
class BasculeSignal extends Equatable {
  final String symbol;
  final String nom;
  final String avant;
  final String apres;

  const BasculeSignal({required this.symbol, required this.nom, required this.avant, required this.apres});

  @override
  List<Object?> get props => [symbol, nom, avant, apres];
}

/// Dividende à venir dont la date butoir d'achat approche.
class DividendeProche extends Equatable {
  final String symbol;
  final String nom;
  final double montant;
  final String dateButoir;
  final int joursRestants;

  const DividendeProche({
    required this.symbol,
    required this.nom,
    required this.montant,
    required this.dateButoir,
    required this.joursRestants,
  });

  @override
  List<Object?> get props => [symbol, nom, montant, dateButoir, joursRestants];
}

/// Autre fait notable d'un titre (« le RSI entre en zone de surachat »).
class Fait extends Equatable {
  final String symbol;
  final String nom;
  final String texte;

  const Fait({required this.symbol, required this.nom, required this.texte});

  @override
  List<Object?> get props => [symbol, nom, texte];
}

/// Ce qui a changé à la dernière séance, sur l'écran Aujourd'hui : ce que
/// l'utilisateur doit savoir sans parcourir chaque titre.
class ResumeDuJour extends Equatable {
  final List<BasculeSignal> bascules;
  final List<DividendeProche> dividendes;
  final List<Fait> faits;

  const ResumeDuJour({this.bascules = const [], this.dividendes = const [], this.faits = const []});

  /// Horizon des dividendes signalés, en jours.
  static const int horizonDividendes = 30;

  bool get estVide => bascules.isEmpty && dividendes.isEmpty && faits.isEmpty;

  factory ResumeDuJour.calculer(List<MarketEntry> titres) {
    final bascules = [
      for (final t in titres)
        if (t.decision != null && t.decisionPrecedente != null && t.decision != t.decisionPrecedente)
          BasculeSignal(symbol: t.symbol, nom: t.nom, avant: t.decisionPrecedente!, apres: t.decision!),
    ];

    final dividendes = [
      for (final t in titres)
        if (t.dividende != null && t.dividende!.joursRestants >= 0 && t.dividende!.joursRestants <= horizonDividendes)
          DividendeProche(
            symbol: t.symbol,
            nom: t.nom,
            montant: t.dividende!.montant,
            dateButoir: t.dividende!.dateButoir,
            joursRestants: t.dividende!.joursRestants,
          ),
    ]..sort((a, b) => a.joursRestants.compareTo(b.joursRestants));

    return ResumeDuJour(
      bascules: bascules,
      dividendes: dividendes,
      faits: [
        for (final t in titres)
          for (final texte in t.changements)
            // Déjà dit par les bascules.
            if (!texte.startsWith('le signal passe')) Fait(symbol: t.symbol, nom: t.nom, texte: texte),
      ],
    );
  }

  @override
  List<Object?> get props => [bascules, dividendes, faits];
}
