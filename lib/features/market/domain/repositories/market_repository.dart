import 'package:dartz/dartz.dart';

import '../../../../core/errors/failure.dart';
import '../entities/cote.dart';
import '../entities/market_entry.dart';

abstract class MarketRepository {
  Future<Either<Failure, List<MarketEntry>>> getMarket();
  Future<Either<Failure, List<MarketEntry>>> getStructures();

  /// Toute la cote de la BRVM.
  Future<Either<Failure, Cote>> getCote();

  /// Cours du jour : date de la dernière séance connue ensuite.
  Future<Either<Failure, String?>> rafraichirCours();
}
