// Choufly : questions sur les données, en lecture seule — Dart pur.
import 'package:freezed_annotation/freezed_annotation.dart';

import 'format.dart';

part 'choufly.freezed.dart';
part 'choufly.g.dart';

/// Choufly est-il prêt, et les questions suggérées.
@freezed
abstract class EtatChoufly with _$EtatChoufly {
  const factory EtatChoufly({
    @Default(false) bool actif,
    String? raison,
    @Default([]) List<String> suggestions,
    @JsonKey(name: 'plafond_lignes') @Default(500) int plafondLignes,
  }) = _EtatChoufly;

  factory EtatChoufly.fromJson(Map<String, dynamic> json) => _$EtatChouflyFromJson(json);
}

/// Une colonne du résultat : « montant », « nombre », « pourcentage », « date » ou « texte ».
@freezed
abstract class ColonneChoufly with _$ColonneChoufly {
  const factory ColonneChoufly({required String nom, required String libelle, @Default('texte') String type}) =
      _ColonneChoufly;

  factory ColonneChoufly.fromJson(Map<String, dynamic> json) => _$ColonneChouflyFromJson(json);
}

/// Un chiffre en tête du résultat (total, moyenne, en tête).
@freezed
abstract class ChiffreCle with _$ChiffreCle {
  const factory ChiffreCle({required String libelle, Object? valeur, @Default('texte') String type}) = _ChiffreCle;

  factory ChiffreCle.fromJson(Map<String, dynamic> json) => _$ChiffreCleFromJson(json);
}

/// La réponse à une question : la requête et son résultat, mis en forme sur place.
@freezed
abstract class ReponseChoufly with _$ReponseChoufly {
  const ReponseChoufly._();

  const factory ReponseChoufly({
    required int id,
    required DateTime le,
    required String question,
    @Default('') String titre,
    @Default('') String comprehension,
    @Default('') String sql,
    @Default([]) List<ColonneChoufly> colonnes,
    @Default('aucun') String graphique,
    @Default([]) List<List<Object?>> lignes,
    @JsonKey(name: 'nb_lignes') @Default(0) int nbLignes,
    @Default(false) bool tronque,
    @JsonKey(name: 'duree_ms') @Default(0) int dureeMs,
    @Default([]) List<ChiffreCle> chiffres,
    @Default(false) bool garde,
  }) = _ReponseChoufly;

  factory ReponseChoufly.fromJson(Map<String, dynamic> json) => _$ReponseChouflyFromJson(json);

  /// Une seule valeur : elle s'affiche en grand, sans tableau.
  bool get valeurUnique => lignes.length == 1 && colonnes.length == 1;

  bool get aGraphique => graphique == 'barres' || graphique == 'courbe';

  /// « 5 lignes · 0,4 s », « 500 premières lignes · 1,2 s ».
  String get resume {
    final n = tronque ? '$nbLignes premières lignes' : (nbLignes <= 1 ? '$nbLignes ligne' : '$nbLignes lignes');
    return '$n · ${decimal(dureeMs / 1000)} s';
  }

  /// Le résultat en CSV (séparateur « ; », comme Excel en français).
  String get csv {
    String champ(Object? v) {
      final t = v == null ? '' : '$v';
      return t.contains(RegExp('[;"\n]')) ? '"${t.replaceAll('"', '""')}"' : t;
    }

    return [
      [for (final c in colonnes) champ(c.libelle)].join(';'),
      for (final l in lignes) [for (final v in l) champ(v is double ? '$v'.replaceAll('.', ',') : v)].join(';'),
    ].join('\n');
  }
}

/// Une question du journal (sans son résultat).
@freezed
abstract class QuestionPassee with _$QuestionPassee {
  const factory QuestionPassee({
    required int id,
    required DateTime le,
    required String question,
    String? titre,
    @JsonKey(name: 'nb_lignes') int? nbLignes,
    String? erreur,
    @Default(false) bool garde,
  }) = _QuestionPassee;

  factory QuestionPassee.fromJson(Map<String, dynamic> json) => _$QuestionPasseeFromJson(json);
}

/// Une valeur de cellule, selon le type de sa colonne.
String cellule(Object? valeur, String type) {
  if (valeur == null) return '—';
  if (valeur is num) {
    return switch (type) {
      'montant' => dinars(valeur),
      'pourcentage' => pourcent(valeur.toDouble()),
      _ => valeur == valeur.roundToDouble() ? entier(valeur) : decimal(valeur, chiffres: 2),
    };
  }
  if (type == 'date' && valeur is String) {
    final d = DateTime.tryParse(valeur);
    if (d != null) return valeur.length > 10 ? '${date(d)} ${valeur.substring(11, 16)}' : date(d);
  }
  return '$valeur';
}

/// Valeur d'un chiffre clé, plus courte qu'une cellule pour les grands montants.
String chiffre(ChiffreCle c) => switch (c.valeur) {
  final num v when c.type == 'montant' && v.abs() >= 1e7 => dinarsCourt(v),
  final v => cellule(v, c.type),
};

/// Groupes de l'historique : gardées, aujourd'hui, cette semaine, plus anciennes.
List<(String, List<QuestionPassee>)> groupesHistorique(List<QuestionPassee> questions, DateTime maintenant) {
  final jour = DateTime(maintenant.year, maintenant.month, maintenant.day);
  final groupes = <String, List<QuestionPassee>>{
    'Gardées': [],
    "Aujourd'hui": [],
    'Cette semaine': [],
    'Plus anciennes': [],
  };
  for (final q in questions) {
    final l = heureAlger(q.le);
    final j = DateTime(l.year, l.month, l.day);
    final cle = q.garde
        ? 'Gardées'
        : !j.isBefore(jour)
        ? "Aujourd'hui"
        : jour.difference(j).inDays < 7
        ? 'Cette semaine'
        : 'Plus anciennes';
    groupes[cle]!.add(q);
  }
  return [
    for (final e in groupes.entries)
      if (e.value.isNotEmpty) (e.key, e.value),
  ];
}
