import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_typo.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_bouton.dart';
import '../../../../core/widgets/app_ecran.dart';
import '../../../../core/widgets/app_section.dart';
import '../../../../core/widgets/bandeau_cours_anciens.dart';
import '../../../../core/widgets/confirmation_dialog.dart';
import '../../../../core/widgets/etats.dart';
import '../../../../core/widgets/indicateurs.dart';
import '../../../../core/widgets/panneau.dart';
import '../../domain/entities/portfolio.dart';
import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_event.dart';
import '../bloc/portfolio_state.dart';
import '../widgets/add_position_sheet.dart';
import '../widgets/allocation.dart';
import '../widgets/position_sheet.dart';

class PortfolioPage extends StatelessWidget {
  const PortfolioPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PortfolioBloc, PortfolioState>(
      // Une feuille ouverte affiche elle-même son erreur.
      listenWhen: (_, etat) =>
          etat is PortfolioLoaded && etat.erreurAction != null && (ModalRoute.of(context)?.isCurrent ?? true),
      listener: (context, etat) => ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text((etat as PortfolioLoaded).erreurAction!))),
      builder: (context, state) {
        final bloc = context.read<PortfolioBloc>();
        final portfolio = state is PortfolioLoaded ? state.portfolio : null;
        final aDesPositions = portfolio != null && portfolio.positions.isNotEmpty;
        return AppEcran(
          titre: 'Portefeuille',
          onActualiser: () async {
            bloc.add(LoadPortfolio());
            await bloc.stream.firstWhere((s) => s is! PortfolioLoading);
          },
          entete: [
            if (portfolio != null && portfolio.positions.any((p) => p.valorisation != null)) _Valeur(portfolio: portfolio),
          ],
          enfants: [
            if (state is PortfolioError) MessageErreur(state.message),
            if (state is PortfolioLoading || state is PortfolioInitial) const Chargement(),
            if (portfolio != null && aDesPositions) ...[
              BandeauCoursAnciens(date: portfolio.totaux.dateCours, portee: 'La valorisation et le résultat'),
              _NoteAttenteCours(portfolio: portfolio),
            ],
            if (portfolio != null && !aDesPositions)
              const EtatVide(
                icone: Icons.pie_chart_outline,
                titre: 'Aucune action pour l’instant',
                texte: 'Ajoutez les actions que vous possédez, avec leur prix et leur date d’achat, pour suivre leur valeur et votre résultat net de frais.',
              ),
            if (aDesPositions)
              AppSection(
                titre: 'Vos actions',
                enfants: [
                  for (var i = 0; i < portfolio.positions.length; i++)
                    _LignePosition(
                      position: portfolio.positions[i],
                      derniere: i == portfolio.positions.length - 1,
                    ),
                ],
              ),
            if (portfolio != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.xl, AppEspace.gouttiere, 0),
                child: AppBouton(
                  libelle: 'Ajouter une action',
                  secondaire: aDesPositions,
                  onPressed: () => ouvrirAjoutPosition(context),
                ),
              ),
            if (portfolio != null && portfolio.positions.any((p) => p.valorisation != null)) _Detail(totaux: portfolio.totaux),
            if (portfolio != null && portfolio.ventes.isNotEmpty) _Ventes(portfolio: portfolio),
            if (aDesPositions)
              const NotePied('Valorisation au dernier cours coté. Résultat net = plus-value latente + dividendes perçus − '
                  'frais estimés d’un aller-retour.'),
          ],
        );
      },
    );
  }
}

/// Valeur du portefeuille, résultat et répartition, sur le panneau de tête.
class _Valeur extends StatelessWidget {
  final Portfolio portfolio;
  const _Valeur({required this.portfolio});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final t = portfolio.totaux;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.l, AppEspace.gouttiere, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GrandMontant(Format.nombre(t.valeur)),
              Text.rich(
                TextSpan(children: [
                  TextSpan(text: '${Format.signe(t.net)} FCFA (${Format.pourcentage(t.netPct)})'),
                  TextSpan(text: '  résultat net', style: AppTypo.style(taille: 15, couleur: c.texteMoyen)),
                ]),
                style: AppTypo.style(taille: 15, graisse: FontWeight.w700, couleur: c.variation(t.net), tabulaire: true),
              ),
              if (t.dateCours != null) ...[
                const SizedBox(height: 4),
                Text('Valorisé au cours du ${Format.date(t.dateCours)}',
                    style: AppTypo.style(taille: 14, couleur: c.texteMoyen)),
              ],
            ],
          ),
        ),
        Allocation(portfolio: portfolio),
      ],
    );
  }
}

class _Detail extends StatelessWidget {
  final TotauxPortefeuille totaux;
  const _Detail({required this.totaux});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final t = totaux;
    return AppSection(
      titre: 'Détail du résultat',
      enfants: [
        GrilleStats(elements: [
          ElementStat('Investi', Format.nombre(t.cout)),
          ElementStat('Dividendes perçus', Format.nombre(t.dividendes)),
          ElementStat('Frais estimés', Format.nombre(t.frais)),
          ElementStat('Plus-value latente', Format.signe(t.plusValueLatente), couleur: c.variation(t.plusValueLatente)),
        ]),
      ],
    );
  }
}

