import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/themes.dart';

/// Entrée « Choufly » des Préférences (titulaire) : seul accès à Choufly sur portable.
class EntreeChoufly extends StatelessWidget {
  const EntreeChoufly({super.key});

  @override
  Widget build(BuildContext context) => Material(
    color: context.schema.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(color: context.couleurs.bord),
    ),
    child: InkWell(
      key: const ValueKey('entree-choufly'),
      borderRadius: BorderRadius.circular(16),
      onTap: () => context.push('/choufly'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: context.schema.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.query_stats, color: context.schema.onPrimaryContainer),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Choufly', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  const SizedBox(height: 2),
                  Text(
                    'Questions sur vos données, en lecture seule',
                    style: TextStyle(color: context.couleurs.encre2, fontSize: 13),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: context.couleurs.encre3),
          ],
        ),
      ),
    ),
  );
}
