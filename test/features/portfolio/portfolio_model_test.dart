import 'package:financial_ai_advisor/features/portfolio/data/models/portfolio_model.dart';
import 'package:financial_ai_advisor/features/portfolio/domain/entities/portfolio.dart';
import 'package:flutter_test/flutter_test.dart';

Position _position(int id, String symbol, double quantite, double? seance) => Position(
    id: id, symbol: symbol, nom: symbol, quantite: quantite, prixAchat: 1, dateAchat: '2026-01-05', seanceMontant: seance);

void main() {
  test('achat du jour : ni prix ni date ; titre déjà détenu : les deux', () {
    expect(const NouvellePosition(symbol: 'SNTS', quantite: 3).toJson(), {'symbol': 'SNTS', 'quantity': 3.0});
    expect(
      NouvellePosition(symbol: 'SNTS', quantite: 3, prixAchat: 15000, dateAchat: DateTime(2024, 3, 9)).toJson(),
      {'symbol': 'SNTS', 'quantity': 3.0, 'owned': true, 'buy_price': 15000.0, 'buy_date': '2024-03-09'},
    );
  });

  test('vente : date sans heure', () {
    expect(NouvelleVente(positionId: 1, quantite: 2, prix: 900, date: DateTime(2026, 1, 5, 23, 59)).toJson(),
        {'quantity': 2.0, 'price': 900.0, 'date': '2026-01-05'});
  });

  test('regroupe plusieurs achats du même titre, plus gros mouvement en tête', () {
    final r = grouperParTitre([
      _position(1, 'A', 10, 100),
      _position(2, 'B', 5, -900),
      _position(3, 'A', 4, 50),
      _position(4, 'C', 4, null),
    ]);
    expect(r.map((t) => (t.position.symbol, t.quantite, t.montant)), [('B', 5.0, -900.0), ('A', 14.0, 150.0)]);
  });
}
