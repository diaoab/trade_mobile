import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/signaux.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_typo.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_ecran.dart';
import '../../../../core/widgets/app_section.dart';
import '../../../../core/widgets/bandeau_cours_anciens.dart';
import '../../../../core/widgets/etats.dart';
import '../../../../core/widgets/indicateurs.dart';
import '../../../auth/presentation/widgets/connexion_requise.dart';
import '../../../favorites/presentation/bloc/favorites_bloc.dart';
import '../../domain/entities/cote.dart';
import '../../domain/entities/market_entry.dart';
import '../bloc/cote_bloc.dart';
import '../bloc/market_bloc.dart';
import '../bloc/market_event.dart';
import '../bloc/market_state.dart';
import '../widgets/indice_entete.dart';
import '../widgets/ligne_titre.dart';
import '../widgets/sparkline.dart';
import 'titre_page.dart';

enum _Filtre {
  tous('Tous'),
  hausses('Hausses'),
  baisses('Baisses'),
  signaux('Signaux');

  final String libelle;
  const _Filtre(this.libelle);
}

/// Tous les titres de la BRVM, avec le signal de ceux que l'app analyse.
class MarketPage extends StatefulWidget {
  final Future<void> Function() onActualiser;
  const MarketPage({super.key, required this.onActualiser});

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  _Filtre _filtre = _Filtre.tous;
  String _recherche = '';

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MarketBloc, MarketState>(
      listenWhen: (_, apres) => apres is MarketLoaded && apres.message != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text((state as MarketLoaded).message!)));
        context.read<CoteBloc>().add(LoadCote());
      },
      builder: (context, marche) {
        final etat = context.watch<CoteBloc>().state;
        final cote = etat is CoteLoaded ? etat.cote : null;
        final charge = marche is MarketLoaded ? marche : null;
        return AppEcran(
          titre: 'Marché',
          sousTitre: cote?.date == null ? 'BRVM' : 'BRVM · séance du ${Format.date(cote!.date)}',
          onActualiser: widget.onActualiser,
          entete: [if (cote != null && cote.titres.isNotEmpty) IndiceEntete(cote: cote)],
          enfants: [
            if (charge != null)
              BandeauCoursAnciens(
                date: charge.derniereSeance,
                portee: 'Les signaux',
                onRecuperer: estInvite(context) ? null : () => context.read<MarketBloc>().add(RecupererCoursDuJour()),
                recuperation: charge.recuperation,
              ),
            if (etat is CoteLoading) const Chargement(),
            if (etat is CoteError) MessageErreur(etat.message),
            if (cote != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.s, AppEspace.gouttiere, AppEspace.m),
                child: RechercheTitre(onChanged: (t) => setState(() => _recherche = t)),
              ),
              Segmente<_Filtre>(
                options: _Filtre.values,
                valeur: _filtre,
                onChanged: (f) => setState(() => _filtre = f),
                libelle: (f) => f.libelle,
              ),
              const SizedBox(height: AppEspace.s),
              if (_filtre == _Filtre.signaux && charge != null) _NoteSignaux(titres: charge.titres),
              if (_filtre == _Filtre.signaux && marche is MarketError) MessageErreur(marche.message),
              _Liste(
                titres: chercher(_selection(cote), _recherche),
                analyses: {for (final t in charge?.titres ?? const <MarketEntry>[]) t.symbol: t},
                favoris: context.watch<FavoritesBloc>().state.symboles,
                favorisEnTete: _filtre == _Filtre.tous && _recherche.trim().isEmpty,
              ),
            ],
            const NotePied('Cours en FCFA, à la dernière séance connue. $kAvertissement'),
          ],
        );
      },
    );
  }

  List<TitreCote> _selection(Cote cote) => switch (_filtre) {
        _Filtre.tous => cote.titres,
        _Filtre.hausses => cote.hausses,
        _Filtre.baisses => cote.baisses,
        _Filtre.signaux => cote.titres.where((t) => t.analyse).toList(),
      };
}

/// Pourquoi seuls certains titres ont un signal, ou pourquoi il est masqué.
class _NoteSignaux extends StatelessWidget {
  final List<MarketEntry> titres;
  const _NoteSignaux({required this.titres});

  @override
  Widget build(BuildContext context) {
    final incomplets = titres.where((t) => t.incomplet != null).length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.s, AppEspace.gouttiere, AppEspace.s),
      child: TexteDiscret(switch (incomplets) {
        0 => 'L’app donne un signal aux titres dont elle a l’historique de cours.',
        final n when n == titres.length =>
          'Signaux en pause : il manque des cours récents. Ils reviendront une fois les cours complétés.',
        final n => 'Il manque des cours récents pour $n titre${n > 1 ? 's' : ''} sur ${titres.length} : leur signal est masqué.',
      }),
    );
  }
}

/// Favoris en tête (dans l'ordre d'ajout), puis les autres titres.
class _Liste extends StatelessWidget {
  final List<TitreCote> titres;
  final Map<String, MarketEntry> analyses;
  final List<String> favoris;
  final bool favorisEnTete;
  const _Liste({required this.titres, required this.analyses, required this.favoris, required this.favorisEnTete});

  @override
  Widget build(BuildContext context) {
    if (titres.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.l, AppEspace.gouttiere, 0),
        child: TexteDiscret('Aucun titre trouvé.'),
      );
    }
    final parSymbole = {for (final t in titres) t.symbol: t};
    final suivis = favorisEnTete ? [for (final s in favoris) ?parSymbole[s]] : const <TitreCote>[];
    if (suivis.isEmpty) return Column(children: _lignes(context, titres));
    final autres = titres.where((t) => !suivis.contains(t)).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSection(titre: 'Mes favoris', enfants: _lignes(context, suivis)),
        AppSection(titre: 'Autres titres', enfants: _lignes(context, autres)),
      ],
    );
  }

  List<Widget> _lignes(BuildContext context, List<TitreCote> liste) => [
        for (var i = 0; i < liste.length; i++)
          LigneTitre(
            titre: liste[i],
            favori: favoris.contains(liste[i].symbol),
            derniere: i == liste.length - 1,
            detail: switch (analyses[liste[i].symbol]) {
              final MarketEntry a => _Signal(titre: a),
              _ => null,
            },
            courbe: switch (analyses[liste[i].symbol]) {
              final MarketEntry a when a.spark.isNotEmpty => Sparkline(valeurs: a.spark),
              _ => null,
            },
            onTap: () => ouvrirTitre(context, liste[i]),
          ),
      ];
}

class _Signal extends StatelessWidget {
  final MarketEntry titre;
  const _Signal({required this.titre});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final dividende = titre.dividende;
    return Wrap(
      spacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SignalTag(decision: titre.decision, incomplet: titre.incomplet != null),
        if (dividende != null && dividende.joursRestants <= 7)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.event_outlined, size: 12, color: c.prudence),
            const SizedBox(width: 3),
            Text('Dividende J−${dividende.joursRestants}',
                style: AppTypo.style(taille: 12, graisse: FontWeight.w500, couleur: c.prudence)),
          ]),
      ],
    );
  }
}
