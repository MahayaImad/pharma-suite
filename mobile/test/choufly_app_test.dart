import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmasuite/choufly_app.dart';
import 'package:pharmasuite/data/api/auth_api.dart';
import 'package:pharmasuite/data/api/choufly_api.dart';
import 'package:pharmasuite/data/api/client_api.dart';
import 'package:pharmasuite/domain/choufly.dart';
import 'package:pharmasuite/domain/session.dart';
import 'package:pharmasuite/features/choufly/application/choufly_providers.dart';
import 'package:pharmasuite/features/preferences/application/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Application Choufly seule (main_choufly.dart) : connexion signée
/// « by Synapse startup », Choufly pour le titulaire, refus pour les autres.
class _Auth implements AuthApi {
  _Auth(this.role);
  final String role;

  @override
  Future<ReponseJeton> connecter(String utilisateur, String motDePasse) async => const ReponseJeton(jeton: 'j');

  @override
  Future<Profil> moi(String jeton) async => Profil(utilisateur: 'imad', role: role, prenom: 'Imad');
}

class _Choufly implements ChouflyApi {
  @override
  Future<EtatChoufly> etat() async => const EtatChoufly(actif: true, suggestions: ['Ruptures cette semaine']);

  @override
  Future<List<QuestionPassee>> historique() async => const [];

  @override
  Future<ReponseChoufly> demander(String question, {int? precedenteId}) => throw UnimplementedError();

  @override
  Future<ReponseChoufly> relancer(int id) => throw UnimplementedError();

  @override
  Future<void> garder(int id, bool garde) async {}
}

Future<ProviderContainer> _lancer(WidgetTester tester, {String role = 'admin'}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        preferencesLocalesProvider.overrideWithValue(prefs),
        adresseApiProvider.overrideWithValue('https://exemple.test/pharma-suite/api/v1'),
        chouflyAutonomeProvider.overrideWithValue(true),
        authApiProvider.overrideWithValue(_Auth(role)),
        chouflyApiProvider.overrideWithValue(_Choufly()),
      ],
      child: const ApplicationChoufly(),
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byType(ApplicationChoufly)));
}

Future<void> _connecter(WidgetTester tester) async {
  await tester.enterText(find.byKey(const ValueKey('champ-utilisateur')), 'imad');
  await tester.enterText(find.byKey(const ValueKey('champ-mot-de-passe')), 'secret');
  await tester.tap(find.byKey(const ValueKey('bouton-connexion')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('connexion signée Synapse, puis Choufly avec son menu (sans retour vers PharmaSuite)', (tester) async {
    await _lancer(tester);
    expect(find.text('by Synapse startup'), findsOneWidget);
    expect(find.text('Avec votre compte PharmaSuite'), findsOneWidget);

    await _connecter(tester);
    expect(find.byKey(const ValueKey('saisie-question')), findsOneWidget);
    expect(find.byKey(const ValueKey('menu-choufly')), findsOneWidget);
    expect(find.byTooltip('Retour'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const ValueKey('menu-choufly')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('À propos'));
    await tester.pumpAndSettle();
    expect(find.textContaining('by Synapse startup'), findsOneWidget);
    await tester.tap(find.text('Fermer'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey('menu-choufly')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Se déconnecter'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('bouton-connexion')), findsOneWidget);
  });

  testWidgets('un compte employé voit que Choufly est réservé au titulaire', (tester) async {
    await _lancer(tester, role: 'employee');
    await _connecter(tester);
    expect(find.text('Choufly est réservé au titulaire'), findsOneWidget);
    expect(find.byKey(const ValueKey('saisie-question')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('changer-compte')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('bouton-connexion')), findsOneWidget);
  });

  testWidgets("l'adresse du serveur de l'application Choufly passe aux clients HTTP", (tester) async {
    final conteneur = await _lancer(tester);
    expect(conteneur.read(dioPublicProvider).options.baseUrl, 'https://exemple.test/pharma-suite/api/v1');
    expect(conteneur.read(dioProvider).options.baseUrl, 'https://exemple.test/pharma-suite/api/v1');
    expect(conteneur.read(dioProvider), isA<Dio>());
  });
}
