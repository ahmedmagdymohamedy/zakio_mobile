// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'intro_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$IntroState {

/// The page on screen, from 0.
 int get page;/// Skip or "Get Started" was tapped: further taps are ignored.
 bool get isFinishing;/// The introduction is done and saved: time to go to sign-in.
 bool get isFinished;/// The parent turned the background music off (remembered on the phone).
 bool get isMusicMuted;
/// Create a copy of IntroState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$IntroStateCopyWith<IntroState> get copyWith => _$IntroStateCopyWithImpl<IntroState>(this as IntroState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is IntroState&&(identical(other.page, page) || other.page == page)&&(identical(other.isFinishing, isFinishing) || other.isFinishing == isFinishing)&&(identical(other.isFinished, isFinished) || other.isFinished == isFinished)&&(identical(other.isMusicMuted, isMusicMuted) || other.isMusicMuted == isMusicMuted));
}


@override
int get hashCode => Object.hash(runtimeType,page,isFinishing,isFinished,isMusicMuted);

@override
String toString() {
  return 'IntroState(page: $page, isFinishing: $isFinishing, isFinished: $isFinished, isMusicMuted: $isMusicMuted)';
}


}

/// @nodoc
abstract mixin class $IntroStateCopyWith<$Res>  {
  factory $IntroStateCopyWith(IntroState value, $Res Function(IntroState) _then) = _$IntroStateCopyWithImpl;
@useResult
$Res call({
 int page, bool isFinishing, bool isFinished, bool isMusicMuted
});




}
/// @nodoc
class _$IntroStateCopyWithImpl<$Res>
    implements $IntroStateCopyWith<$Res> {
  _$IntroStateCopyWithImpl(this._self, this._then);

  final IntroState _self;
  final $Res Function(IntroState) _then;

/// Create a copy of IntroState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? page = null,Object? isFinishing = null,Object? isFinished = null,Object? isMusicMuted = null,}) {
  return _then(_self.copyWith(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,isFinishing: null == isFinishing ? _self.isFinishing : isFinishing // ignore: cast_nullable_to_non_nullable
as bool,isFinished: null == isFinished ? _self.isFinished : isFinished // ignore: cast_nullable_to_non_nullable
as bool,isMusicMuted: null == isMusicMuted ? _self.isMusicMuted : isMusicMuted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [IntroState].
extension IntroStatePatterns on IntroState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _IntroState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _IntroState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _IntroState value)  $default,){
final _that = this;
switch (_that) {
case _IntroState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _IntroState value)?  $default,){
final _that = this;
switch (_that) {
case _IntroState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int page,  bool isFinishing,  bool isFinished,  bool isMusicMuted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _IntroState() when $default != null:
return $default(_that.page,_that.isFinishing,_that.isFinished,_that.isMusicMuted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int page,  bool isFinishing,  bool isFinished,  bool isMusicMuted)  $default,) {final _that = this;
switch (_that) {
case _IntroState():
return $default(_that.page,_that.isFinishing,_that.isFinished,_that.isMusicMuted);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int page,  bool isFinishing,  bool isFinished,  bool isMusicMuted)?  $default,) {final _that = this;
switch (_that) {
case _IntroState() when $default != null:
return $default(_that.page,_that.isFinishing,_that.isFinished,_that.isMusicMuted);case _:
  return null;

}
}

}

/// @nodoc


class _IntroState extends IntroState {
  const _IntroState({this.page = 0, this.isFinishing = false, this.isFinished = false, this.isMusicMuted = false}): super._();
  

/// The page on screen, from 0.
@override@JsonKey() final  int page;
/// Skip or "Get Started" was tapped: further taps are ignored.
@override@JsonKey() final  bool isFinishing;
/// The introduction is done and saved: time to go to sign-in.
@override@JsonKey() final  bool isFinished;
/// The parent turned the background music off (remembered on the phone).
@override@JsonKey() final  bool isMusicMuted;

/// Create a copy of IntroState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$IntroStateCopyWith<_IntroState> get copyWith => __$IntroStateCopyWithImpl<_IntroState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _IntroState&&(identical(other.page, page) || other.page == page)&&(identical(other.isFinishing, isFinishing) || other.isFinishing == isFinishing)&&(identical(other.isFinished, isFinished) || other.isFinished == isFinished)&&(identical(other.isMusicMuted, isMusicMuted) || other.isMusicMuted == isMusicMuted));
}


@override
int get hashCode => Object.hash(runtimeType,page,isFinishing,isFinished,isMusicMuted);

@override
String toString() {
  return 'IntroState(page: $page, isFinishing: $isFinishing, isFinished: $isFinished, isMusicMuted: $isMusicMuted)';
}


}

/// @nodoc
abstract mixin class _$IntroStateCopyWith<$Res> implements $IntroStateCopyWith<$Res> {
  factory _$IntroStateCopyWith(_IntroState value, $Res Function(_IntroState) _then) = __$IntroStateCopyWithImpl;
@override @useResult
$Res call({
 int page, bool isFinishing, bool isFinished, bool isMusicMuted
});




}
/// @nodoc
class __$IntroStateCopyWithImpl<$Res>
    implements _$IntroStateCopyWith<$Res> {
  __$IntroStateCopyWithImpl(this._self, this._then);

  final _IntroState _self;
  final $Res Function(_IntroState) _then;

/// Create a copy of IntroState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? page = null,Object? isFinishing = null,Object? isFinished = null,Object? isMusicMuted = null,}) {
  return _then(_IntroState(
page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,isFinishing: null == isFinishing ? _self.isFinishing : isFinishing // ignore: cast_nullable_to_non_nullable
as bool,isFinished: null == isFinished ? _self.isFinished : isFinished // ignore: cast_nullable_to_non_nullable
as bool,isMusicMuted: null == isMusicMuted ? _self.isMusicMuted : isMusicMuted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
