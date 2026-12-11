import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/theme/themes.dart';
import 'features/choufly/presentation/connexion_choufly.dart';
import 'features/choufly/presentation/ecran_choufly.dart';
import 'features/connexion/application/session_controller.dart';

/// Routeur de l'application Choufly seule : la connexion, puis Choufly.
final routeurChouflyProvider = Provider<GoRouter>((ref) {
  final changements = ValueNotifier<int>(0);
  ref.listen(sessionProvider, (_, _) => changements.value++);
  ref.onDispose(changements.dispose);
  return GoRouter(
    initialLocation: '/choufly',
    refreshListenable: changements,
    redirect: (context, etat) {
      final ouvert = ref.read(sessionProvider) != null;
      final surConnexion = etat.matchedLocation == '/connexion';
      if (!ouvert && !surConnexion) return '/connexion';
      if (ouvert && surConnexion) return '/choufly';
      return null;
    },
    routes: [
      GoRoute(path: '/connexion', builder: (context, etat) => const EcranConnexionChoufly()),
      GoRoute(
        path: '/choufly',
        builder: (context, etat) => Consumer(
          builder: (context, ref, _) =>
              ref.watch(sessionProvider)?.profil.role == 'admin' ? const EcranChoufly() : const EcranReserveTitulaire(),
        ),
      ),
    ],
  );
});

/// Choufly, by Synapse startup : l'assistant de questions de PharmaSuite, seul.
class ApplicationChoufly extends ConsumerWidget {
  const ApplicationChoufly({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => MaterialApp.router(
    title: 'Choufly',
    debugShowCheckedModeBanner: false,
    locale: const Locale('fr'),
    supportedLocales: const [Locale('fr')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: construireTheme(ThemeId.vert),
    routerConfig: ref.watch(routeurChouflyProvider),
  );
}
