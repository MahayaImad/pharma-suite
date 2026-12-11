import 'package:flutter/material.dart';

/// Logo de Choufly (le robot à la loupe), détouré : il se pose sur tous les thèmes.
class LogoChoufly extends StatelessWidget {
  const LogoChoufly({super.key, this.taille = 40});

  final double taille;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/choufly.webp',
    width: taille,
    height: taille,
    filterQuality: FilterQuality.medium,
    semanticLabel: 'Choufly',
  );
}
