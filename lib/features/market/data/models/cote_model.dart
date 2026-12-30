import '../../domain/entities/cote.dart';
import 'market_entry_model.dart' show nombreOuNull;

class CoteModel extends Cote {
  const CoteModel({super.date, super.indices, super.titres});

  factory CoteModel.fromJson(Map<String, dynamic> json) => CoteModel(
        date: json['date'] as String?,
        indices: [
          for (final i in (json['indices'] as List).cast<Map<String, dynamic>>())
            Indice(nom: i['name'] as String, valeur: nombreOuNull(i['value']) ?? 0, variation: nombreOuNull(i['pct'])),
        ],
        titres: [
          for (final t in (json['stocks'] as List).cast<Map<String, dynamic>>())
            TitreCote(
              symbol: t['symbol'] as String,
              code: t['ticker'] as String?,
              nom: t['name'] as String,
              cours: nombreOuNull(t['close']) ?? 0,
              variation: nombreOuNull(t['pct']),
              ouverture: nombreOuNull(t['open']),
              plusHaut: nombreOuNull(t['high']),
              plusBas: nombreOuNull(t['low']),
              volume: nombreOuNull(t['volume']),
              date: t['date'] as String?,
              analyse: t['analysed'] == true,
            ),
        ],
      );
}
