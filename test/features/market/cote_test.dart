import 'package:financial_ai_advisor/features/market/data/models/cote_model.dart';
import 'package:financial_ai_advisor/features/market/domain/entities/cote.dart';
import 'package:flutter_test/flutter_test.dart';

final _cote = CoteModel.fromJson(const {
  'date': '2026-12-30',
  'indices': [
    {'name': 'BRVM Composite', 'value': 491.79, 'pct': 1.19},
  ],
  'stocks': [
    {'symbol': 'ECOC', 'ticker': 'ECOC', 'name': 'ECOBANK CÔTE D’IVOIRE', 'close': 100, 'pct': -1.5, 'analysed': false},
    {'symbol': 'PALM_CI', 'ticker': 'PALC', 'name': 'PALM CI', 'close': 7575, 'pct': 2.0, 'analysed': true},
    {'symbol': 'SNTS', 'ticker': 'SNTS', 'name': 'SONATEL', 'close': 25000, 'pct': 5.0, 'volume': 12},
    {'symbol': 'X', 'ticker': null, 'name': 'SANS COURS DU JOUR', 'close': 10, 'pct': null},
    {'symbol': 'BOAB', 'ticker': 'BOAB', 'name': 'BANK OF AFRICA', 'close': 8100, 'pct': 0},
  ],
});

List<String> _symboles(List<TitreCote> t) => [for (final x in t) x.symbol];

void main() {
  test('lit les titres et l’indice général', () {
    expect(_cote.composite!.valeur, 491.79);
    expect(_cote.titres.map((t) => t.analyse), [false, true, false, false, false]);
  });

  test('hausses et baisses, de la plus forte à la plus faible', () {
    expect(_symboles(_cote.hausses), ['SNTS', 'PALM_CI']);
    expect(_symboles(_cote.baisses), ['ECOC']);
  });

  test('recherche par nom ou par code, sans accents ni casse', () {
    expect(_symboles(chercher(_cote.titres, 'cote ecobank')), ['ECOC']);
    expect(_symboles(chercher(_cote.titres, 'snts')), ['SNTS']);
    expect(chercher(_cote.titres, '  '), hasLength(5));
    expect(chercher(_cote.titres, 'zzz'), isEmpty);
  });
}
