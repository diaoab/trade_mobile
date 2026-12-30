import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_color.dart';
import '../../../../injection_container.dart';
import '../../../onboarding/data/prise_en_main_service.dart';
import '../../../onboarding/presentation/pages/prise_en_main_page.dart';
import '../../../account/presentation/bloc/account_bloc.dart';
import '../../../alerts/presentation/bloc/alerts_bloc.dart';
import '../../../account/presentation/bloc/account_event.dart';
import '../../../account/presentation/pages/account_page.dart';
import '../../../auth/presentation/widgets/connexion_requise.dart';
import '../../../auth/presentation/widgets/compte_invite.dart';
import '../../../../core/widgets/app_ecran.dart';
import '../../../billing/presentation/bloc/billing_bloc.dart';
import '../../../market/domain/entities/cote.dart';
import '../../../market/presentation/bloc/cote_bloc.dart';
import '../../../market/presentation/bloc/market_bloc.dart';
import '../../../market/presentation/bloc/market_event.dart';
import '../../../market/presentation/bloc/market_state.dart';
import '../../../market/presentation/pages/market_page.dart';
import '../../../portfolio/presentation/bloc/portfolio_bloc.dart';
import '../../../portfolio/presentation/bloc/portfolio_event.dart';
import '../../../portfolio/presentation/pages/portfolio_page.dart';
import 'aujourdhui_page.dart';

/// Onglets Aujourd'hui, Marché, Portefeuille, Compte.
///
/// Leurs blocs vivent avec cette page, recréée à chaque connexion : rien du
/// compte précédent ne reste affiché.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => sl<CoteBloc>()),
          BlocProvider(create: (_) => sl<MarketBloc>()),
          BlocProvider(create: (_) => sl<AlertsBloc>()),
          BlocProvider(create: (_) => sl<PortfolioBloc>()),
          BlocProvider(create: (_) => sl<AccountBloc>()),
          BlocProvider(create: (_) => sl<BillingBloc>()),
        ],
        child: const _Onglets(),
      );
}

/// Chaque onglet se recharge quand on l'ouvre : les réglages ou le
/// portefeuille ont pu changer ailleurs.
class _Onglets extends StatefulWidget {
  const _Onglets();

  @override
  State<_Onglets> createState() => _OngletsState();
}

class _OngletsState extends State<_Onglets> {
  int _onglet = 0;

  late final bool _invite = estInvite(context);

  /// En démo, Portefeuille et Compte invitent à créer un compte.
  late final List<Widget> _pages = [
    AujourdhuiPage(onActualiser: _actualiser, onVoirMarche: () => _ouvrir(1)),
    MarketPage(onActualiser: _actualiser),
    if (_invite) ...const [_PortefeuilleInvite(), CompteInvite()] else ...const [PortfolioPage(), AccountPage()],
  ];

  @override
  void initState() {
    super.initState();
    _charger(0);
    _priseEnMain();
  }

  /// Premier lancement sur cet appareil : la prise en main, une seule fois.
  Future<void> _priseEnMain() async {
    final service = sl<PriseEnMainService>();
    if (await service.dejaVue() || !mounted) return;
    await ouvrirPriseEnMain(context, onTerminee: service.marquerVue);
  }

  void _ouvrir(int onglet) {
    setState(() => _onglet = onglet);
    _charger(onglet);
  }

  void _charger(int onglet) {
    switch (onglet) {
      case 0 || 1:
        _chargerCours();
      case 2 when !_invite:
        context.read<PortfolioBloc>().add(LoadPortfolio());
      case 3 when !_invite:
        context.read<AccountBloc>().add(LoadPreferences());
        context.read<BillingBloc>().add(LoadOffre());
    }
  }

  void _chargerCours() {
    context.read<CoteBloc>().add(LoadCote());
    _chargerComptes();
  }

  void _chargerComptes() {
    context.read<MarketBloc>().add(LoadMarket());
    if (_invite) return;
    context.read<PortfolioBloc>().add(LoadPortfolio());
    context.read<AlertsBloc>().add(LoadAlertes());
  }

  Future<void> _actualiser() async {
    final cote = context.read<CoteBloc>().recharger();
    _chargerComptes();
    await cote;
  }

  /// Cote déjà prise en compte par le marché et le portefeuille affichés.
  Cote? _coteVue;

  /// Lire la cote peut faire relire les cours du jour au serveur : ce qui a
  /// été chargé en même temps est alors déjà dépassé.
  void _coteLue(BuildContext context, CoteState etat) {
    if (etat is! CoteLoaded || etat.cote == _coteVue) return;
    final marche = context.read<MarketBloc>().state;
    final dejaAJour = _coteVue == null && marche is MarketLoaded && marche.derniereSeance == etat.cote.date;
    _coteVue = etat.cote;
    if (!dejaAJour) _chargerComptes();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return Scaffold(
      body: BlocListener<CoteBloc, CoteState>(
        listener: _coteLue,
        child: IndexedStack(index: _onglet, children: _pages),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(border: Border(top: BorderSide(color: c.separateur, width: 0.5))),
        child: NavigationBar(
          selectedIndex: _onglet,
          height: 62,
          onDestinationSelected: _ouvrir,
          destinations: const [
            NavigationDestination(icon: Icon(Icons.wb_sunny_outlined), selectedIcon: Icon(Icons.wb_sunny_rounded), label: 'Aujourd’hui'),
            NavigationDestination(icon: Icon(Icons.show_chart_rounded), selectedIcon: Icon(Icons.show_chart_rounded), label: 'Marché'),
            NavigationDestination(icon: Icon(Icons.donut_large_rounded), selectedIcon: Icon(Icons.donut_large_rounded), label: 'Portefeuille'),
            NavigationDestination(
                icon: Icon(Icons.person_outline_rounded), selectedIcon: Icon(Icons.person_rounded), label: 'Compte'),
          ],
        ),
      ),
    );
  }
}

class _PortefeuilleInvite extends StatelessWidget {
  const _PortefeuilleInvite();

  @override
  Widget build(BuildContext context) => const AppEcran(
        titre: 'Portefeuille',
        enfants: [
          ConnexionRequise(
            icone: Icons.pie_chart_outline,
            titre: 'Suivez vos placements',
            raison: 'enregistrer vos achats et suivre leur valeur, vos dividendes et votre résultat net de frais',
          ),
        ],
      );
}
