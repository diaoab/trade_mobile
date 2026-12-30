import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/portfolio.dart';
import '../repositories/portfolio_repository.dart';

class VendrePosition {
  final PortfolioRepository repository;
  VendrePosition(this.repository);

  Future<Either<Failure, Portfolio>> call(NouvelleVente vente) => repository.vendre(vente);
}

/// Vente saisie par erreur : les actions reviennent dans le portefeuille.
class AnnulerVente {
  final PortfolioRepository repository;
  AnnulerVente(this.repository);

  Future<Either<Failure, Portfolio>> call(int id) => repository.annulerVente(id);
}
