import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/routes/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_bouton.dart';
import '../../../../core/widgets/app_champ_texte.dart';
import '../../../../core/widgets/confirmation_dialog.dart';
import '../../../../core/widgets/etats.dart';
import '../../../../core/widgets/feuille.dart';
import '../../domain/entities/portfolio.dart';
import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_event.dart';
import '../bloc/portfolio_state.dart';
import 'add_position_sheet.dart' show LigneMontant;

/// Détail d'une ligne du portefeuille : résultat, vente, analyse, suppression.
Future<void> ouvrirPosition(BuildContext context, Position position) {
  final bloc = context.read<PortfolioBloc>();
  final navigateur = Navigator.of(context);
  return ouvrirFeuille(
    context,
    (feuille) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: AppEspace.l),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TitreFeuille(position.nom, fermer: 'Fermer'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppEspace.gouttiere),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ..._detail(feuille, position),
                  const SizedBox(height: AppEspace.l),
                  AppBouton(
                    libelle: 'Enregistrer une vente',
                    onPressed: () {
                      navigateur.pop();
                      ouvrirFeuille(context, (_) => BlocProvider.value(value: bloc, child: _Vente(position: position)));
                    },
                  ),
                  if (position.analyse) ...[
                    const SizedBox(height: AppEspace.s),
                    AppBouton(
                      libelle: 'Voir l’analyse',
                      secondaire: true,
                      onPressed: () {
                        navigateur.pop();
                        navigateur.pushNamed(AppRouter.analyseRoute, arguments: position.symbol);
                      },
                    ),
                  ],
                  const SizedBox(height: AppEspace.m),
                  Center(
                    child: AppLien(
                      libelle: 'Supprimer cette ligne',
                      couleur: feuille.couleurs.baisse,
                      onPressed: () async {
                        final ok = await confirmer(
                          feuille,
                          titre: 'Supprimer cette ligne ?',
                          message: 'À utiliser pour une erreur de saisie. Si vous avez vendu ces actions, enregistrez plutôt une vente : '
                              'votre résultat sera conservé.',
                          libelleOk: 'Supprimer',
                          danger: true,
                        );
                        if (!ok) return;
                        bloc.add(PositionDeleted(position.id));
                        navigateur.pop();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

List<Widget> _detail(BuildContext context, Position p) {
  final c = context.couleurs;
  final v = p.valorisation;
  return [
    LigneMontant('Actions détenues', Format.nombre(p.quantite)),
    LigneMontant('Prix d’achat', '${Format.nombre(p.prixAchat)} FCFA'),
    LigneMontant('Date d’achat', Format.date(p.dateAchat)),
    if (p.cours != null) LigneMontant('Dernier cours, le ${Format.dateProche(p.dateCours)}', '${Format.nombre(p.cours)} FCFA'),
    if (v != null) ...[
      LigneMontant('Valeur', '${Format.nombre(v.valeur)} FCFA'),
      if (p.seanceMontant != null)
        LigneMontant('Sur la séance', '${Format.signe(p.seanceMontant)} FCFA', couleur: c.variation(p.seanceMontant)),
      if (p.analyse) LigneMontant('Dividendes perçus', '${Format.nombre(v.dividendes)} FCFA'),
      LigneMontant('Frais estimés', '${Format.nombre(v.frais)} FCFA'),
      LigneMontant('Résultat net', '${Format.signe(v.net)} FCFA (${Format.pourcentage(v.netPct)})', couleur: c.variation(v.net)),
      if (!p.analyse) const TexteDiscret('Les dividendes de ce titre ne sont pas encore connus de l’app.'),
    ],
  ];
}

/// Formulaire de vente : tout est proposé au dernier cours, aujourd'hui.
class _Vente extends StatefulWidget {
  final Position position;
  const _Vente({required this.position});

  @override
  State<_Vente> createState() => _VenteState();
}

class _VenteState extends State<_Vente> {
  static String _saisie(double v) => Format.nombre(v, decimales: v % 1 == 0 ? 0 : 2);

  late final _quantite = TextEditingController(text: _saisie(widget.position.quantite));
  late final _prix = TextEditingController(text: widget.position.cours == null ? '' : _saisie(widget.position.cours!));
  late final int _ventesAvant;
  DateTime _date = DateTime.now();
  bool _envoi = false;

  @override
  void initState() {
    super.initState();
    final etat = context.read<PortfolioBloc>().state;
    _ventesAvant = etat is PortfolioLoaded ? etat.ajouts : 0;
  }

  @override
  void dispose() {
    _quantite.dispose();
    _prix.dispose();
    super.dispose();
  }

  double get _nombre => Format.lireNombre(_quantite.text) ?? 0;
  double get _prixVente => Format.lireNombre(_prix.text) ?? 0;
  bool get _trop => _nombre > widget.position.quantite;

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final p = widget.position;
    final gain = (_prixVente - p.prixAchat) * _nombre;
    const nombre = TextInputType.numberWithOptions(decimal: true);
    return BlocListener<PortfolioBloc, PortfolioState>(
      listener: (context, state) {
        if (state is! PortfolioLoaded) return;
        if (state.ajouts > _ventesAvant) {
          Navigator.of(context).pop();
        } else if (state.erreurAction != null) {
          setState(() => _envoi = false);
        }
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.only(bottom: AppEspace.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TitreFeuille('Vendre ${p.nom}'),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppEspace.gouttiere),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppChampTexte(
                              libelle: 'Quantité vendue',
                              controller: _quantite,
                              clavier: nombre,
                              onChanged: (_) => setState(() {})),
                        ),
                        const SizedBox(width: AppEspace.m),
                        Expanded(
                          child: AppChampTexte(
                              libelle: 'Prix de vente',
                              indication: 'FCFA',
                              controller: _prix,
                              clavier: nombre,
                              onChanged: (_) => setState(() {})),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppEspace.l),
                    ChampDate(
                      libelle: 'Date de vente',
                      date: _date,
                      premiere: DateTime.parse(p.dateAchat),
                      onChanged: (d) => setState(() => _date = d),
                    ),
                    const SizedBox(height: AppEspace.m),
                    if (_nombre > 0 && _prixVente > 0 && !_trop) ...[
                      LigneMontant('Montant de la vente', '${Format.nombre(_nombre * _prixVente)} FCFA'),
                      LigneMontant('Gain ou perte, hors frais', '${Format.signe(gain)} FCFA', couleur: c.variation(gain)),
                    ],
                  ],
                ),
              ),
              if (_trop) MessageErreur('Vous détenez ${Format.nombre(p.quantite)} actions sur cette ligne.'),
              BlocBuilder<PortfolioBloc, PortfolioState>(
                builder: (context, state) => MessageErreur(state is PortfolioLoaded && !_envoi ? state.erreurAction : null),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.m, AppEspace.gouttiere, 0),
                child: AppBouton(
                  libelle: 'Enregistrer la vente',
                  enChargement: _envoi,
                  onPressed: _nombre > 0 && _prixVente > 0 && !_trop
                      ? () {
                          setState(() => _envoi = true);
                          context.read<PortfolioBloc>().add(PositionVendue(
                              NouvelleVente(positionId: p.id, quantite: _nombre, prix: _prixVente, date: _date)));
                        }
                      : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
