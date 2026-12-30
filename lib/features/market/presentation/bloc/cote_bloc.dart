import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/cote.dart';
import '../../domain/usecases/get_cote.dart';

class LoadCote {}

abstract class CoteState {}

class CoteLoading extends CoteState {}

class CoteLoaded extends CoteState {
  final Cote cote;
  CoteLoaded(this.cote);
}

class CoteError extends CoteState {
  final String message;
  CoteError(this.message);
}

/// Toute la cote de la BRVM (écrans Aujourd'hui et Marché).
class CoteBloc extends Bloc<LoadCote, CoteState> {
  final GetCote getCote;

  CoteBloc({required this.getCote}) : super(CoteLoading()) {
    on<LoadCote>((event, emit) async {
      final resultat = await getCote();
      resultat.fold((f) => emit(CoteError(f.errorMessage)), (cote) => emit(CoteLoaded(cote)));
    });
  }

  /// Pour « tirer pour actualiser » : se termine quand la cote est relue.
  Future<void> recharger() {
    add(LoadCote());
    return stream.first;
  }
}
