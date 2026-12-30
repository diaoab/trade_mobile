import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_typo.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/app_bouton.dart';
import '../../../../core/widgets/app_champ_texte.dart';
import '../../../../core/widgets/etats.dart';
import '../../../../core/widgets/feuille.dart';
import '../../../../core/widgets/indicateurs.dart';
import '../../../market/domain/entities/cote.dart';
import '../../../market/presentation/widgets/choix_titre.dart';
import '../../domain/entities/portfolio.dart';
import '../bloc/portfolio_bloc.dart';
import '../bloc/portfolio_event.dart';
import '../bloc/portfolio_state.dart';

/// Ouverture de la BRVM : aucun achat ne peut la précéder.
final kOuvertureBrvm = DateTime(1998, 9, 16);

/// Ouvre le formulaire d'ajout d'une ligne, avec [titre] déjà choisi s'il est
/// donné.
Future<void> ouvrirAjoutPosition(BuildContext context, {TitreCote? titre}) {
  final bloc = context.read<PortfolioBloc>();
  return ouvrirFeuille(context, (_) => BlocProvider.value(value: bloc, child: _AjoutPosition(titre: titre)));
}

class _AjoutPosition extends StatefulWidget {
  final TitreCote? titre;
  const _AjoutPosition({this.titre});

  @override
  State<_AjoutPosition> createState() => _AjoutPositionState();
}

class _AjoutPositionState extends State<_AjoutPosition> {
  final _quantite = TextEditingController();
  final _prix = TextEditingController();
  late final int _ajoutsAvant;
  late TitreCote? _titre = widget.titre;

  /// Titre déjà détenu (prix et date réels) ou achat du jour, au cours actuel.
  bool _dejaDetenu = true;
  DateTime? _date;
  bool _envoi = false;

  @override
  void initState() {
    super.initState();
    final etat = context.read<PortfolioBloc>().state;
    _ajoutsAvant = etat is PortfolioLoaded ? etat.ajouts : 0;
  }

  @override
  void dispose() {
    _quantite.dispose();
    _prix.dispose();
    super.dispose();
  }

  double get _nombre => Format.lireNombre(_quantite.text) ?? 0;
  double get _prixAchat => _dejaDetenu ? Format.lireNombre(_prix.text) ?? 0 : _titre?.cours ?? 0;

  bool get _complet => _titre != null && _nombre > 0 && (!_dejaDetenu || (_prixAchat > 0 && _date != null));

  Future<void> _choisir() async {
    final choix = await choisirTitre(context);
    if (choix != null && mounted) setState(() => _titre = choix);
  }

  void _ajouter() {
    setState(() => _envoi = true);
    context.read<PortfolioBloc>().add(PositionAdded(NouvellePosition(
          symbol: _titre!.symbol,
          quantite: _nombre,
          prixAchat: _dejaDetenu ? _prixAchat : null,
          dateAchat: _dejaDetenu ? _date : null,
        )));
  }

  @override
  Widget build(BuildContext context) {
    const nombre = TextInputType.numberWithOptions(decimal: true);
    return BlocListener<PortfolioBloc, PortfolioState>(
      listener: (context, state) {
        if (state is! PortfolioLoaded) return;
        if (state.ajouts > _ajoutsAvant) {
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
              const TitreFeuille('Ajouter une action'),
              Segmente<bool>(
                options: const [true, false],
                valeur: _dejaDetenu,
                onChanged: (v) => setState(() => _dejaDetenu = v),
                libelle: (v) => v ? 'Je la possède déjà' : 'Je l’achète aujourd’hui',
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.l, AppEspace.gouttiere, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ChampChoix(libelle: 'Titre', valeur: _titre?.nom, indication: 'Choisir un titre de la BRVM', onTap: _choisir),
                    const SizedBox(height: AppEspace.l),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppChampTexte(
                              libelle: 'Quantité', controller: _quantite, clavier: nombre, onChanged: (_) => setState(() {})),
                        ),
                        if (_dejaDetenu) ...[
                          const SizedBox(width: AppEspace.m),
                          Expanded(
                            child: AppChampTexte(
                                libelle: 'Prix payé par action',
                                indication: 'FCFA',
                                controller: _prix,
                                clavier: nombre,
                                onChanged: (_) => setState(() {})),
                          ),
                        ],
                      ],
                    ),
                    if (_dejaDetenu) ...[
                      const SizedBox(height: AppEspace.l),
                      ChampDate(
                        libelle: 'Date d’achat',
                        date: _date,
                        premiere: kOuvertureBrvm,
                        onChanged: (d) => setState(() => _date = d),
                      ),
                    ],
                    const SizedBox(height: AppEspace.l),
                    if (_titre != null) _Apercu(titre: _titre!, quantite: _nombre, prix: _prixAchat, dejaDetenu: _dejaDetenu),
                  ],
                ),
              ),
              BlocBuilder<PortfolioBloc, PortfolioState>(
                builder: (context, state) =>
                    MessageErreur(state is PortfolioLoaded && _envoi == false ? state.erreurAction : null),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.l, AppEspace.gouttiere, 0),
                child: AppBouton(libelle: 'Ajouter au portefeuille', enChargement: _envoi, onPressed: _complet ? _ajouter : null),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ce que donne la saisie, avant de l'enregistrer.
class _Apercu extends StatelessWidget {
  final TitreCote titre;
  final double quantite;
  final double prix;
  final bool dejaDetenu;
  const _Apercu({required this.titre, required this.quantite, required this.prix, required this.dejaDetenu});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    final gain = (titre.cours - prix) * quantite;
    final chiffrable = quantite > 0 && prix > 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(AppRayon.xl)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LigneMontant('Cours actuel', '${Format.nombre(titre.cours)} FCFA'),
          if (chiffrable) LigneMontant(dejaDetenu ? 'Vous avez payé' : 'Montant, hors frais', '${Format.nombre(prix * quantite)} FCFA'),
          if (chiffrable && dejaDetenu) ...[
            LigneMontant('Valeur aujourd’hui', '${Format.nombre(titre.cours * quantite)} FCFA'),
            LigneMontant('Gain ou perte, hors frais', '${Format.signe(gain)} FCFA', couleur: c.variation(gain)),
          ],
          const SizedBox(height: 4),
          Text(
              dejaDetenu
                  ? 'Cours de la séance du ${Format.date(titre.date)}.'
                  : 'L’achat est enregistré au cours actuel et daté d’aujourd’hui.',
              style: AppTypo.style(taille: 13, hauteur: 1.35, couleur: c.texteFaible)),
        ],
      ),
    );
  }
}

/// Libellé à gauche, montant à droite.
class LigneMontant extends StatelessWidget {
  final String libelle;
  final String valeur;
  final Color? couleur;
  const LigneMontant(this.libelle, this.valeur, {super.key, this.couleur});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: Text(libelle, style: AppTypo.style(taille: 15, couleur: c.texteMoyen))),
        const SizedBox(width: AppEspace.m),
        Text(valeur, style: AppTypo.style(taille: 15, graisse: FontWeight.w600, couleur: couleur ?? c.texte, tabulaire: true)),
      ]),
    );
  }
}
