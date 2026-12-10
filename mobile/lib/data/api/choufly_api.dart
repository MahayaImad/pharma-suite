import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/choufly.dart';
import 'client_api.dart';

/// Échec d'une question : le message s'affiche tel quel, avec la requête SQL
/// en cause quand il y en a une.
class ErreurChoufly implements Exception {
  const ErreurChoufly(this.message, {this.sql, this.reseau = false});
  final String message;
  final String? sql;
  final bool reseau;

  @override
  String toString() => message;
}

/// Choufly (`/choufly`, réponses `{data, error}`), titulaire seulement. Lève [ErreurChoufly].
abstract interface class ChouflyApi {
  Future<EtatChoufly> etat();

  /// [precedenteId] : question affichée, pour une question de suite.
  Future<ReponseChoufly> demander(String question, {int? precedenteId});
  Future<List<QuestionPassee>> historique();

  /// Ré-exécute la requête d'une question passée, sans repasser par l'IA.
  Future<ReponseChoufly> relancer(int id);
  Future<void> garder(int id, bool garde);
}

class ChouflyApiDio implements ChouflyApi {
  ChouflyApiDio(this._dio);
  final Dio _dio;

  Future<T> _appel<T>(Future<Response<Object?>> Function() requete, T Function(Object? data) lire) async {
    try {
      final r = await requete();
      final corps = r.data;
      return lire(corps is Map<String, dynamic> && corps.containsKey('data') ? corps['data'] : corps);
    } on DioException catch (e) {
      final corps = e.response?.data;
      if (corps is Map && corps['error'] is Map) {
        final err = corps['error'] as Map;
        throw ErreurChoufly(err['message'] as String? ?? 'Erreur.', sql: err['sql'] as String?);
      }
      if (corps is Map && corps['detail'] is String) throw ErreurChoufly(corps['detail'] as String);
      final api = ErreurApi.depuis(e);
      throw ErreurChoufly(api.message, reseau: api.reseau);
    } on ErreurChoufly {
      rethrow;
    } catch (e) {
      final api = ErreurApi.depuis(e);
      throw ErreurChoufly(api.message, reseau: api.reseau);
    }
  }

  // Claude peut prendre plusieurs dizaines de secondes (et un essai de correction).
  static final _long = Options(receiveTimeout: const Duration(minutes: 4));

  @override
  Future<EtatChoufly> etat() =>
      _appel(() => _dio.get('/choufly/etat'), (d) => EtatChoufly.fromJson(d as Map<String, dynamic>));

  @override
  Future<ReponseChoufly> demander(String question, {int? precedenteId}) => _appel(
    () => _dio.post('/choufly/questions', data: {'question': question, 'precedente_id': ?precedenteId}, options: _long),
    (d) => ReponseChoufly.fromJson(d as Map<String, dynamic>),
  );

  @override
  Future<List<QuestionPassee>> historique() => _appel(
    () => _dio.get('/choufly/questions', queryParameters: {'limite': 50}),
    (d) => [for (final q in d as List) QuestionPassee.fromJson(q as Map<String, dynamic>)],
  );

  @override
  Future<ReponseChoufly> relancer(int id) => _appel(
    () => _dio.get('/choufly/questions/$id', options: _long),
    (d) => ReponseChoufly.fromJson(d as Map<String, dynamic>),
  );

  @override
  Future<void> garder(int id, bool garde) =>
      _appel(() => _dio.put('/choufly/questions/$id/garde', data: {'garde': garde}), (_) {});
}

final chouflyApiProvider = Provider<ChouflyApi>((ref) => ChouflyApiDio(ref.watch(dioProvider)));
