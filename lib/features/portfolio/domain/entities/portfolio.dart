import 'package:equatable/equatable.dart';

/// Valorisation d'une position au dernier cours coté.
class Valorisation extends Equatable {
  final double cout;
  final double valeur;
  final double dividendes;
  final double frais;

  /// Plus-value latente + dividendes perçus − frais estimés d'un aller-retour.
  final double net;
  final double netPct;

  const Valorisation({
    required this.cout,
    required this.valeur,
    required this.dividendes,
    required this.frais,
    required this.net,
    required this.netPct,
  });

  @override
  List<Object?> get props => [cout, valeur, dividendes, frais, net, netPct];
}

class Position extends Equatable {
  final int id;
  final String symbol;

  /// Code BRVM (« SNTS »).
  final String? code;
  final String nom;
  final double quantite;
  final double prixAchat;
  final String dateAchat;

  /// Dernier cours connu.
  final double? cours;

  /// Séance du cours utilisé pour la valorisation (AAAA-MM-JJ).
  final String? dateCours;

  /// Achat postérieur au dernier cours connu : pas encore de valorisation.
  final bool enAttenteCours;

  /// L'app a l'historique de ce titre : son analyse peut s'ouvrir.
  final bool analyse;

  /// Gain sur la dernière séance, en FCFA et en %.
  final double? seanceMontant;
  final double? seancePct;
  final Valorisation? valorisation;

  const Position({
    required this.id,
    required this.symbol,
    required this.nom,
    required this.quantite,
    required this.prixAchat,
    required this.dateAchat,
    this.code,
    this.cours,
    this.dateCours,
    this.enAttenteCours = false,
    this.analyse = false,
    this.seanceMontant,
    this.seancePct,
    this.valorisation,
  });

  @override
  List<Object?> get props => [
        id, symbol, code, nom, quantite, prixAchat, dateAchat, cours, dateCours, enAttenteCours, analyse, //
        seanceMontant, seancePct, valorisation,
      ];
}

/// Gain du portefeuille sur la dernière séance.
class SeancePortefeuille extends Equatable {
  final double montant;
  final double pourcentage;

  const SeancePortefeuille({required this.montant, required this.pourcentage});

  @override
  List<Object?> get props => [montant, pourcentage];
}

class TotauxPortefeuille extends Equatable {
  final double cout;
  final double valeur;
  final double dividendes;
  final double frais;
  final double net;
  final double? netPct;

  /// Séance la plus ancienne parmi les cours utilisés : la valorisation
  /// n'est pas plus récente que celle-ci.
  final String? dateCours;

  /// Positions achetées après le dernier cours, exclues des totaux.
  final int enAttenteCours;

  /// Null tant qu'aucune position n'est valorisée.
  final SeancePortefeuille? seance;

  /// Résultat net des ventes enregistrées.
  final double realise;

  const TotauxPortefeuille({
    required this.cout,
    required this.valeur,
    required this.dividendes,
    required this.frais,
    required this.net,
    this.netPct,
    this.dateCours,
    this.enAttenteCours = 0,
    this.seance,
    this.realise = 0,
  });

  double get plusValueLatente => valeur - cout;

  @override
  List<Object?> get props => [cout, valeur, dividendes, frais, net, netPct, dateCours, enAttenteCours, seance, realise];
}

/// Vente enregistrée ; son résultat est définitif.
class Vente extends Equatable {
  final int id;
  final String symbol;
  final String nom;
  final double quantite;
  final double prixAchat;
  final double prixVente;
  final String dateVente;
  final double net;
  final double netPct;

  const Vente({
    required this.id,
    required this.symbol,
    required this.nom,
    required this.quantite,
    required this.prixAchat,
    required this.prixVente,
    required this.dateVente,
    required this.net,
    required this.netPct,
  });

  @override
  List<Object?> get props => [id, symbol, nom, quantite, prixAchat, prixVente, dateVente, net, netPct];
}

class Portfolio extends Equatable {
  final List<Position> positions;

  /// De la plus récente à la plus ancienne.
  final List<Vente> ventes;
  final TotauxPortefeuille totaux;

  const Portfolio({required this.positions, required this.totaux, this.ventes = const []});

  @override
  List<Object?> get props => [positions, totaux, ventes];
}

/// Ligne à ajouter. Sans prix ni date, c'est un achat du jour : le serveur
/// fixe le cours et la date. Avec eux, un titre déjà détenu.
class NouvellePosition extends Equatable {
  final String symbol;
  final double quantite;
  final double? prixAchat;
  final DateTime? dateAchat;

  const NouvellePosition({required this.symbol, required this.quantite, this.prixAchat, this.dateAchat});

  @override
  List<Object?> get props => [symbol, quantite, prixAchat, dateAchat];
}

/// Vente de tout ou partie d'une position, au prix réel.
class NouvelleVente extends Equatable {
  final int positionId;
  final double quantite;
  final double prix;
  final DateTime date;

  const NouvelleVente({required this.positionId, required this.quantite, required this.prix, required this.date});

  @override
  List<Object?> get props => [positionId, quantite, prix, date];
}

/// Position regroupée par titre (plusieurs achats du même titre).
class TitreDetenu extends Equatable {
  final Position position;
  final double quantite;

  /// Gain de la séance, en FCFA.
  final double montant;
  const TitreDetenu({required this.position, required this.quantite, required this.montant});

  @override
  List<Object?> get props => [position, quantite, montant];
}

/// Titres dont le gain de la séance est connu, du plus gros mouvement au plus
/// petit.
List<TitreDetenu> grouperParTitre(List<Position> positions) {
  final groupes = <String, TitreDetenu>{};
  for (final p in positions) {
    if (p.seanceMontant == null) continue;
    final deja = groupes[p.symbol];
    groupes[p.symbol] = TitreDetenu(
      position: p,
      quantite: (deja?.quantite ?? 0) + p.quantite,
      montant: (deja?.montant ?? 0) + p.seanceMontant!,
    );
  }
  return groupes.values.toList()..sort((a, b) => b.montant.abs().compareTo(a.montant.abs()));
}
