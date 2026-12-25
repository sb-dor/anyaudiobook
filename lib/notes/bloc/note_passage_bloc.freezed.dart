// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_passage_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotePassageEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePassageEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotePassageEvent()';
}


}

/// @nodoc
class $NotePassageEventCopyWith<$Res>  {
$NotePassageEventCopyWith(NotePassageEvent _, $Res Function(NotePassageEvent) __);
}


/// Adds pattern-matching-related methods to [NotePassageEvent].
extension NotePassageEventPatterns on NotePassageEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _NotePassage$LoadEvent value)?  load,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotePassage$LoadEvent() when load != null:
return load(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _NotePassage$LoadEvent value)  load,}){
final _that = this;
switch (_that) {
case _NotePassage$LoadEvent():
return load(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _NotePassage$LoadEvent value)?  load,}){
final _that = this;
switch (_that) {
case _NotePassage$LoadEvent() when load != null:
return load(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotePassage$LoadEvent() when load != null:
return load();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,}) {final _that = this;
switch (_that) {
case _NotePassage$LoadEvent():
return load();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,}) {final _that = this;
switch (_that) {
case _NotePassage$LoadEvent() when load != null:
return load();case _:
  return null;

}
}

}

/// @nodoc


class _NotePassage$LoadEvent implements NotePassageEvent {
  const _NotePassage$LoadEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotePassage$LoadEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotePassageEvent.load()';
}


}




/// @nodoc
mixin _$NotePassageState {

 NotePassage? get data;
/// Create a copy of NotePassageState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotePassageStateCopyWith<NotePassageState> get copyWith => _$NotePassageStateCopyWithImpl<NotePassageState>(this as NotePassageState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotePassageState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePassageState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as NotePassageState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as NotePassageState;
  return 'NotePassageState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $NotePassageStateCopyWith<$Res>  {
  factory $NotePassageStateCopyWith(NotePassageState value, $Res Function(NotePassageState) _then) = _$NotePassageStateCopyWithImpl;
@useResult
$Res call({
 NotePassage? data
});




}
/// @nodoc
class _$NotePassageStateCopyWithImpl<$Res>
    implements $NotePassageStateCopyWith<$Res> {
  _$NotePassageStateCopyWithImpl(this._self, this._then);

  final NotePassageState _self;
  final $Res Function(NotePassageState) _then;

/// Create a copy of NotePassageState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = freezed,}) {
  return _then(_self.copyWith(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NotePassage?,
  ));
}

}


/// Adds pattern-matching-related methods to [NotePassageState].
extension NotePassageStatePatterns on NotePassageState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NotePassage$IdleState value)?  idle,TResult Function( NotePassage$ProcessingState value)?  processing,TResult Function( NotePassage$SuccessfulState value)?  successful,TResult Function( NotePassage$ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NotePassage$IdleState() when idle != null:
return idle(_that);case NotePassage$ProcessingState() when processing != null:
return processing(_that);case NotePassage$SuccessfulState() when successful != null:
return successful(_that);case NotePassage$ErrorState() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NotePassage$IdleState value)  idle,required TResult Function( NotePassage$ProcessingState value)  processing,required TResult Function( NotePassage$SuccessfulState value)  successful,required TResult Function( NotePassage$ErrorState value)  error,}){
final _that = this;
switch (_that) {
case NotePassage$IdleState():
return idle(_that);case NotePassage$ProcessingState():
return processing(_that);case NotePassage$SuccessfulState():
return successful(_that);case NotePassage$ErrorState():
return error(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NotePassage$IdleState value)?  idle,TResult? Function( NotePassage$ProcessingState value)?  processing,TResult? Function( NotePassage$SuccessfulState value)?  successful,TResult? Function( NotePassage$ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case NotePassage$IdleState() when idle != null:
return idle(_that);case NotePassage$ProcessingState() when processing != null:
return processing(_that);case NotePassage$SuccessfulState() when successful != null:
return successful(_that);case NotePassage$ErrorState() when error != null:
return error(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( NotePassage? data)?  idle,TResult Function( NotePassage? data)?  processing,TResult Function( NotePassage? data)?  successful,TResult Function( NotePassage? data,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NotePassage$IdleState() when idle != null:
return idle(_that.data);case NotePassage$ProcessingState() when processing != null:
return processing(_that.data);case NotePassage$SuccessfulState() when successful != null:
return successful(_that.data);case NotePassage$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( NotePassage? data)  idle,required TResult Function( NotePassage? data)  processing,required TResult Function( NotePassage? data)  successful,required TResult Function( NotePassage? data,  Object error)  error,}) {final _that = this;
switch (_that) {
case NotePassage$IdleState():
return idle(_that.data);case NotePassage$ProcessingState():
return processing(_that.data);case NotePassage$SuccessfulState():
return successful(_that.data);case NotePassage$ErrorState():
return error(_that.data,_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( NotePassage? data)?  idle,TResult? Function( NotePassage? data)?  processing,TResult? Function( NotePassage? data)?  successful,TResult? Function( NotePassage? data,  Object error)?  error,}) {final _that = this;
switch (_that) {
case NotePassage$IdleState() when idle != null:
return idle(_that.data);case NotePassage$ProcessingState() when processing != null:
return processing(_that.data);case NotePassage$SuccessfulState() when successful != null:
return successful(_that.data);case NotePassage$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class NotePassage$IdleState implements NotePassageState {
  const NotePassage$IdleState({required this.data});
  

@override final  NotePassage? data;

/// Create a copy of NotePassageState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotePassage$IdleStateCopyWith<NotePassage$IdleState> get copyWith => _$NotePassage$IdleStateCopyWithImpl<NotePassage$IdleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePassage$IdleState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'NotePassageState.idle(data: $data)';
}


}

/// @nodoc
abstract mixin class $NotePassage$IdleStateCopyWith<$Res> implements $NotePassageStateCopyWith<$Res> {
  factory $NotePassage$IdleStateCopyWith(NotePassage$IdleState value, $Res Function(NotePassage$IdleState) _then) = _$NotePassage$IdleStateCopyWithImpl;
@override @useResult
$Res call({
 NotePassage? data
});




}
/// @nodoc
class _$NotePassage$IdleStateCopyWithImpl<$Res>
    implements $NotePassage$IdleStateCopyWith<$Res> {
  _$NotePassage$IdleStateCopyWithImpl(this._self, this._then);

  final NotePassage$IdleState _self;
  final $Res Function(NotePassage$IdleState) _then;

/// Create a copy of NotePassageState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(NotePassage$IdleState(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NotePassage?,
  ));
}


}

/// @nodoc


class NotePassage$ProcessingState implements NotePassageState {
  const NotePassage$ProcessingState({required this.data});
  

@override final  NotePassage? data;

/// Create a copy of NotePassageState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotePassage$ProcessingStateCopyWith<NotePassage$ProcessingState> get copyWith => _$NotePassage$ProcessingStateCopyWithImpl<NotePassage$ProcessingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePassage$ProcessingState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'NotePassageState.processing(data: $data)';
}


}

/// @nodoc
abstract mixin class $NotePassage$ProcessingStateCopyWith<$Res> implements $NotePassageStateCopyWith<$Res> {
  factory $NotePassage$ProcessingStateCopyWith(NotePassage$ProcessingState value, $Res Function(NotePassage$ProcessingState) _then) = _$NotePassage$ProcessingStateCopyWithImpl;
@override @useResult
$Res call({
 NotePassage? data
});




}
/// @nodoc
class _$NotePassage$ProcessingStateCopyWithImpl<$Res>
    implements $NotePassage$ProcessingStateCopyWith<$Res> {
  _$NotePassage$ProcessingStateCopyWithImpl(this._self, this._then);

  final NotePassage$ProcessingState _self;
  final $Res Function(NotePassage$ProcessingState) _then;

/// Create a copy of NotePassageState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(NotePassage$ProcessingState(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NotePassage?,
  ));
}


}

