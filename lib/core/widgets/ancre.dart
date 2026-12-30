import 'package:flutter/material.dart';

/// Fait défiler l'écran jusqu'à [child] à son premier affichage si [actif].
class Ancre extends StatefulWidget {
  final bool actif;
  final Widget child;
  const Ancre({super.key, required this.actif, required this.child});

  @override
  State<Ancre> createState() => _AncreState();
}

class _AncreState extends State<Ancre> {
  @override
  void initState() {
    super.initState();
    if (!widget.actif) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Scrollable.ensureVisible(context, duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