class _LignePosition extends StatelessWidget {
  final Position position;
  final bool derniere;

  const _LignePosition({required this.position, required this.derniere});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final v = position.valorisation;
    return AppLigne(
      derniere: derniere,
      onTap: () => ouvrirPosition(context, position),
      enfants: [
        MonogrammeTitre(position.nom, code: position.code),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(position.nom, style: AppTypo.style(taille: 17, graisse: FontWeight.w600, couleur: c.texte)),
              const SizedBox(height: 3),
              Text(
                '${Format.nombre(position.quantite)} actions payées ${Format.nombre(position.prixAchat)}, le '
                '${Format.dateProche(position.dateAchat)}',
                style: AppTypo.style(taille: 13, couleur: c.texteMoyen, tabulaire: true),
              ),
            ],
          ),
        ),
        if (v != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(Format.nombre(v.valeur), style: AppTypo.style(taille: 17, graisse: FontWeight.w600, couleur: c.texte, tabulaire: true)),
              const SizedBox(height: 4),
              ChangePill(valeur: v.netPct),
            ],
          )
        else if (position.enAttenteCours)
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(Format.nombre(position.quantite * position.prixAchat),
                  style: AppTypo.style(taille: 17, graisse: FontWeight.w600, couleur: c.texte, tabulaire: true)),
              const SizedBox(height: 4),
              Text('En attente de cours', style: AppTypo.style(taille: 13, graisse: FontWeight.w500, couleur: c.prudence)),
            ],
          ),
      ],
    );
  }
}

/// Ventes enregistrées et leur résultat ; toucher une vente permet de
/// l'annuler.
class _Ventes extends StatelessWidget {
  final Portfolio portfolio;
  const _Ventes({required this.portfolio});

  Future<void> _annuler(BuildContext context, Vente vente) async {
    final bloc = context.read<PortfolioBloc>();
    final ok = await confirmer(
      context,
      titre: 'Annuler cette vente ?',
      message: 'Les ${Format.nombre(vente.quantite)} actions ${vente.nom} reviendront dans votre portefeuille.',
      libelleOk: 'Annuler la vente',
      danger: true,
    );
    if (ok) bloc.add(VenteAnnulee(vente.id));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final ventes = portfolio.ventes;
    final realise = portfolio.totaux.realise;
    return AppSection(
      titre: 'Vos ventes',
      action: Text('${Format.signe(realise)} FCFA',
          style: AppTypo.style(taille: 16, graisse: FontWeight.w600, couleur: c.variation(realise), tabulaire: true)),
      enfants: [
        for (var i = 0; i < ventes.length; i++)
          AppLigne(
            derniere: i == ventes.length - 1,
            onTap: () => _annuler(context, ventes[i]),
            enfants: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ventes[i].nom, style: AppTypo.style(taille: 16, graisse: FontWeight.w600, couleur: c.texte)),
                    const SizedBox(height: 3),
                    Text(
                      '${Format.nombre(ventes[i].quantite)} actions vendues à ${Format.nombre(ventes[i].prixVente)}, '
                      'le ${Format.dateProche(ventes[i].dateVente)}',
                      style: AppTypo.style(taille: 13, couleur: c.texteMoyen, tabulaire: true),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(Format.signe(ventes[i].net),
                      style: AppTypo.style(taille: 16, graisse: FontWeight.w600, couleur: c.texte, tabulaire: true)),
                  const SizedBox(height: 4),
                  ChangePill(valeur: ventes[i].netPct),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

/// Explique pourquoi des positions ne sont pas valorisées : elles ont été
/// achetées après la dernière séance connue de l'app.
class _NoteAttenteCours extends StatelessWidget {
  final Portfolio portfolio;
  const _NoteAttenteCours({required this.portfolio});

  @override
  Widget build(BuildContext context) {
    final enAttente = portfolio.positions.where((p) => p.enAttenteCours).toList();
    if (enAttente.isEmpty) return const SizedBox.shrink();
    final dateCours = enAttente.first.dateCours;
    final texte = enAttente.length == 1
        ? '${enAttente.first.nom} a été acheté après la dernière séance connue (${Format.date(dateCours)}). '
            'Sa valeur et son résultat s’afficheront dès que les cours seront mis à jour ; '
            'il n’est pas compté dans le total.'
        : '${enAttente.length} positions ont été achetées après la dernière séance connue '
            '(${Format.date(dateCours)}). Leur valeur et leur résultat s’afficheront dès que les cours '
            'seront mis à jour ; elles ne sont pas comptées dans le total.';
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.m, AppEspace.gouttiere, 0),
      child: TexteDiscret(texte),
    );
  }
}
