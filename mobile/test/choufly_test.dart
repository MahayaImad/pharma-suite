import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmasuite/app.dart';
import 'package:pharmasuite/core/router/routeur.dart';
import 'package:pharmasuite/data/api/choufly_api.dart';
import 'package:pharmasuite/data/api/client_api.dart';
import 'package:pharmasuite/domain/choufly.dart';
import 'package:pharmasuite/domain/format.dart';
import 'package:pharmasuite/domain/session.dart';
import 'package:pharmasuite/features/connexion/application/session_controller.dart';
import 'package:pharmasuite/features/preferences/application/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _pc = Size(1440, 1000);
const _portable = Size(390, 844);

final _labos = ReponseChoufly(
  id: 7,
  le: DateTime.utc(2026, 12, 10, 9, 42),
  question: 'Les 3 laboratoires qui ont le plus vendu le mois dernier ?',
  titre: 'Top 3 des laboratoires — novembre 2026',
  comprehension: 'CA de novembre 2026, ventes hors avoirs.',
  sql: 'SELECT labo AS laboratoire, ca FROM ventes_fictives',
  colonnes: const [
    ColonneChoufly(nom: 'laboratoire', libelle: 'Laboratoire'),
    ColonneChoufly(nom: 'ca', libelle: 'CA', type: 'montant'),
  ],
  graphique: 'barres',
  lignes: const [
    ['Numidia Pharma', 812400.0],
    ['Atlas Santé', 604150.5],
    ['Medisud', 488900.0],
  ],
  nbLignes: 3,
  dureeMs: 420,
  chiffres: const [
    ChiffreCle(libelle: 'Total · CA', valeur: 1905450.5, type: 'montant'),
    ChiffreCle(libelle: 'En tête', valeur: 'Numidia Pharma'),
  ],
);

final _ca = ReponseChoufly(
  id: 8,
  le: DateTime.utc(2026, 12, 10, 9, 45),
  question: 'Et le CA total ?',
  titre: 'CA de novembre 2026',
  sql: 'SELECT 4812350 AS ca',
  colonnes: const [ColonneChoufly(nom: 'ca', libelle: 'CA', type: 'montant')],
  lignes: const [
    [4812350.0],
  ],
  nbLignes: 1,
);

class FausseChouflyApi implements ChouflyApi {
  FausseChouflyApi({this.actif = true, this.echec});
  bool actif;
  ErreurChoufly? echec;
  final appels = <String>[];
  final gardees = <int>{};

  @override
  Future<EtatChoufly> etat() async => EtatChoufly(
    actif: actif,
    raison: actif ? null : 'Choufly est désactivé : renseigner ANTHROPIC_API_KEY.',
    suggestions: const ['Ruptures cette semaine', 'Ventes par employé ce mois'],
  );

  @override
  Future<ReponseChoufly> demander(String question, {int? precedenteId}) async {
    appels.add('demander $question ${precedenteId ?? '-'}');
    if (echec != null) throw echec!;
    return question.startsWith('Et') ? _ca : _labos;
  }

  @override
  Future<List<QuestionPassee>> historique() async => [
    QuestionPassee(id: 5, le: DateTime.utc(2026, 12, 1), question: 'Ruptures du jour', nbLignes: 12, garde: true),
    QuestionPassee(
      id: 7,
      le: DateTime.now().toUtc(),
      question: 'Top labos',
      titre: 'Top 3 des laboratoires',
      nbLignes: 3,
    ),
    QuestionPassee(id: 6, le: DateTime.now().toUtc(), question: 'Bizarre', erreur: 'colonne inconnue'),
  ];

  @override
  Future<ReponseChoufly> relancer(int id) async {
    appels.add('relancer $id');
    return _labos.copyWith(id: id, titre: 'Ruptures du jour');
  }

  @override
  Future<void> garder(int id, bool garde) async {
    appels.add('garder $id $garde');
    garde ? gardees.add(id) : gardees.remove(id);
  }
}

