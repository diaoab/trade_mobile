import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/signaux.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_typo.dart';
import '../../../../core/widgets/app_bouton.dart';
import '../../../../core/widgets/jauge_score.dart';
import '../../../../core/widgets/panneau.dart';

/// Ouvre la prise en main en plein écran ; [onTerminee] est appelé à la
/// fermeture (bouton ou « Passer »).
Future<void> ouvrirPriseEnMain(BuildContext context, {VoidCallback? onTerminee}) async {
  await Navigator.of(context).push(MaterialPageRoute(
    fullscreenDialog: true,
    builder: (_) => const PriseEnMainPage(),
  ));
  onTerminee?.call();
}

class _Etape {
  final String titre;
  final String texte;
  final Widget illustration;
  const _Etape({required this.titre, required this.texte, required this.illustration});
}

/// Quatre écrans au premier lancement : ce qu'est un signal, comment le
/// lire, comment suivre ses titres, et ce que l'app n'est pas.
class PriseEnMainPage extends StatefulWidget {
  const PriseEnMainPage({super.key});

  @override
  State<PriseEnMainPage> createState() => _PriseEnMainPageState();
}

class _PriseEnMainPageState extends State<PriseEnMainPage> {
  final _pages = PageController();
  int _index = 0;

  static const _etapes = [
    _Etape(
      titre: 'Un signal par titre',
      texte: 'Chaque soir, l’app lit plusieurs indicateurs boursiers sur les titres de la BRVM '
          'et résume la situation de chacun en un mot.',
      illustration: _Signaux(),
    ),
    _Etape(
      titre: 'Un score de 0 à 100',
      texte: 'Sous 45 : Vente. De 45 à 70 : Conserver. À partir de 70 : Achat. '
          'Le score est lissé sur plusieurs séances : il ne change pas de signal sur un seul jour agité. '
          'Touchez un titre pour voir le détail de chaque indicateur.',
      illustration: _Score(),
    ),
    _Etape(
      titre: 'Suivez vos titres',
      texte: 'Touchez l’étoile d’un titre pour le mettre en favori. Ajoutez vos achats dans Portefeuille. '
          'La cloche vous prévient quand le signal d’un de vos titres change ou qu’un dividende approche.',
      illustration: _Suivi(),
    ),
    _Etape(
      titre: 'Une aide, pas un conseil',
      texte: 'Les signaux sont calculés automatiquement et restent expérimentaux. Ils ne constituent pas '
          'un conseil en investissement : la décision d’acheter ou de vendre vous appartient.',
      illustration: _Icone(Icons.balance_rounded),
    ),
  ];

  bool get _derniere => _index == _etapes.length - 1;

  void _suivant() {
    if (_derniere) {
      Navigator.of(context).pop();
    } else {
      _pages.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Heure et batterie en blanc sur le panneau lagune.
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: _etapes.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => _PageEtape(etape: _etapes[i], onPasser: () => Navigator.of(context).pop()),
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _etapes.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: i == _index ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == _index ? c.encre : c.separateur,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.xl, AppEspace.gouttiere, AppEspace.l),
                child: SizedBox(
                  width: double.infinity,
                  child: AppBouton(libelle: _derniere ? 'Commencer' : 'Suivant', onPressed: _suivant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Illustration sur panneau lagune en haut, texte dessous.
class _PageEtape extends StatelessWidget {
  final _Etape etape;
  final VoidCallback onPasser;
  const _PageEtape({required this.etape, required this.onPasser});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 5,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(AppRayon.feuille)),
            child: Panneau(
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: onPasser,
                        child: Text('Passer',
                            style: AppTypo.style(taille: 16, graisse: FontWeight.w600, couleur: AppColor.surPanneau.texteMoyen)),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(32, 0, 32, AppEspace.xl),
                          child: etape.illustration,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(AppEspace.xl, AppEspace.xl, AppEspace.xl, AppEspace.m),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(etape.titre,
                    style: AppTypo.style(taille: 30, graisse: FontWeight.w700, couleur: c.texte, interlettre: -0.9)),
                const SizedBox(height: AppEspace.m),
                Text(etape.texte, style: AppTypo.style(taille: 17, couleur: c.texteMoyen, hauteur: 1.45)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Les trois signaux, en grand.
class _Signaux extends StatelessWidget {
  const _Signaux();

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final s in Signal.values)
          Text(s.libelle,
              style: AppTypo.style(taille: 50, graisse: FontWeight.w700, couleur: s.couleur(c), interlettre: -1.8, hauteur: 1.25)),
      ],
    );
  }
}

class _Score extends StatelessWidget {
  const _Score();

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('76',
              style: AppTypo.style(
                  taille: 92, graisse: FontWeight.w700, couleur: context.couleurs.texte, interlettre: -4, hauteur: 1.1)),
          const SizedBox(height: AppEspace.l),
          const JaugeScore(score: 76, signal: Signal.achat),
        ],
      );
}

class _Suivi extends StatelessWidget {
  const _Suivi();

  @override
  Widget build(BuildContext context) => const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _Icone(Icons.star_rounded),
          SizedBox(width: AppEspace.l),
          _Icone(Icons.notifications_rounded),
        ],
      );
}

class _Icone extends StatelessWidget {
  final IconData icone;
  const _Icone(this.icone);

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Container(
      width: 116,
      height: 116,
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(34)),
      child: Icon(icone, size: 60, color: c.encre),
    );
  }
}
