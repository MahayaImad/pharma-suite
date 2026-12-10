// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'choufly_providers.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ResultatChoufly {

 ReponseChoufly? get reponse; String? get enCours; ErreurChoufly? get erreur;
/// Create a copy of ResultatChoufly
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ResultatChouflyCopyWith<ResultatChoufly> get copyWith => _$ResultatChouflyCopyWithImpl<ResultatChoufly>(this as ResultatChoufly, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ResultatChoufly;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ResultatChoufly&&(identical(other.reponse, _this.reponse) || other.reponse == _this.reponse)&&(identical(other.enCours, _this.enCours) || other.enCours == _this.enCours)&&(identical(other.erreur, _this.erreur) || other.erreur == _this.erreur));
}


@override
int get hashCode {
  final _this = this as ResultatChoufly;
  return Object.hash(runtimeType,_this.reponse,_this.enCours,_this.erreur);
}

@override
String toString() {
  final _this = this as ResultatChoufly;
  return 'ResultatChoufly(reponse: ${_this.reponse}, enCours: ${_this.enCours}, erreur: ${_this.erreur})';
}


}

/// @nodoc
abstract mixin class $ResultatChouflyCopyWith<$Res>  {
  factory $ResultatChouflyCopyWith(ResultatChoufly value, $Res Function(ResultatChoufly) _then) = _$ResultatChouflyCopyWithImpl;
@useResult
$Res call({
 ReponseChoufly? reponse, String? enCours, ErreurChoufly? erreur
});


$ReponseChouflyCopyWith<$Res>? get reponse;

}
/// @nodoc
class _$ResultatChouflyCopyWithImpl<$Res>
    implements $ResultatChouflyCopyWith<$Res> {
  _$ResultatChouflyCopyWithImpl(this._self, this._then);

  final ResultatChoufly _self;
  final $Res Function(ResultatChoufly) _then;

/// Create a copy of ResultatChoufly
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? reponse = freezed,Object? enCours = freezed,Object? erreur = freezed,}) {
  return _then(ResultatChoufly(
reponse: freezed == reponse ? _self.reponse : reponse // ignore: cast_nullable_to_non_nullable
as ReponseChoufly?,enCours: freezed == enCours ? _self.enCours : enCours // ignore: cast_nullable_to_non_nullable
as String?,erreur: freezed == erreur ? _self.erreur : erreur // ignore: cast_nullable_to_non_nullable
as ErreurChoufly?,
  ));
}
/// Create a copy of ResultatChoufly
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReponseChouflyCopyWith<$Res>? get reponse {
    if (_self.reponse == null) {
    return null;
  }

  return $ReponseChouflyCopyWith<$Res>(_self.reponse!, (value) {
    return _then(_self.copyWith(reponse: value));
  });
}
}


/// Adds pattern-matching-related methods to [ResultatChoufly].
extension ResultatChouflyPatterns on ResultatChoufly {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ResultatChoufly value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ResultatChoufly() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ResultatChoufly value)  $default,){
final _that = this;
switch (_that) {
case _ResultatChoufly():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ResultatChoufly value)?  $default,){
final _that = this;
switch (_that) {
case _ResultatChoufly() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ReponseChoufly? reponse,  String? enCours,  ErreurChoufly? erreur)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ResultatChoufly() when $default != null:
return $default(_that.reponse,_that.enCours,_that.erreur);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ReponseChoufly? reponse,  String? enCours,  ErreurChoufly? erreur)  $default,) {final _that = this;
switch (_that) {
case _ResultatChoufly():
return $default(_that.reponse,_that.enCours,_that.erreur);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ReponseChoufly? reponse,  String? enCours,  ErreurChoufly? erreur)?  $default,) {final _that = this;
switch (_that) {
case _ResultatChoufly() when $default != null:
return $default(_that.reponse,_that.enCours,_that.erreur);case _:
  return null;

}
}

}

/// @nodoc


class _ResultatChoufly implements ResultatChoufly {
  const _ResultatChoufly({this.reponse, this.enCours, this.erreur});
  

@override final  ReponseChoufly? reponse;
@override final  String? enCours;
@override final  ErreurChoufly? erreur;

/// Create a copy of ResultatChoufly
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ResultatChouflyCopyWith<_ResultatChoufly> get copyWith => __$ResultatChouflyCopyWithImpl<_ResultatChoufly>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ResultatChoufly&&(identical(other.reponse, reponse) || other.reponse == reponse)&&(identical(other.enCours, enCours) || other.enCours == enCours)&&(identical(other.erreur, erreur) || other.erreur == erreur));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reponse,enCours,erreur);
}

@override
String toString() {
    return 'ResultatChoufly(reponse: $reponse, enCours: $enCours, erreur: $erreur)';
}


}

/// @nodoc
abstract mixin class _$ResultatChouflyCopyWith<$Res> implements $ResultatChouflyCopyWith<$Res> {
  factory _$ResultatChouflyCopyWith(_ResultatChoufly value, $Res Function(_ResultatChoufly) _then) = __$ResultatChouflyCopyWithImpl;
@override @useResult
$Res call({
 ReponseChoufly? reponse, String? enCours, ErreurChoufly? erreur
});


@override $ReponseChouflyCopyWith<$Res>? get reponse;

}
/// @nodoc
class __$ResultatChouflyCopyWithImpl<$Res>
    implements _$ResultatChouflyCopyWith<$Res> {
  __$ResultatChouflyCopyWithImpl(this._self, this._then);

  final _ResultatChoufly _self;
  final $Res Function(_ResultatChoufly) _then;

/// Create a copy of ResultatChoufly
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? reponse = freezed,Object? enCours = freezed,Object? erreur = freezed,}) {
  return _then(_ResultatChoufly(
reponse: freezed == reponse ? _self.reponse : reponse // ignore: cast_nullable_to_non_nullable
as ReponseChoufly?,enCours: freezed == enCours ? _self.enCours : enCours // ignore: cast_nullable_to_non_nullable
as String?,erreur: freezed == erreur ? _self.erreur : erreur // ignore: cast_nullable_to_non_nullable
as ErreurChoufly?,
  ));
}

/// Create a copy of ResultatChoufly
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ReponseChouflyCopyWith<$Res>? get reponse {
    if (_self.reponse == null) {
    return null;
  }

  return $ReponseChouflyCopyWith<$Res>(_self.reponse!, (value) {
    return _then(_self.copyWith(reponse: value));
  });
}
}

// dart format on
