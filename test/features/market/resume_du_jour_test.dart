import 'package:financial_ai_advisor/features/market/data/models/market_entry_model.dart';
import 'package:financial_ai_advisor/features/market/domain/entities/market_entry.dart';
import 'package:financial_ai_advisor/features/market/domain/entities/resume_du_jour.dart';
import 'package:flutter_test/flutter_test.dart';

MarketEntry titre(
  String symbol, {
  String? decision,
  String? avant,
  double? variation,
  Dividende? dividende,
  String date = '2026-11-16',
}) =>
    MarketEntry(
      symbol: symbol,
      nom: symbol.replaceAll('_', ' '),
      cours: 1000,
      variation: variation,
      date: date,
      decision: decision,
      decisionPrecedente: avant,
      dividende: dividende,
    );

void main() {
  test('lit le signal de la séance précédente', () {
    final t = MarketEntryModel.fromJson({
      'symbol': 'PALM_CI',
      'name': 'PALM CI',
      'close': 8100,
      'decision': 'ACHETER',
      'previous_decision': 'CONSERVER',
    });
    expect(t.decisionPrecedente, 'CONSERVER');
  });

  test('ne retient que les signaux qui ont changé', () {
    final r = ResumeDuJour.calculer([
      titre('PALM_CI', decision: 'ACHETER', avant: 'CONSERVER'),
      titre('BIBI_CI', decision: 'VENDRE', avant: 'VENDRE'),
      titre('TOTAL_CI', decision: 'VENDRE'),
    ]);
    expect(r.bascules, [const BasculeSignal(symbol: 'PALM_CI', nom: 'PALM CI', avant: 'CONSERVER', apres: 'ACHETER')]);
  });

  test('dividendes dans les 30 jours, du plus proche au plus lointain', () {
    Dividende div(int jours) =>
        Dividende(dateButoir: '2026-12-01', detachement: '2026-12-03', montant: 500, joursRestants: jours);
    final r = ResumeDuJour.calculer([
      titre('A', dividende: div(20)),
      titre('B', dividende: div(3)),
      titre('C', dividende: div(45)),
    ]);
    expect(r.dividendes.map((d) => d.symbol), ['B', 'A']);
  });

  test('les autres faits, sans répéter le changement de signal', () {
    final r = ResumeDuJour.calculer([
      const MarketEntry(symbol: 'A', nom: 'A', cours: 1, changements: ['le signal passe de CONSERVER à ACHETER', 'volume inhabituel']),
    ]);
    expect(r.faits, [const Fait(symbol: 'A', nom: 'A', texte: 'volume inhabituel')]);
  });
}
