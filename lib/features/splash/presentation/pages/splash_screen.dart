import 'package:flutter/material.dart';

import '../../../../core/theme/app_color.dart';
import '../../../../core/widgets/panneau.dart';

/// Affiché pendant la reprise de la session (lecture du trousseau, /account/me).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AppColor.lagune,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Logo(taille: 84),
              const SizedBox(height: 40),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2.5, color: AppColor.surPanneau.encre),
              ),
            ],
          ),
        ),
      );
}
