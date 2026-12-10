// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'choufly.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$EtatChoufly {

 bool get actif; String? get raison; List<String> get suggestions;@JsonKey(name: 'plafond_lignes') int get plafondLignes;
/// Create a copy of EtatChoufly
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$EtatChouflyCopyWith<EtatChoufly> get copyWith => _$EtatChouflyCopyWithImpl<EtatChoufly>(this as EtatChoufly, _$identity);

  /// Serializes this EtatChoufly to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as EtatChoufly;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is EtatChoufly&&(identical(other.actif, _this.actif) || other.actif == _this.actif)&&(identical(other.raison, _this.raison) || other.raison == _this.raison)&&const DeepCollectionEquality().equals(other.suggestions, _this.suggestions)&&(identical(other.plafondLignes, _this.plafondLignes) || other.plafondLignes == _this.plafondLignes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as EtatChoufly;
  return Object.hash(runtimeType,_this.actif,_this.raison,const DeepCollectionEquality().hash(_this.suggestions),_this.plafondLignes);
}

@override
String toString() {
  final _this = this as EtatChoufly;
  return 'EtatChoufly(actif: ${_this.actif}, raison: ${_this.raison}, suggestions: ${_this.suggestions}, plafondLignes: ${_this.plafondLignes})';
}


}

/// @nodoc
abstract mixin class $EtatChouflyCopyWith<$Res>  {
  factory $EtatChouflyCopyWith(EtatChoufly value, $Res Function(EtatChoufly) _then) = _$EtatChouflyCopyWithImpl;
@useResult
$Res call({
 bool actif, String? raison, List<String> suggestions,@JsonKey(name: 'plafond_lignes') int plafondLignes
});




}
/// @nodoc
class _$EtatChouflyCopyWithImpl<$Res>
    implements $EtatChouflyCopyWith<$Res> {
  _$EtatChouflyCopyWithImpl(this._self, this._then);

  final EtatChoufly _self;
  final $Res Function(EtatChoufly) _then;

/// Create a copy of EtatChoufly
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? actif = null,Object? raison = freezed,Object? suggestions = null,Object? plafondLignes = null,}) {
  return _then(EtatChoufly(
actif: null == actif ? _self.actif : actif // ignore: cast_nullable_to_non_nullable
as bool,raison: freezed == raison ? _self.raison : raison // ignore: cast_nullable_to_non_nullable
as String?,suggestions: null == suggestions ? _self.suggestions : suggestions // ignore: cast_nullable_to_non_nullable
as List<String>,plafondLignes: null == plafondLignes ? _self.plafondLignes : plafondLignes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [EtatChoufly].
extension EtatChouflyPatterns on EtatChoufly {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _EtatChoufly value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _EtatChoufly() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _EtatChoufly value)  $default,){
final _that = this;
switch (_that) {
case _EtatChoufly():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _EtatChoufly value)?  $default,){
final _that = this;
switch (_that) {
case _EtatChoufly() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool actif,  String? raison,  List<String> suggestions, @JsonKey(name: 'plafond_lignes')  int plafondLignes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _EtatChoufly() when $default != null:
return $default(_that.actif,_that.raison,_that.suggestions,_that.plafondLignes);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool actif,  String? raison,  List<String> suggestions, @JsonKey(name: 'plafond_lignes')  int plafondLignes)  $default,) {final _that = this;
switch (_that) {
case _EtatChoufly():
return $default(_that.actif,_that.raison,_that.suggestions,_that.plafondLignes);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool actif,  String? raison,  List<String> suggestions, @JsonKey(name: 'plafond_lignes')  int plafondLignes)?  $default,) {final _that = this;
switch (_that) {
case _EtatChoufly() when $default != null:
return $default(_that.actif,_that.raison,_that.suggestions,_that.plafondLignes);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _EtatChoufly implements EtatChoufly {
  const _EtatChoufly({this.actif = false, this.raison,  List<String> suggestions = const [], @JsonKey(name: 'plafond_lignes') this.plafondLignes = 500}): _suggestions = suggestions;
  factory _EtatChoufly.fromJson(Map<String, dynamic> json) => _$EtatChouflyFromJson(json);

@override@JsonKey() final  bool actif;
@override final  String? raison;
 final  List<String> _suggestions;
@override@JsonKey() List<String> get suggestions {
  if (_suggestions is EqualUnmodifiableListView) return _suggestions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_suggestions);
}

@override@JsonKey(name: 'plafond_lignes') final  int plafondLignes;

/// Create a copy of EtatChoufly
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$EtatChouflyCopyWith<_EtatChoufly> get copyWith => __$EtatChouflyCopyWithImpl<_EtatChoufly>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$EtatChouflyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _EtatChoufly&&(identical(other.actif, actif) || other.actif == actif)&&(identical(other.raison, raison) || other.raison == raison)&&const DeepCollectionEquality().equals(other.suggestions, _suggestions)&&(identical(other.plafondLignes, plafondLignes) || other.plafondLignes == plafondLignes));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,actif,raison,const DeepCollectionEquality().hash(_suggestions),plafondLignes);
}

@override
String toString() {
    return 'EtatChoufly(actif: $actif, raison: $raison, suggestions: $suggestions, plafondLignes: $plafondLignes)';
}


}

