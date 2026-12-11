import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'choufly_app.dart';
import 'data/api/client_api.dart';
import 'features/choufly/application/choufly_providers.dart';
import 'features/preferences/application/theme_controller.dart';

/// Adresse du serveur pour l'application Choufly : publique par défaut (le
/// téléphone n'est pas toujours sur le réseau de l'officine) ; une autre se
/// fixe à la compilation avec `--dart-define=API_URL=…`.
const _adresseChoufly = String.fromEnvironment('API_URL', defaultValue: 'https://mahaya.ddns.me/pharma-suite/api/v1');

/// Point d'entrée de l'application Choufly seule (Android, flavor `choufly`) :
/// `flutter build apk --flavor choufly -t lib/main_choufly.dart`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  runApp(
    ProviderScope(
      overrides: [
        preferencesLocalesProvider.overrideWithValue(preferences),
        adresseApiProvider.overrideWithValue(_adresseChoufly),
        chouflyAutonomeProvider.overrideWithValue(true),
      ],
      child: const ApplicationChoufly(),
    ),
  );
}
