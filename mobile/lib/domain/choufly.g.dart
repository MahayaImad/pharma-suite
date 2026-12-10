// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'choufly.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_EtatChoufly _$EtatChouflyFromJson(Map<String, dynamic> json) => _EtatChoufly(
  actif: json['actif'] as bool? ?? false,
  raison: json['raison'] as String?,
  suggestions: (json['suggestions'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
  plafondLignes: (json['plafond_lignes'] as num?)?.toInt() ?? 500,
);

Map<String, dynamic> _$EtatChouflyToJson(_EtatChoufly instance) => <String, dynamic>{
  'actif': instance.actif,
  'raison': instance.raison,
  'suggestions': instance.suggestions,
  'plafond_lignes': instance.plafondLignes,
};

_ColonneChoufly _$ColonneChouflyFromJson(Map<String, dynamic> json) => _ColonneChoufly(
  nom: json['nom'] as String,
  libelle: json['libelle'] as String,
  type: json['type'] as String? ?? 'texte',
);

Map<String, dynamic> _$ColonneChouflyToJson(_ColonneChoufly instance) => <String, dynamic>{
  'nom': instance.nom,
  'libelle': instance.libelle,
  'type': instance.type,
};

_ChiffreCle _$ChiffreCleFromJson(Map<String, dynamic> json) =>
    _ChiffreCle(libelle: json['libelle'] as String, valeur: json['valeur'], type: json['type'] as String? ?? 'texte');

Map<String, dynamic> _$ChiffreCleToJson(_ChiffreCle instance) => <String, dynamic>{
  'libelle': instance.libelle,
  'valeur': instance.valeur,
  'type': instance.type,
};

_ReponseChoufly _$ReponseChouflyFromJson(Map<String, dynamic> json) => _ReponseChoufly(
  id: (json['id'] as num).toInt(),
  le: DateTime.parse(json['le'] as String),
  question: json['question'] as String,
  titre: json['titre'] as String? ?? '',
  comprehension: json['comprehension'] as String? ?? '',
  sql: json['sql'] as String? ?? '',
  colonnes:
      (json['colonnes'] as List<dynamic>?)?.map((e) => ColonneChoufly.fromJson(e as Map<String, dynamic>)).toList() ??
      const [],
  graphique: json['graphique'] as String? ?? 'aucun',
  lignes: (json['lignes'] as List<dynamic>?)?.map((e) => e as List<dynamic>).toList() ?? const [],
  nbLignes: (json['nb_lignes'] as num?)?.toInt() ?? 0,
  tronque: json['tronque'] as bool? ?? false,
  dureeMs: (json['duree_ms'] as num?)?.toInt() ?? 0,
  chiffres:
      (json['chiffres'] as List<dynamic>?)?.map((e) => ChiffreCle.fromJson(e as Map<String, dynamic>)).toList() ??
      const [],
  garde: json['garde'] as bool? ?? false,
);

Map<String, dynamic> _$ReponseChouflyToJson(_ReponseChoufly instance) => <String, dynamic>{
  'id': instance.id,
  'le': instance.le.toIso8601String(),
  'question': instance.question,
  'titre': instance.titre,
  'comprehension': instance.comprehension,
  'sql': instance.sql,
  'colonnes': instance.colonnes,
  'graphique': instance.graphique,
  'lignes': instance.lignes,
  'nb_lignes': instance.nbLignes,
  'tronque': instance.tronque,
  'duree_ms': instance.dureeMs,
  'chiffres': instance.chiffres,
  'garde': instance.garde,
};

_QuestionPassee _$QuestionPasseeFromJson(Map<String, dynamic> json) => _QuestionPassee(
  id: (json['id'] as num).toInt(),
  le: DateTime.parse(json['le'] as String),
  question: json['question'] as String,
  titre: json['titre'] as String?,
  nbLignes: (json['nb_lignes'] as num?)?.toInt(),
  erreur: json['erreur'] as String?,
  garde: json['garde'] as bool? ?? false,
);

Map<String, dynamic> _$QuestionPasseeToJson(_QuestionPassee instance) => <String, dynamic>{
  'id': instance.id,
  'le': instance.le.toIso8601String(),
  'question': instance.question,
  'titre': instance.titre,
  'nb_lignes': instance.nbLignes,
  'erreur': instance.erreur,
  'garde': instance.garde,
};
