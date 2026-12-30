import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/cote.dart';
import '../repositories/market_repository.dart';

/// Toute la BRVM ; le serveur relit les cours du jour si besoin.
class GetCote {
  final MarketRepository repository;
  GetCote(this.repository);

  Future<Either<Failure, Cote>> call() => repository.getCote();
}
