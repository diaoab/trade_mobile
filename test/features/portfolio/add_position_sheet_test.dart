import 'package:bloc_test/bloc_test.dart';
import 'package:dartz/dartz.dart';
import 'package:financial_ai_advisor/core/errors/failure.dart';
import 'package:financial_ai_advisor/core/theme/app_theme.dart';
import 'package:financial_ai_advisor/features/market/domain/entities/cote.dart';
import 'package:financial_ai_advisor/features/market/domain/repositories/market_repository.dart';
import 'package:financial_ai_advisor/features/market/domain/usecases/get_cote.dart';
import 'package:financial_ai_advisor/features/portfolio/domain/entities/portfolio.dart';
import 'package:financial_ai_advisor/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:financial_ai_advisor/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:financial_ai_advisor/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:financial_ai_advisor/features/portfolio/presentation/widgets/add_position_sheet.dart';
import 'package:financial_ai_advisor/features/portfolio/presentation/widgets/position_sheet.dart';
import 'package:financial_ai_advisor/injection_container.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

class _Repo extends Mock implements MarketRepository {}

class _Bloc extends MockBloc<PortfolioEvent, PortfolioState> implements PortfolioBloc {}

const _position = Position(
    id: 7, symbol: 'SNTS', nom: 'SONATEL', quantite: 1200, prixAchat: 15000, dateAchat: '2024-03-09', cours: 25000);

void main() {
  late _Repo repo;
  late _Bloc bloc;

  setUpAll(() async {
    await initializeDateFormatting('fr_FR');
    registerFallbackValue(PositionDeleted(0));
  });

  setUp(() {
    repo = _Repo();
    bloc = _Bloc();
    when(() => bloc.state).thenReturn(PortfolioLoading());
    when(() => repo.getCote()).thenAnswer((_) async => const Right(Cote(date: '2026-12-30', titres: [
          TitreCote(symbol: 'PALM_CI', nom: 'PALM CI', cours: 7575, date: '2026-12-30', analyse: true),
          TitreCote(symbol: 'SNTS', code: 'SNTS', nom: 'SONATEL', cours: 25000, date: '2026-12-30'),
        ])));
    sl.registerSingleton(GetCote(repo));
  });

  tearDown(() => sl.reset());

  Future<void> ouvrir(WidgetTester tester, void Function(BuildContext) action) async {
    tester.view.physicalSize = const Size(1200, 2600);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(BlocProvider<PortfolioBloc>.value(
      value: bloc,
      child: MaterialApp(
        theme: AppTheme.theme(),
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Scaffold(
          body: Builder(builder: (context) => TextButton(onPressed: () => action(context), child: const Text('Ouvrir'))),
        ),
      ),
    ));
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
  }

  Future<void> choisirSonatel(WidgetTester tester) async {
    await tester.tap(find.text('Choisir un titre de la BRVM'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'sona');
    await tester.pumpAndSettle();
    expect(find.text('PALM CI'), findsNothing);
    await tester.tap(find.text('SONATEL'));
    await tester.pumpAndSettle();
  }

  PortfolioEvent envoye() => verify(() => bloc.add(captureAny())).captured.single as PortfolioEvent;

  testWidgets('titre déjà détenu : prix et date réels exigés puis envoyés', (tester) async {
    await ouvrir(tester, (c) => ouvrirAjoutPosition(c));
    await choisirSonatel(tester);
    await tester.enterText(find.byType(TextField).at(0), '10');
    await tester.enterText(find.byType(TextField).at(1), '15 000');
    await tester.pumpAndSettle();

    // Sans date, rien ne part.
    await tester.tap(find.text('Ajouter au portefeuille'));
    verifyNever(() => bloc.add(any()));

    await tester.tap(find.text('Choisir'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.textContaining('100'), findsWidgets);

    await tester.tap(find.text('Ajouter au portefeuille'));
    final saisie = (envoye() as PositionAdded).position;
    expect((saisie.symbol, saisie.quantite, saisie.prixAchat), ('SNTS', 10.0, 15000.0));
    expect(saisie.dateAchat, isNotNull);
  });

  testWidgets('achat du jour : seule la quantité se saisit', (tester) async {
    await ouvrir(tester, (c) => ouvrirAjoutPosition(c));
    await tester.tap(find.text('Je l’achète aujourd’hui'));
    await tester.pumpAndSettle();
    await choisirSonatel(tester);
    expect(find.byType(TextField), findsOneWidget);
    await tester.enterText(find.byType(TextField), '2');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ajouter au portefeuille'));
    expect((envoye() as PositionAdded).position, const NouvellePosition(symbol: 'SNTS', quantite: 2));
  });

  testWidgets('cote indisponible : le message s’affiche', (tester) async {
    when(() => repo.getCote()).thenAnswer((_) async => const Left(ServerFailure(errorMessage: 'Indisponible')));
    await ouvrir(tester, (c) => ouvrirAjoutPosition(c));
    await tester.tap(find.text('Choisir un titre de la BRVM'));
    await tester.pumpAndSettle();
    expect(find.text('Indisponible'), findsOneWidget);
  });

  testWidgets('vente : préremplie avec toute la ligne, au dernier cours', (tester) async {
    await ouvrir(tester, (c) => ouvrirPosition(c, _position));
    await tester.tap(find.text('Enregistrer une vente'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer la vente'));
    final vente = (envoye() as PositionVendue).vente;
    expect((vente.positionId, vente.quantite, vente.prix), (7, 1200.0, 25000.0));
  });

  testWidgets('vente : impossible de vendre plus que la ligne', (tester) async {
    await ouvrir(tester, (c) => ouvrirPosition(c, _position));
    await tester.tap(find.text('Enregistrer une vente'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, '1201');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Enregistrer la vente'));
    verifyNever(() => bloc.add(any()));
    expect(find.textContaining('Vous détenez'), findsOneWidget);
  });
}
