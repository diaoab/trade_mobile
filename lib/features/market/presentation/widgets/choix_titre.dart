import 'package:flutter/material.dart';

import '../../../../core/theme/app_dimensions.dart';
import '../../../../core/widgets/etats.dart';
import '../../../../core/widgets/feuille.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/cote.dart';
import '../../domain/usecases/get_cote.dart';
import 'ligne_titre.dart';

/// Laisse choisir un titre de la BRVM ; null si l'utilisateur renonce.
/// [filtre] restreint la liste (titres qui ont un signal…).
Future<TitreCote?> choisirTitre(BuildContext context, {String titre = 'Choisir un titre', bool Function(TitreCote)? filtre}) =>
    ouvrirFeuille<TitreCote>(context, (_) => _ChoixTitre(titre: titre, filtre: filtre));

class _ChoixTitre extends StatefulWidget {
  final String titre;
  final bool Function(TitreCote)? filtre;
  const _ChoixTitre({required this.titre, this.filtre});

  @override
  State<_ChoixTitre> createState() => _ChoixTitreState();
}

class _ChoixTitreState extends State<_ChoixTitre> {
  late final Future<List<TitreCote>> _titres = _charger();
  String _recherche = '';

  Future<List<TitreCote>> _charger() async {
    final resultat = await sl<GetCote>()();
    final titres = resultat.fold((f) => throw f.errorMessage, (cote) => cote.titres);
    return widget.filtre == null ? titres : titres.where(widget.filtre!).toList();
  }

  @override
  Widget build(BuildContext context) => FractionallySizedBox(
        heightFactor: 0.92,
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TitreFeuille(widget.titre),
              Padding(
                padding: const EdgeInsets.fromLTRB(AppEspace.gouttiere, 0, AppEspace.gouttiere, AppEspace.s),
                child: RechercheTitre(onChanged: (t) => setState(() => _recherche = t)),
              ),
              Expanded(
                child: FutureBuilder<List<TitreCote>>(
                  future: _titres,
                  builder: (context, snap) {
                    if (snap.hasError) return MessageErreur('${snap.error}');
                    if (!snap.hasData) return const Chargement();
                    final titres = chercher(snap.data!, _recherche);
                    if (titres.isEmpty) {
                      return const Padding(padding: EdgeInsets.all(AppEspace.gouttiere), child: TexteDiscret('Aucun titre trouvé.'));
                    }
                    return ListView.builder(
                      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                      itemCount: titres.length,
                      itemBuilder: (context, i) => LigneTitre(
                        titre: titres[i],
                        derniere: i == titres.length - 1,
                        onTap: () => Navigator.of(context).pop(titres[i]),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
}
