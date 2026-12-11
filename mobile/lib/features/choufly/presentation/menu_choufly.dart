import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../connexion/application/session_controller.dart';
import 'logo_choufly.dart';

/// Signature de l'application Choufly seule.
const signatureChoufly = 'by Synapse startup';

/// Version affichée dans « À propos » (suivre `version` de pubspec.yaml).
const versionChoufly = '1.0.2';

/// Vert de la marque Choufly (bouton, accents), assez sombre pour un texte blanc.
const vertChoufly = Color(0xFF0B8A4C);

/// Menu de l'application Choufly seule : à propos, déconnexion.
class MenuChouflyAutonome extends ConsumerWidget {
  const MenuChouflyAutonome({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profil = ref.watch(sessionProvider)?.profil;
    return PopupMenuButton<String>(
      key: const ValueKey('menu-choufly'),
      tooltip: 'Menu',
      icon: const Icon(Icons.more_vert),
      onSelected: (choix) {
        if (choix == 'a-propos') afficherAProposChoufly(context);
        if (choix == 'deconnexion') ref.read(sessionProvider.notifier).fermer();
      },
      itemBuilder: (_) => [
        if (profil != null)
          PopupMenuItem<String>(
            enabled: false,
            child: Text(profil.nomAffiche, style: const TextStyle(fontWeight: FontWeight.w600)),
          ),
        const PopupMenuItem(
          value: 'a-propos',
          child: ListTile(leading: Icon(Icons.info_outline), title: Text('À propos'), contentPadding: EdgeInsets.zero),
        ),
        const PopupMenuItem(
          value: 'deconnexion',
          child: ListTile(leading: Icon(Icons.logout), title: Text('Se déconnecter'), contentPadding: EdgeInsets.zero),
        ),
      ],
    );
  }
}

void afficherAProposChoufly(BuildContext context) => showAboutDialog(
  context: context,
  applicationName: 'Choufly',
  applicationVersion: '$versionChoufly · $signatureChoufly',
  applicationIcon: const LogoChoufly(taille: 56),
  children: const [
    SizedBox(height: 8),
    Text(
      "Posez vos questions en français sur les données de l'officine : ventes, stock, achats, "
      'Chifa, caisse, équipe. Choufly écrit la requête et l\'exécute en lecture seule.',
    ),
    SizedBox(height: 10),
    Text(
      "Seules la question et la structure de la base partent vers l'IA ; "
      'les résultats restent dans la pharmacie.',
    ),
  ],
);
