import 'package:financial_ai_advisor/core/theme/app_theme.dart';
import 'package:financial_ai_advisor/core/widgets/indicateurs.dart';
import 'package:financial_ai_advisor/features/analysis/data/models/analysis_model.dart';
import 'package:financial_ai_advisor/features/analysis/presentation/widgets/signal_panel.dart';
import 'package:financial_ai_advisor/features/market/data/models/market_entry_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr_FR'));

  const trou = {'from': '2025-12-31', 'to': '2026-11-17', 'sessions_left': 60};

  testWidgets('cours manquants : « Historique incomplet » à la place du signal', (tester) async {
    final titre = MarketEntryModel.fromJson(
        {'symbol': 'PALM_CI', 'name': 'PALM CI', 'close': 7500, 'decision': null, 'incomplete': trou});
    final analyse = AnalysisModel.fromJson({
      'symbol': 'PALM_CI',
      'name': 'PALM CI',
      'close': 7500,
      'incomplete': trou,
      'result': {'decision': null, 'score': null, 'details': []},
      'ml': {'probability_up': null, 'counted': false},
      'chart': {'dates': []},
    });
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.theme(),
      home: Scaffold(
        body: Column(children: [
          SignalTag(decision: titre.decision, incomplet: titre.incomplet != null),
          CarteHistoriqueIncomplet(trou: analyse.incomplet!),
        ]),
      ),
    ));
    expect(find.text('Historique incomplet'), findsNWidgets(2));
    expect(find.textContaining('Il manque les cours entre le'), findsOneWidget);
  });

  test('historique complet : rien n’est masqué', () {
    final titre = MarketEntryModel.fromJson({'symbol': 'X', 'name': 'X', 'close': 1, 'decision': 'ACHETER', 'incomplete': null});
    expect(titre.incomplet, isNull);
    expect(titre.decision, 'ACHETER');
  });
}
