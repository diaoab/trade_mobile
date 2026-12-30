import 'package:flutter/material.dart';

import '../theme/app_color.dart';
import '../theme/app_typo.dart';

/// Fond lagune : tout ce qui est dedans prend les couleurs prévues pour lui
/// (`context.couleurs`), en clair comme en sombre.
class Panneau extends StatelessWidget {
  final Widget child;
  const Panneau({super.key, required this.child});

  @override
  Widget build(BuildContext context) => Theme(
        data: Theme.of(context).copyWith(extensions: const [AppColor.surPanneau]),
        child: ColoredBox(color: AppColor.lagune, child: child),
      );
}

/// Grand montant avec son unité (cours, valeur du portefeuille). Rétrécit
/// plutôt que de passer à la ligne.
class GrandMontant extends StatelessWidget {
  final String montant;
  final String? unite;
  const GrandMontant(this.montant, {super.key, this.unite = 'FCFA'});

  @override
  Widget build(BuildContext context) {
    final c = context.couleurs;
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text.rich(
        TextSpan(children: [
          TextSpan(text: montant),
          if (unite != null)
            TextSpan(
              text: ' $unite',
              style: AppTypo.style(taille: 18, graisse: FontWeight.w500, couleur: c.texteMoyen, interlettre: 0)),
        ]),
        style: AppTypo.style(taille: 46, graisse: FontWeight.w700, couleur: c.texte, interlettre: -1.6, tabulaire: true),
      ),
    );
  }
}

/// Logo : une courbe qui monte.
class Logo extends StatelessWidget {
  final double taille;
  const Logo({super.key, this.taille = 40});

  @override
  Widget build(BuildContext context) => Container(
        width: taille,
        height: taille,
        decoration: BoxDecoration(color: AppColor.surPanneau.encre, borderRadius: BorderRadius.circular(taille * 0.3)),
        child: const CustomPaint(painter: _CourbeLogo()),
      );
}

class _CourbeLogo extends CustomPainter {
  const _CourbeLogo();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.22, h * 0.69)
        ..lineTo(w * 0.41, h * 0.47)
        ..lineTo(w * 0.57, h * 0.59)
        ..lineTo(w * 0.78, h * 0.31),
      Paint()
        ..color = AppColor.lagune
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.1
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CourbeLogo old) => false;
}
