import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/signaux.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_typo.dart';
import '../../../../core/utils/format.dart';
import '../../../../core/widgets/ancre.dart';
import '../../../../core/widgets/app_bouton.dart';
import '../../../../core/widgets/app_ecran.dart';
import '../../../../core/widgets/app_section.dart';
import '../../../../core/widgets/etats.dart';
import '../../../../core/widgets/indicateurs.dart';
import '../../../../core/widgets/panneau.dart';
import '../../../analysis/presentation/pages/analysis_page.dart';
import '../../../analysis/presentation/widgets/simulateur_section.dart';
import '../../../auth/presentation/widgets/connexion_requise.dart';
import '../../../portfolio/presentation/bloc/portfolio_bloc.dart';
import '../../../portfolio/presentation/widgets/add_position_sheet.dart';
import '../../domain/entities/cote.dart';

/// Ouvre un titre de la BRVM : son analyse s'il est suivi par l'app, sinon
/// sa fiche. À appeler depuis l'accueil (utilise son portefeuille).
Future<void> ouvrirTitre(BuildContext context, TitreCote titre, {SectionAnalyse? section}) {
  final portefeuille = context.read<PortfolioBloc>();
  return Navigator.of(context).push(MaterialPageRoute(
    builder: (_) => BlocProvider.value(
      value: portefeuille,
      child: Builder(builder: (context) {
        void ajouter() => estInvite(context)
            ? demanderConnexion(context, raison: 'suivre la valeur de vos actions')
            : ouvrirAjoutPosition(context, titre: titre);
        return titre.analyse
            ? AnalysisPage(symbol: titre.symbol, section: section, onAjouter: ajouter)
            : TitrePage(titre: titre, simuler: section == SectionAnalyse.simulateur, onAjouter: ajouter);
      }),
    ),
  ));
}

/// Fiche d'un titre sans historique dans l'app : séance du jour et
/// simulateur, sans signal.
class TitrePage extends StatelessWidget {
  final TitreCote titre;
  final bool simuler;
  final VoidCallback onAjouter;
  const TitrePage({super.key, required this.titre, required this.onAjouter, this.simuler = false});

  @override
  Widget build(BuildContext context) {
    final t = titre;
    String montant(double? v) => v == null ? '—' : '${Format.nombre(v)} FCFA';
    return Scaffold(
      appBar: AppBar(toolbarHeight: 44),
      body: AppEcran(
        entete: [_Cours(titre: t)],
        enfants: [
          AppSection(
            titre: 'La séance',
            enfants: [
              GrilleStats(elements: [
                ElementStat('Ouverture', montant(t.ouverture)),
                ElementStat('Titres échangés', Format.nombre(t.volume)),
                ElementStat('Plus haut', montant(t.plusHaut)),
                ElementStat('Plus bas', montant(t.plusBas)),
              ]),
            ],
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.l, AppEspace.gouttiere, 0),
            child: TexteDiscret('Pas encore de signal pour ce titre : l’app n’a pas son historique de cours. '
                'Vous pouvez déjà l’ajouter à votre portefeuille et suivre sa valeur.'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.l, AppEspace.gouttiere, 0),
            child: AppBouton(libelle: 'Ajouter à mon portefeuille', onPressed: onAjouter),
          ),
          Ancre(
            actif: simuler,
            child: SimulateurSection(nom: t.nom, cours: t.cours, seance: t.date),
          ),
          const NotePied(kAvertissement),
        ],
      ),
    );
  }
}

class _Cours extends StatelessWidget {
  final TitreCote titre;
  const _Cours({required this.titre});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppEspace.gouttiere),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titre.nom, style: AppTypo.style(taille: 20, graisse: FontWeight.w600, couleur: c.texte)),
          GrandMontant(Format.nombre(titre.cours)),
          Text.rich(
            TextSpan(children: [
              TextSpan(text: Format.pourcentage(titre.variation)),
              TextSpan(
                  text: '  séance du ${Format.date(titre.date)}', style: AppTypo.style(taille: 15, couleur: c.texteMoyen)),
            ]),
            style: AppTypo.style(taille: 15, graisse: FontWeight.w700, couleur: c.variation(titre.variation), tabulaire: true),
          ),
        ],
      ),
    );
  }
}
