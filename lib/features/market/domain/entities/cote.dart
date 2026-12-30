import 'package:equatable/equatable.dart';

/// Action de la BRVM à la dernière séance.
class TitreCote extends Equatable {
  final String symbol;

  /// Code BRVM (« SNTS ») ; null si la cote du jour ne donne pas ce titre.
  final String? code;
  final String nom;
  final double cours;
  final double? variation;
  final double? ouverture;
  final double? plusHaut;
  final double? plusBas;
  final double? volume;
  final String? date;

  /// L'app a son historique : analyse, signal et favori disponibles.
  final bool analyse;

  const TitreCote({
    required this.symbol,
    required this.nom,
    required this.cours,
    this.code,
    this.variation,
    this.ouverture,
    this.plusHaut,
    this.plusBas,
    this.volume,
    this.date,
    this.analyse = false,
  });

  @override
  List<Object?> get props => [symbol, code, nom, cours, variation, ouverture, plusHaut, plusBas, volume, date, analyse];
}

class Indice extends Equatable {
  final String nom;
  final double valeur;
  final double? variation;
  const Indice({required this.nom, required this.valeur, this.variation});

  @override
  List<Object?> get props => [nom, valeur, variation];
}

/// Toute la cote de la BRVM.
class Cote extends Equatable {
  final String? date;
  final List<Indice> indices;

  /// Par ordre alphabétique.
  final List<TitreCote> titres;

  const Cote({this.date, this.indices = const [], this.titres = const []});

  /// L'indice général (BRVM Composite), en tête de liste.
  Indice? get composite => indices.isEmpty ? null : indices.first;

  /// Titres en hausse, de la plus forte à la plus faible.
  List<TitreCote> get hausses =>
      titres.where((t) => (t.variation ?? 0) > 0).toList()..sort((a, b) => b.variation!.compareTo(a.variation!));

  /// Titres en baisse, de la plus forte à la plus faible.
  List<TitreCote> get baisses =>
      titres.where((t) => (t.variation ?? 0) < 0).toList()..sort((a, b) => a.variation!.compareTo(b.variation!));

  @override
  List<Object?> get props => [date, indices, titres];
}

/// Recherche par nom ou par code, sans tenir compte des accents ni de la casse.
List<TitreCote> chercher(List<TitreCote> titres, String texte) {
  final mots = _simple(texte).split(' ').where((m) => m.isNotEmpty).toList();
  return titres.where((t) {
    final cible = _simple('${t.nom} ${t.code ?? ''}');
    return mots.every(cible.contains);
  }).toList();
}

String _simple(String texte) {
  const accents = {'à': 'a', 'â': 'a', 'ç': 'c', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', 'î': 'i', 'ï': 'i', 'ô': 'o', 'û': 'u', 'ù': 'u'};
  return texte.toLowerCase().split('').map((l) => accents[l] ?? l).join();
}
