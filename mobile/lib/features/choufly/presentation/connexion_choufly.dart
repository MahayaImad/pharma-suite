import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../connexion/application/session_controller.dart';
import '../../connexion/presentation/ecran_connexion.dart';
import 'logo_choufly.dart';
import 'menu_choufly.dart';

/// Connexion de l'application Choufly seule : le robot, la signature, puis le
/// formulaire de PharmaSuite (même compte, même API).
class EcranConnexionChoufly extends StatelessWidget {
  const EcranConnexionChoufly({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFFF3F8F5),
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          child: Column(
            children: [
              const _Marque(),
              const SizedBox(height: 28),
              Container(
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.fromLTRB(22, 24, 22, 26),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE0EAE4)),
                ),
                child: const FormulaireConnexion(
                  couleur: vertChoufly,
                  titre: 'Connexion',
                  sousTitre: 'Avec votre compte PharmaSuite',
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                "Lecture seule · les résultats restent dans la pharmacie",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12.5, color: Color(0xFF6B7A72)),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Marque extends StatelessWidget {
  const _Marque();

  @override
  Widget build(BuildContext context) => const Column(
    children: [
      LogoChoufly(taille: 112),
      SizedBox(height: 10),
      Text(
        'Choufly',
        style: TextStyle(
          fontFamily: 'Sora',
          fontWeight: FontWeight.w700,
          fontSize: 34,
          letterSpacing: -1,
          color: Color(0xFF10203A),
        ),
      ),
      SizedBox(height: 2),
      Text(
        signatureChoufly,
        key: ValueKey('signature'),
        style: TextStyle(fontSize: 14, letterSpacing: .2, color: Color(0xFF55657D)),
      ),
    ],
  );
}

/// Compte connecté qui n'est pas titulaire : Choufly lit toutes les données,
/// l'API le refuse (403) ; on le dit tout de suite.
class EcranReserveTitulaire extends ConsumerWidget {
  const EcranReserveTitulaire({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    backgroundColor: const Color(0xFFF3F8F5),
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const LogoChoufly(taille: 96),
              const SizedBox(height: 18),
              const Text(
                'Choufly est réservé au titulaire',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
              ),
              const SizedBox(height: 8),
              const Text(
                "Il lit toutes les données de l'officine. Connectez-vous avec le compte du titulaire.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF55657D)),
              ),
              const SizedBox(height: 22),
              FilledButton.icon(
                key: const ValueKey('changer-compte'),
                style: FilledButton.styleFrom(backgroundColor: vertChoufly),
                onPressed: () => ref.read(sessionProvider.notifier).fermer(),
                icon: const Icon(Icons.logout),
                label: const Text('Changer de compte'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