Future<void> _lancer(WidgetTester tester, ChouflyApi api, {Size taille = _pc, String depart = '/choufly'}) async {
  tester.view.physicalSize = taille;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        preferencesLocalesProvider.overrideWithValue(prefs),
        chouflyApiProvider.overrideWithValue(api),
        routeurProvider.overrideWithValue(construireRouteur(depart: depart)),
        sessionProvider.overrideWithBuild(
          (ref, _) => const Session(
            jeton: 'j',
            profil: Profil(utilisateur: 'u', role: 'admin'),
          ),
        ),
      ],
      child: const PharmaSuite(),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _toucher(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _demander(WidgetTester tester, String question) async {
  await tester.enterText(find.byKey(const ValueKey('saisie-question')), question);
  await _toucher(tester, find.byKey(const ValueKey('demander')));
}

void main() {
  group('domaine', () {
    test('cellules selon le type', () {
      expect(cellule(1250.5, 'montant'), dinars(1250.5));
      expect(dinars(1250.5), startsWith('1'));
      expect(cellule(12.5, 'pourcentage'), pourcent(12.5));
      expect(cellule(3, 'nombre'), '3');
      expect(cellule(2.456, 'nombre'), '2,46');
      expect(cellule('2026-11-01', 'date'), '01/11/2026');
      expect(cellule(null, 'texte'), '—');
    });

    test('résumé, valeur unique, CSV', () {
      expect(_labos.resume, '3 lignes · 0,4 s');
      expect(_ca.valeurUnique, isTrue);
      expect(_labos.valeurUnique, isFalse);
      expect(_labos.csv.split('\n'), [
        'Laboratoire;CA',
        'Numidia Pharma;812400,0',
        'Atlas Santé;604150,5',
        'Medisud;488900,0',
      ]);
      expect(chiffre(const ChiffreCle(libelle: 't', valeur: 15900000, type: 'montant')), dinarsCourt(15900000));
    });

    test('historique groupé : gardées, aujourd\'hui, cette semaine, plus anciennes', () {
      final maintenant = DateTime.utc(2026, 12, 10, 12);
      QuestionPassee q(int id, DateTime le, {bool garde = false}) =>
          QuestionPassee(id: id, le: le, question: '$id', garde: garde);
      final g = groupesHistorique([
        q(1, DateTime.utc(2026, 12, 10, 8)),
        q(2, DateTime.utc(2026, 12, 7)),
        q(3, DateTime.utc(2026, 10, 1)),
        q(4, DateTime.utc(2026, 10, 1), garde: true),
      ], maintenant);
      expect(
        [for (final (t, l) in g) '$t ${l.map((e) => e.id).join(',')}'],
        ['Gardées 4', "Aujourd'hui 1", 'Cette semaine 2', 'Plus anciennes 3'],
      );
    });
  });

  testWidgets('PC : question, chiffres clés, tableau et graphique, SQL, compris', (tester) async {
    final api = FausseChouflyApi();
    await _lancer(tester, api);
    expect(find.text('Lecture seule'), findsOneWidget);
    expect(find.text('Mes questions'), findsOneWidget);
    expect(find.text('Posez une question sur vos données'), findsOneWidget);

    await _demander(tester, 'Les 3 laboratoires qui ont le plus vendu ?');
    expect(api.appels.last, 'demander Les 3 laboratoires qui ont le plus vendu ? -');
    expect(find.text('Top 3 des laboratoires — novembre 2026'), findsOneWidget);
    expect(find.text('3 lignes · 0,4 s'), findsOneWidget);
    expect(find.text(dinars(1905450.5)), findsOneWidget);
    expect(find.byKey(const ValueKey('tableau-resultat')), findsOneWidget);
    expect(find.byKey(const ValueKey('graphique-barres')), findsOneWidget);
    expect(find.text(dinars(604150.5)), findsNWidgets(2)); // tableau et barre

    await _toucher(tester, find.byKey(const ValueKey('onglet-Requête SQL')));
    expect(find.text('SELECT labo AS laboratoire, ca FROM ventes_fictives'), findsOneWidget);
    await _toucher(tester, find.byKey(const ValueKey('onglet-Ce que Choufly a compris')));
    expect(find.text('CA de novembre 2026, ventes hors avoirs.'), findsOneWidget);
  });

  testWidgets('question de suite : la réponse affichée accompagne la question ; valeur unique', (tester) async {
    final api = FausseChouflyApi();
    await _lancer(tester, api);
    await _demander(tester, 'Top labos');
    await _demander(tester, 'Et le CA total ?');
    expect(api.appels.last, 'demander Et le CA total ? 7');
    expect(find.byKey(const ValueKey('valeur-unique')), findsOneWidget);
    expect(find.text(dinars(4812350)), findsOneWidget);
  });

  testWidgets('bouton « nouvelle question » : page vierge, plus de question de suite', (tester) async {
    final api = FausseChouflyApi();
    await _lancer(tester, api);
    await _demander(tester, 'Top labos');
    expect(find.byKey(const ValueKey('tableau-resultat')), findsOneWidget);

    await _toucher(tester, find.byKey(const ValueKey('reinitialiser')));
    expect(find.byKey(const ValueKey('tableau-resultat')), findsNothing);
    expect(find.text('Posez une question sur vos données'), findsOneWidget);
    final saisie = tester.widget<TextField>(find.byKey(const ValueKey('saisie-question')));
    expect(saisie.controller!.text, isEmpty);

    await _demander(tester, 'Et le CA total ?');
    expect(api.appels.last, 'demander Et le CA total ? -');
  });

  testWidgets('garder, copier le CSV', (tester) async {
    final api = FausseChouflyApi();
    String? copie;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (appel) async {
      if (appel.method == 'Clipboard.setData') copie = (appel.arguments as Map)['text'] as String;
      return null;
    });
    await _lancer(tester, api);
    await _demander(tester, 'Top labos');
    await _toucher(tester, find.byKey(const ValueKey('garder')));
    expect(api.appels.last, 'garder 7 true');
    expect(find.text('Gardée'), findsOneWidget);
    await _toucher(tester, find.byKey(const ValueKey('copier-csv')));
    expect(copie, startsWith('Laboratoire;CA'));
  });

  testWidgets('relancer une question gardée, sans repasser par l\'IA', (tester) async {
    final api = FausseChouflyApi();
    await _lancer(tester, api);
    expect(find.text('GARDÉES'), findsOneWidget);
    await _toucher(tester, find.byKey(const ValueKey('question-5')));
    expect(api.appels, ['relancer 5']);
    expect(find.text('Ruptures du jour'), findsWidgets);
  });

  testWidgets('échec : message et requête essayée', (tester) async {
    final api = FausseChouflyApi(
      echec: const ErreurChoufly('La requête n\'a pas pu être exécutée : colonne inconnue', sql: 'SELECT x FROM y'),
    );
    await _lancer(tester, api);
    await _demander(tester, 'Bizarre');
    expect(find.byKey(const ValueKey('choufly-erreur')), findsOneWidget);
    expect(find.text('SELECT x FROM y'), findsOneWidget);
  });

  testWidgets('désactivé : raison affichée, saisie fermée', (tester) async {
    await _lancer(tester, FausseChouflyApi(actif: false));
    expect(find.text('Choufly est désactivé : renseigner ANTHROPIC_API_KEY.'), findsOneWidget);
    final bouton = tester.widget<FilledButton>(find.byKey(const ValueKey('demander')));
    expect(bouton.onPressed, isNull);
  });

  testWidgets('clé ajoutée sur le serveur : ↺ relit l\'état et réactive Choufly', (tester) async {
    final api = FausseChouflyApi(actif: false);
    await _lancer(tester, api);
    expect(find.text('Choufly est désactivé : renseigner ANTHROPIC_API_KEY.'), findsOneWidget);
    api.actif = true;
    await _toucher(tester, find.byKey(const ValueKey('reinitialiser')));
    expect(find.text('Choufly est désactivé : renseigner ANTHROPIC_API_KEY.'), findsNothing);
    final bouton = tester.widget<FilledButton>(find.byKey(const ValueKey('demander')));
    expect(bouton.onPressed, isNotNull);
  });

  testWidgets('portable : 390 px, onglets, volet « Mes questions », retour', (tester) async {
    final api = FausseChouflyApi();
    await _lancer(tester, api, taille: _portable);
    expect(find.text('Mes questions'), findsNothing);
    await _demander(tester, 'Top labos');
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('graphique-barres')), findsNothing);
    await _toucher(tester, find.byKey(const ValueKey('onglet-Graphique')));
    expect(find.byKey(const ValueKey('graphique-barres')), findsOneWidget);
    await _toucher(tester, find.byKey(const ValueKey('ouvrir-historique')));
    expect(find.text('Mes questions'), findsOneWidget);
    await _toucher(tester, find.byKey(const ValueKey('question-5')));
    expect(api.appels.last, 'relancer 5');
    expect(tester.takeException(), isNull);
    expect(find.byTooltip('Retour'), findsOneWidget);
  });

  testWidgets('entrées : menu latéral sur PC, Préférences sur portable', (tester) async {
    await _lancer(tester, FausseChouflyApi(), depart: '/stock');
    expect(find.text('Choufly'), findsOneWidget);
    await _lancer(tester, FausseChouflyApi(), taille: _portable, depart: '/preferences');
    expect(find.byKey(const ValueKey('entree-choufly')), findsOneWidget);
  });

  test('erreur réseau : message lisible', () {
    expect(const ErreurApi('x', reseau: true).reseau, isTrue);
  });
}
