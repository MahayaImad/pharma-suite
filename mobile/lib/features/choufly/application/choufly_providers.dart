import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../data/api/choufly_api.dart';
import '../../../domain/choufly.dart';

part 'choufly_providers.freezed.dart';

final etatChouflyProvider = FutureProvider<EtatChoufly>(
  (ref) => ref.watch(chouflyApiProvider).etat(),
  retry: (_, _) => null,
);

final historiqueChouflyProvider = FutureProvider<List<QuestionPassee>>(
  (ref) => ref.watch(chouflyApiProvider).historique(),
  retry: (_, _) => null,
);

/// Ce que montre la zone de résultat : la dernière réponse, la question en
/// cours, ou l'échec de la dernière question.
@freezed
abstract class ResultatChoufly with _$ResultatChoufly {
  const factory ResultatChoufly({ReponseChoufly? reponse, String? enCours, ErreurChoufly? erreur}) = _ResultatChoufly;
}

class ControleurChoufly extends Notifier<ResultatChoufly> {
  @override
  ResultatChoufly build() => const ResultatChoufly();

  ChouflyApi get _api => ref.read(chouflyApiProvider);

  Future<void> _charger(String libelle, Future<ReponseChoufly> Function() appel) async {
    final avant = state.reponse;
    state = ResultatChoufly(reponse: avant, enCours: libelle);
    try {
      final r = await appel();
      state = ResultatChoufly(reponse: r);
    } on ErreurChoufly catch (e) {
      state = ResultatChoufly(reponse: avant, erreur: e);
    } catch (e) {
      state = ResultatChoufly(reponse: avant, erreur: ErreurChoufly('$e'));
    }
    ref.invalidate(historiqueChouflyProvider);
  }

  /// Pose une question ; la réponse affichée l'accompagne, pour une question de suite.
  Future<void> demander(String question) async {
    final q = question.trim();
    if (q.isEmpty || state.enCours != null) return;
    final precedente = state.reponse?.id;
    await _charger(q, () => _api.demander(q, precedenteId: precedente));
  }

  /// Rouvre une question passée : sa requête est ré-exécutée, sans l'IA.
  Future<void> ouvrir(QuestionPassee q) async {
    if (state.enCours != null) return;
    await _charger(q.question, () => _api.relancer(q.id));
  }

  Future<void> garder(bool garde) async {
    final r = state.reponse;
    if (r == null) return;
    await _api.garder(r.id, garde);
    state = state.copyWith(reponse: r.copyWith(garde: garde));
    ref.invalidate(historiqueChouflyProvider);
  }

  /// Repart d'une page vierge : la prochaine question n'est plus une question de suite.
  /// L'état du serveur est relu (une clé ajoutée entre-temps active Choufly sans
  /// relancer l'application).
  void reinitialiser() {
    if (state.enCours != null) return;
    state = const ResultatChoufly();
    ref.invalidate(etatChouflyProvider);
    ref.invalidate(historiqueChouflyProvider);
  }

  void effacerErreur() => state = state.copyWith(erreur: null);
}

final controleurChouflyProvider = NotifierProvider<ControleurChoufly, ResultatChoufly>(ControleurChoufly.new);

/// Vrai dans l'application Choufly seule (`main_choufly.dart`) : l'écran n'a
/// pas de « retour » vers PharmaSuite mais un menu (à propos, déconnexion).
final chouflyAutonomeProvider = Provider<bool>((ref) => false);