/// @nodoc


class NotePassage$SuccessfulState implements NotePassageState {
  const NotePassage$SuccessfulState({required this.data});
  

@override final  NotePassage? data;

/// Create a copy of NotePassageState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotePassage$SuccessfulStateCopyWith<NotePassage$SuccessfulState> get copyWith => _$NotePassage$SuccessfulStateCopyWithImpl<NotePassage$SuccessfulState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePassage$SuccessfulState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'NotePassageState.successful(data: $data)';
}


}

/// @nodoc
abstract mixin class $NotePassage$SuccessfulStateCopyWith<$Res> implements $NotePassageStateCopyWith<$Res> {
  factory $NotePassage$SuccessfulStateCopyWith(NotePassage$SuccessfulState value, $Res Function(NotePassage$SuccessfulState) _then) = _$NotePassage$SuccessfulStateCopyWithImpl;
@override @useResult
$Res call({
 NotePassage? data
});




}
/// @nodoc
class _$NotePassage$SuccessfulStateCopyWithImpl<$Res>
    implements $NotePassage$SuccessfulStateCopyWith<$Res> {
  _$NotePassage$SuccessfulStateCopyWithImpl(this._self, this._then);

  final NotePassage$SuccessfulState _self;
  final $Res Function(NotePassage$SuccessfulState) _then;

/// Create a copy of NotePassageState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,}) {
  return _then(NotePassage$SuccessfulState(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NotePassage?,
  ));
}


}

/// @nodoc


class NotePassage$ErrorState implements NotePassageState {
  const NotePassage$ErrorState({required this.data, required this.error});
  

@override final  NotePassage? data;
 final  Object error;

/// Create a copy of NotePassageState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotePassage$ErrorStateCopyWith<NotePassage$ErrorState> get copyWith => _$NotePassage$ErrorStateCopyWithImpl<NotePassage$ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotePassage$ErrorState&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'NotePassageState.error(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class $NotePassage$ErrorStateCopyWith<$Res> implements $NotePassageStateCopyWith<$Res> {
  factory $NotePassage$ErrorStateCopyWith(NotePassage$ErrorState value, $Res Function(NotePassage$ErrorState) _then) = _$NotePassage$ErrorStateCopyWithImpl;
@override @useResult
$Res call({
 NotePassage? data, Object error
});




}
/// @nodoc
class _$NotePassage$ErrorStateCopyWithImpl<$Res>
    implements $NotePassage$ErrorStateCopyWith<$Res> {
  _$NotePassage$ErrorStateCopyWithImpl(this._self, this._then);

  final NotePassage$ErrorState _self;
  final $Res Function(NotePassage$ErrorState) _then;

/// Create a copy of NotePassageState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = freezed,Object? error = null,}) {
  return _then(NotePassage$ErrorState(
data: freezed == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NotePassage?,error: null == error ? _self.error : error ,
  ));
}


}

// dart format on
