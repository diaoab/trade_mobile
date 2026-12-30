import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/signaux.dart';
import '../../../../core/routes/app_router.dart';
import '../../../../core/theme/app_color.dart';
import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/theme/app_typo.dart';
import '../../../../core/widgets/app_bouton.dart';
import '../../../../core/widgets/app_champ_texte.dart';
import '../../../../core/widgets/app_ecran.dart';
import '../../../../core/widgets/etats.dart';
import '../../../../core/widgets/panneau.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Connexion, création de compte, ou entrée en démo sans compte.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  late bool _creation;

  @override
  void initState() {
    super.initState();
    final etat = context.read<AuthBloc>().state;
    _creation = etat is Unauthenticated && etat.creation;
  }

  @override
  void dispose() {
    _email.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  bool get _complet => _email.text.trim().isNotEmpty && _motDePasse.text.isNotEmpty;

  void _soumettre() {
    if (!_complet) return;
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(LoginRequested(email: _email.text, motDePasse: _motDePasse.text, creation: _creation));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Scaffold(
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final enCours = state is AuthLoading;
          return AutofillGroup(
            child: AppEcran(
              entete: const [_Accueil()],
              enfants: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.m, AppEspace.gouttiere, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        _Bascule(
                          creation: _creation,
                          onChange: enCours ? null : (creation) => setState(() => _creation = creation),
                        ),
                        const SizedBox(height: AppEspace.xl),
                        AppChampTexte(
                          libelle: 'Adresse e-mail',
                          controller: _email,
                          icone: Icons.mail_outline,
                          indication: 'vous@exemple.com',
                          clavier: TextInputType.emailAddress,
                          autofill: const [AutofillHints.email],
                          onChanged: (_) => setState(() {}),
                        ),
                        const SizedBox(height: 18),
                        AppChampTexte(
                          libelle: 'Mot de passe',
                          controller: _motDePasse,
                          icone: Icons.lock_outline,
                          motDePasse: true,
                          indication: _creation ? '8 caractères minimum' : null,
                          autofill: [_creation ? AutofillHints.newPassword : AutofillHints.password],
                          onSubmitted: (_) => _soumettre(),
                          onChanged: (_) => setState(() {}),
                        ),
                        if (!_creation)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Padding(
                              padding: const EdgeInsets.only(top: AppEspace.xs),
                              child: AppLien(
                                libelle: 'Mot de passe oublié ?',
                                couleur: c.texteMoyen,
                                onPressed: enCours
                                    ? null
                                    : () =>
                                          Navigator.of(context)
                                              .pushNamed(AppRouter.resetPasswordRoute, arguments: _email.text.trim()),
                              ),
                            ),
                          ),
                        if (state is Unauthenticated && state.erreur != null)
                          Padding(
                            padding: const EdgeInsets.only(top: AppEspace.m),
                            child: _Erreur(state.erreur!),
                          ),
                        const SizedBox(height: AppEspace.l),
                        AppBouton(
                          libelle: _creation ? 'Créer mon compte' : 'Se connecter',
                          enChargement: enCours,
                          onPressed: _complet ? _soumettre : null,
                        ),
                        const SizedBox(height: AppEspace.m),
                        AppBouton(
                          libelle: 'Découvrir sans compte',
                          secondaire: true,
                          onPressed: enCours ? null : () => context.read<AuthBloc>().add(ContinuerSansCompte()),
                        ),
                        const SizedBox(height: AppEspace.s),
                        Text(
                          'Démo du marché et des analyses, en lecture seule.',
                          textAlign: TextAlign.center,
                          style: AppTypo.style(taille: 13, couleur: c.texteFaible),
                        ),
                    ],
                  ),
                ),
                const NotePied(kAvertissement),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Panneau de tête : la marque, la promesse, et une courbe d'un bord à l'autre.
class _Accueil extends StatelessWidget {
  const _Accueil();

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, AppEspace.l, AppEspace.gouttiere, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Logo(taille: 36),
                const SizedBox(width: AppEspace.m),
                Expanded(
                  child: Text('Financial AI Advisor',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypo.style(taille: 16, graisse: FontWeight.w600, couleur: c.texte)),
                ),
              ]),
              const SizedBox(height: AppEspace.xl),
              Text('La BRVM,\nlue pour vous.',
                  style: AppTypo.style(taille: 40, graisse: FontWeight.w700, couleur: c.texte, interlettre: -1.4, hauteur: 1.05)),
              const SizedBox(height: AppEspace.m),
              Text('Un signal clair par titre chaque soir, votre portefeuille et vos dividendes au même endroit.',
                  style: AppTypo.style(taille: 16, couleur: c.texteMoyen, hauteur: 1.4)),
            ],
          ),
        ),
        SizedBox(height: 72, child: CustomPaint(painter: _CourbeAccueil(c.encre))),
      ],
    );
  }
}

/// Forme décorative, pas des cours réels.
class _CourbeAccueil extends CustomPainter {
  final Color couleur;
  _CourbeAccueil(this.couleur);

  static const _points = [0.86, 0.78, 0.84, 0.66, 0.72, 0.58, 0.68, 0.5, 0.56, 0.36, 0.44, 0.24, 0.3, 0.12];

  @override
  void paint(Canvas canvas, Size size) {
    final pas = size.width / (_points.length - 1);
    final courbe = Path()..moveTo(0, size.height * _points.first);
    for (var i = 1; i < _points.length; i++) {
      courbe.lineTo(pas * i, size.height * _points[i]);
    }
    canvas.drawPath(
      courbe,
      Paint()
        ..color = couleur
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CourbeAccueil old) => old.couleur != couleur;
}

/// Choix Connexion / Créer un compte, en pastille.
class _Bascule extends StatelessWidget {
  final bool creation;
  final ValueChanged<bool>? onChange;
  const _Bascule({required this.creation, this.onChange});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    Widget option(String libelle, bool valeur) {
      final actif = creation == valeur;
      return Expanded(
        child: Semantics(
          button: true,
          selected: actif,
          child: GestureDetector(
            onTap: onChange == null ? null : () => onChange!(valeur),
            behavior: HitTestBehavior.opaque,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(vertical: 11),
              decoration: BoxDecoration(
                color: actif ? c.fond : Colors.transparent,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Text(
                libelle,
                textAlign: TextAlign.center,
                style: AppTypo.style(taille: 15, graisse: FontWeight.w600, couleur: actif ? c.texte : c.texteMoyen),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.surface, borderRadius: BorderRadius.circular(14)),
      child: Row(children: [option('Connexion', false), option('Créer un compte', true)]),
    );
  }
}

class _Erreur extends StatelessWidget {
  final String message;
  const _Erreur(this.message);

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Container(
      padding: const EdgeInsets.all(AppEspace.m),
      decoration: BoxDecoration(color: c.baisse.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(12)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 18, color: c.baisse),
          const SizedBox(width: AppEspace.s),
          Expanded(
            child: Text(message, style: AppTypo.style(taille: 14, couleur: c.baisse, hauteur: 1.4)),
          ),
        ],
      ),
    );
  }
}