/// @nodoc
abstract mixin class _$EtatChouflyCopyWith<$Res> implements $EtatChouflyCopyWith<$Res> {
  factory _$EtatChouflyCopyWith(_EtatChoufly value, $Res Function(_EtatChoufly) _then) = __$EtatChouflyCopyWithImpl;
@override @useResult
$Res call({
 bool actif, String? raison, List<String> suggestions,@JsonKey(name: 'plafond_lignes') int plafondLignes
});




}
/// @nodoc
class __$EtatChouflyCopyWithImpl<$Res>
    implements _$EtatChouflyCopyWith<$Res> {
  __$EtatChouflyCopyWithImpl(this._self, this._then);

  final _EtatChoufly _self;
  final $Res Function(_EtatChoufly) _then;

/// Create a copy of EtatChoufly
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? actif = null,Object? raison = freezed,Object? suggestions = null,Object? plafondLignes = null,}) {
  return _then(_EtatChoufly(
actif: null == actif ? _self.actif : actif // ignore: cast_nullable_to_non_nullable
as bool,raison: freezed == raison ? _self.raison : raison // ignore: cast_nullable_to_non_nullable
as String?,suggestions: null == suggestions ? _self._suggestions : suggestions // ignore: cast_nullable_to_non_nullable
as List<String>,plafondLignes: null == plafondLignes ? _self.plafondLignes : plafondLignes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$ColonneChoufly {

 String get nom; String get libelle; String get type;
/// Create a copy of ColonneChoufly
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ColonneChouflyCopyWith<ColonneChoufly> get copyWith => _$ColonneChouflyCopyWithImpl<ColonneChoufly>(this as ColonneChoufly, _$identity);

  /// Serializes this ColonneChoufly to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ColonneChoufly;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ColonneChoufly&&(identical(other.nom, _this.nom) || other.nom == _this.nom)&&(identical(other.libelle, _this.libelle) || other.libelle == _this.libelle)&&(identical(other.type, _this.type) || other.type == _this.type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ColonneChoufly;
  return Object.hash(runtimeType,_this.nom,_this.libelle,_this.type);
}

@override
String toString() {
  final _this = this as ColonneChoufly;
  return 'ColonneChoufly(nom: ${_this.nom}, libelle: ${_this.libelle}, type: ${_this.type})';
}


}

/// @nodoc
abstract mixin class $ColonneChouflyCopyWith<$Res>  {
  factory $ColonneChouflyCopyWith(ColonneChoufly value, $Res Function(ColonneChoufly) _then) = _$ColonneChouflyCopyWithImpl;
@useResult
$Res call({
 String nom, String libelle, String type
});




}
/// @nodoc
class _$ColonneChouflyCopyWithImpl<$Res>
    implements $ColonneChouflyCopyWith<$Res> {
  _$ColonneChouflyCopyWithImpl(this._self, this._then);

  final ColonneChoufly _self;
  final $Res Function(ColonneChoufly) _then;

/// Create a copy of ColonneChoufly
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? nom = null,Object? libelle = null,Object? type = null,}) {
  return _then(ColonneChoufly(
nom: null == nom ? _self.nom : nom // ignore: cast_nullable_to_non_nullable
as String,libelle: null == libelle ? _self.libelle : libelle // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ColonneChoufly].
extension ColonneChouflyPatterns on ColonneChoufly {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ColonneChoufly value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ColonneChoufly() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ColonneChoufly value)  $default,){
final _that = this;
switch (_that) {
case _ColonneChoufly():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ColonneChoufly value)?  $default,){
final _that = this;
switch (_that) {
case _ColonneChoufly() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String nom,  String libelle,  String type)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ColonneChoufly() when $default != null:
return $default(_that.nom,_that.libelle,_that.type);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String nom,  String libelle,  String type)  $default,) {final _that = this;
switch (_that) {
case _ColonneChoufly():
return $default(_that.nom,_that.libelle,_that.type);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String nom,  String libelle,  String type)?  $default,) {final _that = this;
switch (_that) {
case _ColonneChoufly() when $default != null:
return $default(_that.nom,_that.libelle,_that.type);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ColonneChoufly implements ColonneChoufly {
  const _ColonneChoufly({required this.nom, required this.libelle, this.type = 'texte'});
  factory _ColonneChoufly.fromJson(Map<String, dynamic> json) => _$ColonneChouflyFromJson(json);

@override final  String nom;
@override final  String libelle;
@override@JsonKey() final  String type;

/// Create a copy of ColonneChoufly
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ColonneChouflyCopyWith<_ColonneChoufly> get copyWith => __$ColonneChouflyCopyWithImpl<_ColonneChoufly>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ColonneChouflyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ColonneChoufly&&(identical(other.nom, nom) || other.nom == nom)&&(identical(other.libelle, libelle) || other.libelle == libelle)&&(identical(other.type, type) || other.type == type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,nom,libelle,type);
}

@override
String toString() {
    return 'ColonneChoufly(nom: $nom, libelle: $libelle, type: $type)';
}


}

/// @nodoc
abstract mixin class _$ColonneChouflyCopyWith<$Res> implements $ColonneChouflyCopyWith<$Res> {
  factory _$ColonneChouflyCopyWith(_ColonneChoufly value, $Res Function(_ColonneChoufly) _then) = __$ColonneChouflyCopyWithImpl;
@override @useResult
$Res call({
 String nom, String libelle, String type
});




}
/// @nodoc
class __$ColonneChouflyCopyWithImpl<$Res>
    implements _$ColonneChouflyCopyWith<$Res> {
  __$ColonneChouflyCopyWithImpl(this._self, this._then);

  final _ColonneChoufly _self;
  final $Res Function(_ColonneChoufly) _then;

/// Create a copy of ColonneChoufly
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? nom = null,Object? libelle = null,Object? type = null,}) {
  return _then(_ColonneChoufly(
nom: null == nom ? _self.nom : nom // ignore: cast_nullable_to_non_nullable
as String,libelle: null == libelle ? _self.libelle : libelle // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ChiffreCle {

 String get libelle; Object? get valeur; String get type;
/// Create a copy of ChiffreCle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChiffreCleCopyWith<ChiffreCle> get copyWith => _$ChiffreCleCopyWithImpl<ChiffreCle>(this as ChiffreCle, _$identity);

  /// Serializes this ChiffreCle to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ChiffreCle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChiffreCle&&(identical(other.libelle, _this.libelle) || other.libelle == _this.libelle)&&const DeepCollectionEquality().equals(other.valeur, _this.valeur)&&(identical(other.type, _this.type) || other.type == _this.type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ChiffreCle;
  return Object.hash(runtimeType,_this.libelle,const DeepCollectionEquality().hash(_this.valeur),_this.type);
}

@override
String toString() {
  final _this = this as ChiffreCle;
  return 'ChiffreCle(libelle: ${_this.libelle}, valeur: ${_this.valeur}, type: ${_this.type})';
}


}

/// @nodoc
abstract mixin class $ChiffreCleCopyWith<$Res>  {
  factory $ChiffreCleCopyWith(ChiffreCle value, $Res Function(ChiffreCle) _then) = _$ChiffreCleCopyWithImpl;
@useResult
$Res call({
 String libelle, Object? valeur, String type
});




}
/// @nodoc
class _$ChiffreCleCopyWithImpl<$Res>
    implements $ChiffreCleCopyWith<$Res> {
  _$ChiffreCleCopyWithImpl(this._self, this._then);

  final ChiffreCle _self;
  final $Res Function(ChiffreCle) _then;

/// Create a copy of ChiffreCle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? libelle = null,Object? valeur = freezed,Object? type = null,}) {
  return _then(ChiffreCle(
libelle: null == libelle ? _self.libelle : libelle // ignore: cast_nullable_to_non_nullable
as String,valeur: freezed == valeur ? _self.valeur : valeur ,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [ChiffreCle].
extension ChiffreClePatterns on ChiffreCle {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChiffreCle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChiffreCle() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChiffreCle value)  $default,){
final _that = this;
switch (_that) {
case _ChiffreCle():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChiffreCle value)?  $default,){
final _that = this;
switch (_that) {
case _ChiffreCle() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String libelle,  Object? valeur,  String type)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChiffreCle() when $default != null:
return $default(_that.libelle,_that.valeur,_that.type);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String libelle,  Object? valeur,  String type)  $default,) {final _that = this;
switch (_that) {
case _ChiffreCle():
return $default(_that.libelle,_that.valeur,_that.type);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String libelle,  Object? valeur,  String type)?  $default,) {final _that = this;
switch (_that) {
case _ChiffreCle() when $default != null:
return $default(_that.libelle,_that.valeur,_that.type);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ChiffreCle implements ChiffreCle {
  const _ChiffreCle({required this.libelle, this.valeur, this.type = 'texte'});
  factory _ChiffreCle.fromJson(Map<String, dynamic> json) => _$ChiffreCleFromJson(json);

@override final  String libelle;
@override final  Object? valeur;
@override@JsonKey() final  String type;

/// Create a copy of ChiffreCle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChiffreCleCopyWith<_ChiffreCle> get copyWith => __$ChiffreCleCopyWithImpl<_ChiffreCle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ChiffreCleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChiffreCle&&(identical(other.libelle, libelle) || other.libelle == libelle)&&const DeepCollectionEquality().equals(other.valeur, valeur)&&(identical(other.type, type) || other.type == type));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,libelle,const DeepCollectionEquality().hash(valeur),type);
}

@override
String toString() {
    return 'ChiffreCle(libelle: $libelle, valeur: $valeur, type: $type)';
}


}

/// @nodoc
abstract mixin class _$ChiffreCleCopyWith<$Res> implements $ChiffreCleCopyWith<$Res> {
  factory _$ChiffreCleCopyWith(_ChiffreCle value, $Res Function(_ChiffreCle) _then) = __$ChiffreCleCopyWithImpl;
@override @useResult
$Res call({
 String libelle, Object? valeur, String type
});




}
/// @nodoc
class __$ChiffreCleCopyWithImpl<$Res>
    implements _$ChiffreCleCopyWith<$Res> {
  __$ChiffreCleCopyWithImpl(this._self, this._then);

  final _ChiffreCle _self;
  final $Res Function(_ChiffreCle) _then;

/// Create a copy of ChiffreCle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? libelle = null,Object? valeur = freezed,Object? type = null,}) {
  return _then(_ChiffreCle(
libelle: null == libelle ? _self.libelle : libelle // ignore: cast_nullable_to_non_nullable
as String,valeur: freezed == valeur ? _self.valeur : valeur ,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$ReponseChoufly {

 int get id; DateTime get le; String get question; String get titre; String get comprehension; String get sql; List<ColonneChoufly> get colonnes; String get graphique; List<List<Object?>> get lignes;@JsonKey(name: 'nb_lignes') int get nbLignes; bool get tronque;@JsonKey(name: 'duree_ms') int get dureeMs; List<ChiffreCle> get chiffres; bool get garde;
/// Create a copy of ReponseChoufly
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReponseChouflyCopyWith<ReponseChoufly> get copyWith => _$ReponseChouflyCopyWithImpl<ReponseChoufly>(this as ReponseChoufly, _$identity);

  /// Serializes this ReponseChoufly to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ReponseChoufly;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReponseChoufly&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.le, _this.le) || other.le == _this.le)&&(identical(other.question, _this.question) || other.question == _this.question)&&(identical(other.titre, _this.titre) || other.titre == _this.titre)&&(identical(other.comprehension, _this.comprehension) || other.comprehension == _this.comprehension)&&(identical(other.sql, _this.sql) || other.sql == _this.sql)&&const DeepCollectionEquality().equals(other.colonnes, _this.colonnes)&&(identical(other.graphique, _this.graphique) || other.graphique == _this.graphique)&&const DeepCollectionEquality().equals(other.lignes, _this.lignes)&&(identical(other.nbLignes, _this.nbLignes) || other.nbLignes == _this.nbLignes)&&(identical(other.tronque, _this.tronque) || other.tronque == _this.tronque)&&(identical(other.dureeMs, _this.dureeMs) || other.dureeMs == _this.dureeMs)&&const DeepCollectionEquality().equals(other.chiffres, _this.chiffres)&&(identical(other.garde, _this.garde) || other.garde == _this.garde));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ReponseChoufly;
  return Object.hash(runtimeType,_this.id,_this.le,_this.question,_this.titre,_this.comprehension,_this.sql,const DeepCollectionEquality().hash(_this.colonnes),_this.graphique,const DeepCollectionEquality().hash(_this.lignes),_this.nbLignes,_this.tronque,_this.dureeMs,const DeepCollectionEquality().hash(_this.chiffres),_this.garde);
}

@override
String toString() {
  final _this = this as ReponseChoufly;
  return 'ReponseChoufly(id: ${_this.id}, le: ${_this.le}, question: ${_this.question}, titre: ${_this.titre}, comprehension: ${_this.comprehension}, sql: ${_this.sql}, colonnes: ${_this.colonnes}, graphique: ${_this.graphique}, lignes: ${_this.lignes}, nbLignes: ${_this.nbLignes}, tronque: ${_this.tronque}, dureeMs: ${_this.dureeMs}, chiffres: ${_this.chiffres}, garde: ${_this.garde})';
}


}

/// @nodoc
abstract mixin class $ReponseChouflyCopyWith<$Res>  {
  factory $ReponseChouflyCopyWith(ReponseChoufly value, $Res Function(ReponseChoufly) _then) = _$ReponseChouflyCopyWithImpl;
@useResult
$Res call({
 int id, DateTime le, String question, String titre, String comprehension, String sql, List<ColonneChoufly> colonnes, String graphique, List<List<Object?>> lignes,@JsonKey(name: 'nb_lignes') int nbLignes, bool tronque,@JsonKey(name: 'duree_ms') int dureeMs, List<ChiffreCle> chiffres, bool garde
});




}
/// @nodoc
class _$ReponseChouflyCopyWithImpl<$Res>
    implements $ReponseChouflyCopyWith<$Res> {
  _$ReponseChouflyCopyWithImpl(this._self, this._then);

  final ReponseChoufly _self;
  final $Res Function(ReponseChoufly) _then;

/// Create a copy of ReponseChoufly
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? le = null,Object? question = null,Object? titre = null,Object? comprehension = null,Object? sql = null,Object? colonnes = null,Object? graphique = null,Object? lignes = null,Object? nbLignes = null,Object? tronque = null,Object? dureeMs = null,Object? chiffres = null,Object? garde = null,}) {
  return _then(ReponseChoufly(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,le: null == le ? _self.le : le // ignore: cast_nullable_to_non_nullable
as DateTime,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,titre: null == titre ? _self.titre : titre // ignore: cast_nullable_to_non_nullable
as String,comprehension: null == comprehension ? _self.comprehension : comprehension // ignore: cast_nullable_to_non_nullable
as String,sql: null == sql ? _self.sql : sql // ignore: cast_nullable_to_non_nullable
as String,colonnes: null == colonnes ? _self.colonnes : colonnes // ignore: cast_nullable_to_non_nullable
as List<ColonneChoufly>,graphique: null == graphique ? _self.graphique : graphique // ignore: cast_nullable_to_non_nullable
as String,lignes: null == lignes ? _self.lignes : lignes // ignore: cast_nullable_to_non_nullable
as List<List<Object?>>,nbLignes: null == nbLignes ? _self.nbLignes : nbLignes // ignore: cast_nullable_to_non_nullable
as int,tronque: null == tronque ? _self.tronque : tronque // ignore: cast_nullable_to_non_nullable
as bool,dureeMs: null == dureeMs ? _self.dureeMs : dureeMs // ignore: cast_nullable_to_non_nullable
as int,chiffres: null == chiffres ? _self.chiffres : chiffres // ignore: cast_nullable_to_non_nullable
as List<ChiffreCle>,garde: null == garde ? _self.garde : garde // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ReponseChoufly].
extension ReponseChouflyPatterns on ReponseChoufly {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReponseChoufly value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReponseChoufly() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReponseChoufly value)  $default,){
final _that = this;
switch (_that) {
case _ReponseChoufly():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReponseChoufly value)?  $default,){
final _that = this;
switch (_that) {
case _ReponseChoufly() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  DateTime le,  String question,  String titre,  String comprehension,  String sql,  List<ColonneChoufly> colonnes,  String graphique,  List<List<Object?>> lignes, @JsonKey(name: 'nb_lignes')  int nbLignes,  bool tronque, @JsonKey(name: 'duree_ms')  int dureeMs,  List<ChiffreCle> chiffres,  bool garde)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReponseChoufly() when $default != null:
return $default(_that.id,_that.le,_that.question,_that.titre,_that.comprehension,_that.sql,_that.colonnes,_that.graphique,_that.lignes,_that.nbLignes,_that.tronque,_that.dureeMs,_that.chiffres,_that.garde);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  DateTime le,  String question,  String titre,  String comprehension,  String sql,  List<ColonneChoufly> colonnes,  String graphique,  List<List<Object?>> lignes, @JsonKey(name: 'nb_lignes')  int nbLignes,  bool tronque, @JsonKey(name: 'duree_ms')  int dureeMs,  List<ChiffreCle> chiffres,  bool garde)  $default,) {final _that = this;
switch (_that) {
case _ReponseChoufly():
return $default(_that.id,_that.le,_that.question,_that.titre,_that.comprehension,_that.sql,_that.colonnes,_that.graphique,_that.lignes,_that.nbLignes,_that.tronque,_that.dureeMs,_that.chiffres,_that.garde);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  DateTime le,  String question,  String titre,  String comprehension,  String sql,  List<ColonneChoufly> colonnes,  String graphique,  List<List<Object?>> lignes, @JsonKey(name: 'nb_lignes')  int nbLignes,  bool tronque, @JsonKey(name: 'duree_ms')  int dureeMs,  List<ChiffreCle> chiffres,  bool garde)?  $default,) {final _that = this;
switch (_that) {
case _ReponseChoufly() when $default != null:
return $default(_that.id,_that.le,_that.question,_that.titre,_that.comprehension,_that.sql,_that.colonnes,_that.graphique,_that.lignes,_that.nbLignes,_that.tronque,_that.dureeMs,_that.chiffres,_that.garde);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ReponseChoufly extends ReponseChoufly {
  const _ReponseChoufly({required this.id, required this.le, required this.question, this.titre = '', this.comprehension = '', this.sql = '',  List<ColonneChoufly> colonnes = const [], this.graphique = 'aucun',  List<List<Object?>> lignes = const [], @JsonKey(name: 'nb_lignes') this.nbLignes = 0, this.tronque = false, @JsonKey(name: 'duree_ms') this.dureeMs = 0,  List<ChiffreCle> chiffres = const [], this.garde = false}): _colonnes = colonnes,_lignes = lignes,_chiffres = chiffres,super._();
  factory _ReponseChoufly.fromJson(Map<String, dynamic> json) => _$ReponseChouflyFromJson(json);

@override final  int id;
@override final  DateTime le;
@override final  String question;
@override@JsonKey() final  String titre;
@override@JsonKey() final  String comprehension;
@override@JsonKey() final  String sql;
 final  List<ColonneChoufly> _colonnes;
@override@JsonKey() List<ColonneChoufly> get colonnes {
  if (_colonnes is EqualUnmodifiableListView) return _colonnes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_colonnes);
}

@override@JsonKey() final  String graphique;
 final  List<List<Object?>> _lignes;
@override@JsonKey() List<List<Object?>> get lignes {
  if (_lignes is EqualUnmodifiableListView) return _lignes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lignes);
}

@override@JsonKey(name: 'nb_lignes') final  int nbLignes;
@override@JsonKey() final  bool tronque;
@override@JsonKey(name: 'duree_ms') final  int dureeMs;
 final  List<ChiffreCle> _chiffres;
@override@JsonKey() List<ChiffreCle> get chiffres {
  if (_chiffres is EqualUnmodifiableListView) return _chiffres;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chiffres);
}

@override@JsonKey() final  bool garde;

/// Create a copy of ReponseChoufly
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReponseChouflyCopyWith<_ReponseChoufly> get copyWith => __$ReponseChouflyCopyWithImpl<_ReponseChoufly>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ReponseChouflyToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReponseChoufly&&(identical(other.id, id) || other.id == id)&&(identical(other.le, le) || other.le == le)&&(identical(other.question, question) || other.question == question)&&(identical(other.titre, titre) || other.titre == titre)&&(identical(other.comprehension, comprehension) || other.comprehension == comprehension)&&(identical(other.sql, sql) || other.sql == sql)&&const DeepCollectionEquality().equals(other.colonnes, _colonnes)&&(identical(other.graphique, graphique) || other.graphique == graphique)&&const DeepCollectionEquality().equals(other.lignes, _lignes)&&(identical(other.nbLignes, nbLignes) || other.nbLignes == nbLignes)&&(identical(other.tronque, tronque) || other.tronque == tronque)&&(identical(other.dureeMs, dureeMs) || other.dureeMs == dureeMs)&&const DeepCollectionEquality().equals(other.chiffres, _chiffres)&&(identical(other.garde, garde) || other.garde == garde));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,le,question,titre,comprehension,sql,const DeepCollectionEquality().hash(_colonnes),graphique,const DeepCollectionEquality().hash(_lignes),nbLignes,tronque,dureeMs,const DeepCollectionEquality().hash(_chiffres),garde);
}

@override
String toString() {
    return 'ReponseChoufly(id: $id, le: $le, question: $question, titre: $titre, comprehension: $comprehension, sql: $sql, colonnes: $colonnes, graphique: $graphique, lignes: $lignes, nbLignes: $nbLignes, tronque: $tronque, dureeMs: $dureeMs, chiffres: $chiffres, garde: $garde)';
}


}

/// @nodoc
abstract mixin class _$ReponseChouflyCopyWith<$Res> implements $ReponseChouflyCopyWith<$Res> {
  factory _$ReponseChouflyCopyWith(_ReponseChoufly value, $Res Function(_ReponseChoufly) _then) = __$ReponseChouflyCopyWithImpl;
@override @useResult
$Res call({
 int id, DateTime le, String question, String titre, String comprehension, String sql, List<ColonneChoufly> colonnes, String graphique, List<List<Object?>> lignes,@JsonKey(name: 'nb_lignes') int nbLignes, bool tronque,@JsonKey(name: 'duree_ms') int dureeMs, List<ChiffreCle> chiffres, bool garde
});




}
/// @nodoc
class __$ReponseChouflyCopyWithImpl<$Res>
    implements _$ReponseChouflyCopyWith<$Res> {
  __$ReponseChouflyCopyWithImpl(this._self, this._then);

  final _ReponseChoufly _self;
  final $Res Function(_ReponseChoufly) _then;

/// Create a copy of ReponseChoufly
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? le = null,Object? question = null,Object? titre = null,Object? comprehension = null,Object? sql = null,Object? colonnes = null,Object? graphique = null,Object? lignes = null,Object? nbLignes = null,Object? tronque = null,Object? dureeMs = null,Object? chiffres = null,Object? garde = null,}) {
  return _then(_ReponseChoufly(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,le: null == le ? _self.le : le // ignore: cast_nullable_to_non_nullable
as DateTime,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,titre: null == titre ? _self.titre : titre // ignore: cast_nullable_to_non_nullable
as String,comprehension: null == comprehension ? _self.comprehension : comprehension // ignore: cast_nullable_to_non_nullable
as String,sql: null == sql ? _self.sql : sql // ignore: cast_nullable_to_non_nullable
as String,colonnes: null == colonnes ? _self._colonnes : colonnes // ignore: cast_nullable_to_non_nullable
as List<ColonneChoufly>,graphique: null == graphique ? _self.graphique : graphique // ignore: cast_nullable_to_non_nullable
as String,lignes: null == lignes ? _self._lignes : lignes // ignore: cast_nullable_to_non_nullable
as List<List<Object?>>,nbLignes: null == nbLignes ? _self.nbLignes : nbLignes // ignore: cast_nullable_to_non_nullable
as int,tronque: null == tronque ? _self.tronque : tronque // ignore: cast_nullable_to_non_nullable
as bool,dureeMs: null == dureeMs ? _self.dureeMs : dureeMs // ignore: cast_nullable_to_non_nullable
as int,chiffres: null == chiffres ? _self._chiffres : chiffres // ignore: cast_nullable_to_non_nullable
as List<ChiffreCle>,garde: null == garde ? _self.garde : garde // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$QuestionPassee {

 int get id; DateTime get le; String get question; String? get titre;@JsonKey(name: 'nb_lignes') int? get nbLignes; String? get erreur; bool get garde;
/// Create a copy of QuestionPassee
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QuestionPasseeCopyWith<QuestionPassee> get copyWith => _$QuestionPasseeCopyWithImpl<QuestionPassee>(this as QuestionPassee, _$identity);

  /// Serializes this QuestionPassee to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as QuestionPassee;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QuestionPassee&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.le, _this.le) || other.le == _this.le)&&(identical(other.question, _this.question) || other.question == _this.question)&&(identical(other.titre, _this.titre) || other.titre == _this.titre)&&(identical(other.nbLignes, _this.nbLignes) || other.nbLignes == _this.nbLignes)&&(identical(other.erreur, _this.erreur) || other.erreur == _this.erreur)&&(identical(other.garde, _this.garde) || other.garde == _this.garde));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as QuestionPassee;
  return Object.hash(runtimeType,_this.id,_this.le,_this.question,_this.titre,_this.nbLignes,_this.erreur,_this.garde);
}

@override
String toString() {
  final _this = this as QuestionPassee;
  return 'QuestionPassee(id: ${_this.id}, le: ${_this.le}, question: ${_this.question}, titre: ${_this.titre}, nbLignes: ${_this.nbLignes}, erreur: ${_this.erreur}, garde: ${_this.garde})';
}


}

/// @nodoc
abstract mixin class $QuestionPasseeCopyWith<$Res>  {
  factory $QuestionPasseeCopyWith(QuestionPassee value, $Res Function(QuestionPassee) _then) = _$QuestionPasseeCopyWithImpl;
@useResult
$Res call({
 int id, DateTime le, String question, String? titre,@JsonKey(name: 'nb_lignes') int? nbLignes, String? erreur, bool garde
});




}
/// @nodoc
class _$QuestionPasseeCopyWithImpl<$Res>
    implements $QuestionPasseeCopyWith<$Res> {
  _$QuestionPasseeCopyWithImpl(this._self, this._then);

  final QuestionPassee _self;
  final $Res Function(QuestionPassee) _then;

/// Create a copy of QuestionPassee
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? le = null,Object? question = null,Object? titre = freezed,Object? nbLignes = freezed,Object? erreur = freezed,Object? garde = null,}) {
  return _then(QuestionPassee(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,le: null == le ? _self.le : le // ignore: cast_nullable_to_non_nullable
as DateTime,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,titre: freezed == titre ? _self.titre : titre // ignore: cast_nullable_to_non_nullable
as String?,nbLignes: freezed == nbLignes ? _self.nbLignes : nbLignes // ignore: cast_nullable_to_non_nullable
as int?,erreur: freezed == erreur ? _self.erreur : erreur // ignore: cast_nullable_to_non_nullable
as String?,garde: null == garde ? _self.garde : garde // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [QuestionPassee].
extension QuestionPasseePatterns on QuestionPassee {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QuestionPassee value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QuestionPassee() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QuestionPassee value)  $default,){
final _that = this;
switch (_that) {
case _QuestionPassee():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QuestionPassee value)?  $default,){
final _that = this;
switch (_that) {
case _QuestionPassee() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  DateTime le,  String question,  String? titre, @JsonKey(name: 'nb_lignes')  int? nbLignes,  String? erreur,  bool garde)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QuestionPassee() when $default != null:
return $default(_that.id,_that.le,_that.question,_that.titre,_that.nbLignes,_that.erreur,_that.garde);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  DateTime le,  String question,  String? titre, @JsonKey(name: 'nb_lignes')  int? nbLignes,  String? erreur,  bool garde)  $default,) {final _that = this;
switch (_that) {
case _QuestionPassee():
return $default(_that.id,_that.le,_that.question,_that.titre,_that.nbLignes,_that.erreur,_that.garde);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  DateTime le,  String question,  String? titre, @JsonKey(name: 'nb_lignes')  int? nbLignes,  String? erreur,  bool garde)?  $default,) {final _that = this;
switch (_that) {
case _QuestionPassee() when $default != null:
return $default(_that.id,_that.le,_that.question,_that.titre,_that.nbLignes,_that.erreur,_that.garde);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QuestionPassee implements QuestionPassee {
  const _QuestionPassee({required this.id, required this.le, required this.question, this.titre, @JsonKey(name: 'nb_lignes') this.nbLignes, this.erreur, this.garde = false});
  factory _QuestionPassee.fromJson(Map<String, dynamic> json) => _$QuestionPasseeFromJson(json);

@override final  int id;
@override final  DateTime le;
@override final  String question;
@override final  String? titre;
@override@JsonKey(name: 'nb_lignes') final  int? nbLignes;
@override final  String? erreur;
@override@JsonKey() final  bool garde;

/// Create a copy of QuestionPassee
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QuestionPasseeCopyWith<_QuestionPassee> get copyWith => __$QuestionPasseeCopyWithImpl<_QuestionPassee>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QuestionPasseeToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _QuestionPassee&&(identical(other.id, id) || other.id == id)&&(identical(other.le, le) || other.le == le)&&(identical(other.question, question) || other.question == question)&&(identical(other.titre, titre) || other.titre == titre)&&(identical(other.nbLignes, nbLignes) || other.nbLignes == nbLignes)&&(identical(other.erreur, erreur) || other.erreur == erreur)&&(identical(other.garde, garde) || other.garde == garde));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,le,question,titre,nbLignes,erreur,garde);
}

@override
String toString() {
    return 'QuestionPassee(id: $id, le: $le, question: $question, titre: $titre, nbLignes: $nbLignes, erreur: $erreur, garde: $garde)';
}


}

/// @nodoc
abstract mixin class _$QuestionPasseeCopyWith<$Res> implements $QuestionPasseeCopyWith<$Res> {
  factory _$QuestionPasseeCopyWith(_QuestionPassee value, $Res Function(_QuestionPassee) _then) = __$QuestionPasseeCopyWithImpl;
@override @useResult
$Res call({
 int id, DateTime le, String question, String? titre,@JsonKey(name: 'nb_lignes') int? nbLignes, String? erreur, bool garde
});




}
/// @nodoc
class __$QuestionPasseeCopyWithImpl<$Res>
    implements _$QuestionPasseeCopyWith<$Res> {
  __$QuestionPasseeCopyWithImpl(this._self, this._then);

  final _QuestionPassee _self;
  final $Res Function(_QuestionPassee) _then;

/// Create a copy of QuestionPassee
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? le = null,Object? question = null,Object? titre = freezed,Object? nbLignes = freezed,Object? erreur = freezed,Object? garde = null,}) {
  return _then(_QuestionPassee(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,le: null == le ? _self.le : le // ignore: cast_nullable_to_non_nullable
as DateTime,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,titre: freezed == titre ? _self.titre : titre // ignore: cast_nullable_to_non_nullable
as String?,nbLignes: freezed == nbLignes ? _self.nbLignes : nbLignes // ignore: cast_nullable_to_non_nullable
as int?,erreur: freezed == erreur ? _self.erreur : erreur // ignore: cast_nullable_to_non_nullable
as String?,garde: null == garde ? _self.garde : garde // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
