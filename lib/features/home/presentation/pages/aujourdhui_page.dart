import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/signaux.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_typo.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/utils/fraicheur.dart';
import '../../../../core/widgets/app_bouton.dart';
import '../../../../core/widgets/app_ecran.dart';
import '../../../../core/widgets/app_section.dart';
import '../../../../core/widgets/etats.dart';
import '../../../../core/widgets/indicateurs.dart';
import '../../../../core/widgets/panneau.dart';
import '../../../alerts/presentation/pages/alerts_page.dart';
import '../../../analysis/presentation/pages/analysis_page.dart';
import '../../../auth/presentation/widgets/connexion_requise.dart';
import '../../../market/domain/entities/cote.dart';
import '../../../market/domain/entities/resume_du_jour.dart';
import '../../../market/presentation/bloc/cote_bloc.dart';
import '../../../market/presentation/bloc/market_bloc.dart';
import '../../../market/presentation/bloc/market_state.dart';
import '../../../market/presentation/pages/titre_page.dart';
import '../../../market/presentation/widgets/choix_titre.dart';
import '../../../market/presentation/widgets/indice_entete.dart';
import '../../../market/presentation/widgets/ligne_titre.dart';
import '../../../market/presentation/widgets/resume_du_jour_carte.dart';
import '../../../portfolio/domain/entities/portfolio.dart';
import '../../../portfolio/presentation/bloc/portfolio_bloc.dart';
import '../../../portfolio/presentation/bloc/portfolio_state.dart';
import '../../../portfolio/presentation/widgets/add_position_sheet.dart';

/// Accueil : ce que l'utilisateur a gagné aujourd'hui, ce qu'il peut faire,
/// ce qui a bougé.
class AujourdhuiPage extends StatelessWidget {
  final Future<void> Function() onActualiser;
  final VoidCallback onVoirMarche;
  const AujourdhuiPage({super.key, required this.onActualiser, required this.onVoirMarche});

  @override
  Widget build(BuildContext context) {
    final etatCote = context.watch<CoteBloc>().state;
    final etatPortefeuille = context.watch<PortfolioBloc>().state;
    final etatMarche = context.watch<MarketBloc>().state;
    final cote = etatCote is CoteLoaded ? etatCote.cote : null;
    final portfolio = etatPortefeuille is PortfolioLoaded ? etatPortefeuille.portfolio : null;
    final seance = portfolio?.totaux.seance;
    final invite = estInvite(context);
    final date = seance != null ? portfolio!.totaux.dateCours : cote?.date;

    return AppEcran(
      titre: 'Aujourd’hui',
      sousTitre: date == null ? 'BRVM' : 'Séance du ${Format.date(date)}',
      action: const BoutonAlertes(),
      onActualiser: onActualiser,
      entete: [
        if (seance != null)
          _GainDuJour(seance: seance, valeur: portfolio!.totaux.valeur, ancien: Fraicheur.estAncienne(date))
        else if (cote?.composite != null)
          IndiceEntete(cote: cote!),
      ],
      enfants: [
        if (invite) const BandeauDemo(),
        const _Actions(),
        if (!invite && portfolio != null && portfolio.positions.isEmpty)
          const AppSection(
            titre: 'Vos titres',
            enfants: [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: AppEspace.gouttiere),
                child: TexteDiscret('Ajoutez les actions que vous possédez, avec leur prix et leur date d’achat : '
                    'vous verrez ici ce qu’elles gagnent ou perdent chaque jour.'),
              ),
            ],
          ),
        if (portfolio != null) _VosTitres(positions: portfolio.positions, cote: cote),
        if (etatMarche is MarketLoaded) ResumeDuJourCarte(resume: ResumeDuJour.calculer(etatMarche.titres)),
        if (etatCote is CoteLoading) const Chargement(),
        if (etatCote is CoteError) MessageErreur(etatCote.message),
        if (cote != null) ...[
          _Palmares(titre: 'Plus fortes hausses', titres: cote.hausses),
          _Palmares(titre: 'Plus fortes baisses', titres: cote.baisses),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.xl, AppEspace.gouttiere, 0),
            child: AppBouton(
              libelle: 'Voir les ${cote.titres.length} titres de la BRVM',
              secondaire: true,
              onPressed: onVoirMarche,
            ),
          ),
        ],
        const NotePied(kAvertissement),
      ],
    );
  }
}

class _GainDuJour extends StatelessWidget {
  final SeancePortefeuille seance;
  final double valeur;

  /// Cours en retard : ce gain n'est pas celui d'aujourd'hui.
  final bool ancien;
  const _GainDuJour({required this.seance, required this.valeur, required this.ancien});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.l, AppEspace.gouttiere, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(ancien ? 'Votre portefeuille, à la dernière séance connue' : 'Votre portefeuille a varié de',
              style: AppTypo.style(taille: 15, couleur: c.texteMoyen)),
          GrandMontant(Format.signe(seance.montant)),
          Text.rich(
            TextSpan(children: [
              TextSpan(
                  text: Format.pourcentage(seance.pourcentage),
                  style: AppTypo.style(taille: 15, graisse: FontWeight.w700, couleur: c.variation(seance.montant))),
              TextSpan(text: '  valeur totale ${Format.nombre(valeur)} FCFA'),
            ]),
            style: AppTypo.style(taille: 15, couleur: c.texteMoyen, tabulaire: true),
          ),
        ],
      ),
    );
  }
}

