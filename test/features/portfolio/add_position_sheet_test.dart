import 'package:dartz/dartz.dart';
import 'package:financial_ai_advisor/core/errors/failure.dart';
import 'package:financial_ai_advisor/core/theme/app_theme.dart';
import 'package:financial_ai_advisor/features/market/domain/entities/market_entry.dart';
import 'package:financial_ai_advisor/features/market/domain/repositories/market_repository.dart';
import 'package:financial_ai_advisor/features/market/domain/usecases/get_market.dart';
import 'package:financial_ai_advisor/features/market/domain/usecases/rafraichir_cours.dart';
import 'package:financial_ai_advisor/features/portfolio/presentation/bloc/portfolio_bloc.dart';
import 'package:financial_ai_advisor/features/portfolio/presentation/bloc/portfolio_event.dart';
import 'package:financial_ai_advisor/features/portfolio/presentation/bloc/portfolio_state.dart';
import 'package:financial_ai_advisor/features/portfolio/presentation/widgets/add_position_sheet.dart';
import 'package:financial_ai_advisor/injection_container.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

class _Repo extends Mock implements MarketRepository {}

class _Bloc extends MockBloc<PortfolioEvent, PortfolioState> implements PortfolioBloc {}

void main() {
  late _Repo repo;
  late _Bloc bloc;

  setUpAll(() => initializeDateFormatting('fr_FR'));

  setUp(() {
    repo = _Repo();
    bloc = _Bloc();
    when(() => bloc.state).thenReturn(PortfolioLoading());
    when(() => repo.getMarket()).thenAnswer(
        (_) async => const Right([MarketEntry(symbol: 'PALM_CI', nom: 'PALM CI', cours: 7575, date: '2026-12-30')]));
    sl.registerSingleton(RafraichirCours(repo));
    sl.registerSingleton(GetMarket(repo));
  });

  tearDown(() => sl.reset());

  Future<void> ouvrir(WidgetTester tester) async {
    await tester.pumpWidget(BlocProvider<PortfolioBloc>.value(
      value: bloc,
      child: MaterialApp(
        theme: AppTheme.theme(),
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(onPressed: () => ouvrirAjoutPosition(context), child: const Text('Ouvrir')),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Ouvrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('relit les cours du jour avant de montrer le prix ; seule la quantité se saisit', (tester) async {
    when(() => repo.rafraichirCours()).thenAnswer((_) async => const Right('2026-12-30'));
    await ouvrir(tester);
    await tester.tap(find.text('PALM CI'));
    await tester.pumpAndSettle();

    verifyInOrder([() => repo.rafraichirCours(), () => repo.getMarket()]);
    expect(find.text('Cours actuel'), findsOneWidget);
    expect(find.textContaining('Aujourd’hui'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('source des cours en panne : les titres restent affichés', (tester) async {
    when(() => repo.rafraichirCours()).thenAnswer((_) async => const Left(ServerFailure(errorMessage: 'Indisponible')));
    await ouvrir(tester);
    expect(find.text('PALM CI'), findsOneWidget);
  });
}