/// Les trois choses à faire ici, en un geste.
class _Actions extends StatelessWidget {
  const _Actions();

  Future<void> _ajouter(BuildContext context) => estInvite(context)
      ? demanderConnexion(context, raison: 'suivre la valeur de vos actions')
      : ouvrirAjoutPosition(context);

  Future<void> _simuler(BuildContext context) async {
    final titre = await choisirTitre(context, titre: 'Simuler un achat');
    if (titre != null && context.mounted) await ouvrirTitre(context, titre, section: SectionAnalyse.simulateur);
  }

  Future<void> _demander(BuildContext context) async {
    if (estInvite(context)) return demanderConnexion(context, raison: 'poser vos questions à l’assistant');
    // L'assistant explique un signal : il ne répond que sur les titres qui en ont un.
    final marche = context.read<MarketBloc>().state;
    final avecSignal = {
      if (marche is MarketLoaded)
        for (final t in marche.titres)
          if (t.incomplet == null) t.symbol,
    };
    if (avecSignal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('L’assistant explique les signaux, en pause pour l’instant : il manque des cours récents.')));
      return;
    }
    final titre = await choisirTitre(context,
        titre: 'Une question sur quel titre ?', filtre: (t) => avecSignal.contains(t.symbol));
    if (titre != null && context.mounted) await ouvrirTitre(context, titre, section: SectionAnalyse.assistant);
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.s, AppEspace.gouttiere, 0),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Action(icone: Icons.add_rounded, libelle: 'Ajouter\nun titre', onTap: () => _ajouter(context)),
              const SizedBox(width: AppEspace.s),
              _Action(icone: Icons.calculate_outlined, libelle: 'Simuler\nun achat', onTap: () => _simuler(context)),
              const SizedBox(width: AppEspace.s),
              _Action(icone: Icons.chat_bubble_outline_rounded, libelle: 'Poser une\nquestion', onTap: () => _demander(context)),
            ],
          ),
        ),
      );
}

class _Action extends StatelessWidget {
  final IconData icone;
  final String libelle;
  final VoidCallback onTap;
  const _Action({required this.icone, required this.libelle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Expanded(
      child: Material(
        color: c.surface,
        borderRadius: BorderRadius.circular(AppRayon.xl),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRayon.xl),
          onTap: onTap,
          child: Semantics(
            button: true,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icone, size: 24, color: c.encre),
                  const SizedBox(height: AppEspace.m),
                  Text(libelle,
                      style: AppTypo.style(taille: 15, graisse: FontWeight.w600, couleur: c.texte, hauteur: 1.25)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Gain de la séance, titre par titre, du plus gros mouvement au plus petit.
class _VosTitres extends StatelessWidget {
  final List<Position> positions;
  final Cote? cote;
  const _VosTitres({required this.positions, required this.cote});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final lignes = grouperParTitre(positions);
    if (lignes.isEmpty) return const SizedBox.shrink();
    return AppSection(
      titre: 'Vos titres',
      enfants: [
        for (var i = 0; i < lignes.length; i++)
          AppLigne(
            derniere: i == lignes.length - 1,
            onTap: () => ouvrirTitre(context, _titre(lignes[i].position)),
            enfants: [
              MonogrammeTitre(lignes[i].position.nom, code: lignes[i].position.code),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lignes[i].position.nom,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypo.style(taille: 16, graisse: FontWeight.w600, couleur: c.texte)),
                    const SizedBox(height: 3),
                    Text('${Format.nombre(lignes[i].quantite)} actions à ${Format.nombre(lignes[i].position.cours)}',
                        style: AppTypo.style(taille: 13, couleur: c.texteMoyen, tabulaire: true)),
                  ],
                ),
              ),
              Text('${Format.signe(lignes[i].montant)} FCFA',
                  style: AppTypo.style(
                      taille: 16, graisse: FontWeight.w600, couleur: c.variation(lignes[i].montant), tabulaire: true)),
            ],
          ),
      ],
    );
  }

  TitreCote _titre(Position p) =>
      cote?.titres.where((t) => t.symbol == p.symbol).firstOrNull ??
      TitreCote(symbol: p.symbol, code: p.code, nom: p.nom, cours: p.cours ?? 0, date: p.dateCours, analyse: p.analyse);
}

class _Palmares extends StatelessWidget {
  final String titre;
  final List<TitreCote> titres;
  const _Palmares({required this.titre, required this.titres});

  @override
  Widget build(BuildContext context) {
    if (titres.isEmpty) return const SizedBox.shrink();
    final tete = titres.take(3).toList();
    return AppSection(
      titre: titre,
      enfants: [
        for (var i = 0; i < tete.length; i++)
          LigneTitre(titre: tete[i], derniere: i == tete.length - 1, onTap: () => ouvrirTitre(context, tete[i])),
      ],
    );
  }
}
