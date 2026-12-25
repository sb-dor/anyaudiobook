// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_deletion_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoteDeletionEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteDeletionEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NoteDeletionEvent()';
}


}

/// @nodoc
class $NoteDeletionEventCopyWith<$Res>  {
$NoteDeletionEventCopyWith(NoteDeletionEvent _, $Res Function(NoteDeletionEvent) __);
}


/// Adds pattern-matching-related methods to [NoteDeletionEvent].
extension NoteDeletionEventPatterns on NoteDeletionEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _NoteDeletion$DeleteEvent value)?  delete,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteDeletion$DeleteEvent() when delete != null:
return delete(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _NoteDeletion$DeleteEvent value)  delete,}){
final _that = this;
switch (_that) {
case _NoteDeletion$DeleteEvent():
return delete(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _NoteDeletion$DeleteEvent value)?  delete,}){
final _that = this;
switch (_that) {
case _NoteDeletion$DeleteEvent() when delete != null:
return delete(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  delete,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteDeletion$DeleteEvent() when delete != null:
return delete();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  delete,}) {final _that = this;
switch (_that) {
case _NoteDeletion$DeleteEvent():
return delete();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  delete,}) {final _that = this;
switch (_that) {
case _NoteDeletion$DeleteEvent() when delete != null:
return delete();case _:
  return null;

}
}

}

/// @nodoc


class _NoteDeletion$DeleteEvent implements NoteDeletionEvent {
  const _NoteDeletion$DeleteEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteDeletion$DeleteEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NoteDeletionEvent.delete()';
}


}




/// @nodoc
mixin _$NoteDeletionData {

/// Whether the last try failed.
 bool get failed;/// The note is deleted.
 bool get deleted;
/// Create a copy of NoteDeletionData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteDeletionDataCopyWith<NoteDeletionData> get copyWith => _$NoteDeletionDataCopyWithImpl<NoteDeletionData>(this as NoteDeletionData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoteDeletionData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteDeletionData&&(identical(other.failed, _this.failed) || other.failed == _this.failed)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted));
}


@override
int get hashCode {
  final _this = this as NoteDeletionData;
  return Object.hash(runtimeType,_this.failed,_this.deleted);
}

@override
String toString() {
  final _this = this as NoteDeletionData;
  return 'NoteDeletionData(failed: ${_this.failed}, deleted: ${_this.deleted})';
}


}

/// @nodoc
abstract mixin class $NoteDeletionDataCopyWith<$Res>  {
  factory $NoteDeletionDataCopyWith(NoteDeletionData value, $Res Function(NoteDeletionData) _then) = _$NoteDeletionDataCopyWithImpl;
@useResult
$Res call({
 bool failed, bool deleted
});




}
/// @nodoc
class _$NoteDeletionDataCopyWithImpl<$Res>
    implements $NoteDeletionDataCopyWith<$Res> {
  _$NoteDeletionDataCopyWithImpl(this._self, this._then);

  final NoteDeletionData _self;
  final $Res Function(NoteDeletionData) _then;

/// Create a copy of NoteDeletionData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? failed = null,Object? deleted = null,}) {
  return _then(NoteDeletionData(
failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as bool,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteDeletionData].
extension NoteDeletionDataPatterns on NoteDeletionData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteDeletionData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteDeletionData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteDeletionData value)  $default,){
final _that = this;
switch (_that) {
case _NoteDeletionData():
return $default(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteDeletionData value)?  $default,){
final _that = this;
switch (_that) {
case _NoteDeletionData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool failed,  bool deleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteDeletionData() when $default != null:
return $default(_that.failed,_that.deleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool failed,  bool deleted)  $default,) {final _that = this;
switch (_that) {
case _NoteDeletionData():
return $default(_that.failed,_that.deleted);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool failed,  bool deleted)?  $default,) {final _that = this;
switch (_that) {
case _NoteDeletionData() when $default != null:
return $default(_that.failed,_that.deleted);case _:
  return null;

}
}

}

/// @nodoc


class _NoteDeletionData implements NoteDeletionData {
  const _NoteDeletionData({required this.failed, required this.deleted});
  

/// Whether the last try failed.
@override final  bool failed;
/// The note is deleted.
@override final  bool deleted;

/// Create a copy of NoteDeletionData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteDeletionDataCopyWith<_NoteDeletionData> get copyWith => __$NoteDeletionDataCopyWithImpl<_NoteDeletionData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteDeletionData&&(identical(other.failed, failed) || other.failed == failed)&&(identical(other.deleted, deleted) || other.deleted == deleted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,failed,deleted);
}

@override
String toString() {
    return 'NoteDeletionData(failed: $failed, deleted: $deleted)';
}


}

/// @nodoc
abstract mixin class _$NoteDeletionDataCopyWith<$Res> implements $NoteDeletionDataCopyWith<$Res> {
  factory _$NoteDeletionDataCopyWith(_NoteDeletionData value, $Res Function(_NoteDeletionData) _then) = __$NoteDeletionDataCopyWithImpl;
@override @useResult
$Res call({
 bool failed, bool deleted
});




}
/// @nodoc
class __$NoteDeletionDataCopyWithImpl<$Res>
    implements _$NoteDeletionDataCopyWith<$Res> {
  __$NoteDeletionDataCopyWithImpl(this._self, this._then);

  final _NoteDeletionData _self;
  final $Res Function(_NoteDeletionData) _then;

/// Create a copy of NoteDeletionData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? failed = null,Object? deleted = null,}) {
  return _then(_NoteDeletionData(
failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as bool,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$NoteDeletionState {

 NoteDeletionData get data;
/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteDeletionStateCopyWith<NoteDeletionState> get copyWith => _$NoteDeletionStateCopyWithImpl<NoteDeletionState>(this as NoteDeletionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoteDeletionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteDeletionState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as NoteDeletionState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as NoteDeletionState;
  return 'NoteDeletionState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $NoteDeletionStateCopyWith<$Res>  {
  factory $NoteDeletionStateCopyWith(NoteDeletionState value, $Res Function(NoteDeletionState) _then) = _$NoteDeletionStateCopyWithImpl;
@useResult
$Res call({
 NoteDeletionData data
});


$NoteDeletionDataCopyWith<$Res> get data;

}
/// @nodoc
class _$NoteDeletionStateCopyWithImpl<$Res>
    implements $NoteDeletionStateCopyWith<$Res> {
  _$NoteDeletionStateCopyWithImpl(this._self, this._then);

  final NoteDeletionState _self;
  final $Res Function(NoteDeletionState) _then;

/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(_self.copyWith(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NoteDeletionData,
  ));
}
/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteDeletionDataCopyWith<$Res> get data {
  
  return $NoteDeletionDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [NoteDeletionState].
extension NoteDeletionStatePatterns on NoteDeletionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NoteDeletion$IdleState value)?  idle,TResult Function( NoteDeletion$ProcessingState value)?  processing,TResult Function( NoteDeletion$SuccessfulState value)?  successful,TResult Function( NoteDeletion$ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NoteDeletion$IdleState() when idle != null:
return idle(_that);case NoteDeletion$ProcessingState() when processing != null:
return processing(_that);case NoteDeletion$SuccessfulState() when successful != null:
return successful(_that);case NoteDeletion$ErrorState() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NoteDeletion$IdleState value)  idle,required TResult Function( NoteDeletion$ProcessingState value)  processing,required TResult Function( NoteDeletion$SuccessfulState value)  successful,required TResult Function( NoteDeletion$ErrorState value)  error,}){
final _that = this;
switch (_that) {
case NoteDeletion$IdleState():
return idle(_that);case NoteDeletion$ProcessingState():
return processing(_that);case NoteDeletion$SuccessfulState():
return successful(_that);case NoteDeletion$ErrorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NoteDeletion$IdleState value)?  idle,TResult? Function( NoteDeletion$ProcessingState value)?  processing,TResult? Function( NoteDeletion$SuccessfulState value)?  successful,TResult? Function( NoteDeletion$ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case NoteDeletion$IdleState() when idle != null:
return idle(_that);case NoteDeletion$ProcessingState() when processing != null:
return processing(_that);case NoteDeletion$SuccessfulState() when successful != null:
return successful(_that);case NoteDeletion$ErrorState() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( NoteDeletionData data)?  idle,TResult Function( NoteDeletionData data)?  processing,TResult Function( NoteDeletionData data)?  successful,TResult Function( NoteDeletionData data,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NoteDeletion$IdleState() when idle != null:
return idle(_that.data);case NoteDeletion$ProcessingState() when processing != null:
return processing(_that.data);case NoteDeletion$SuccessfulState() when successful != null:
return successful(_that.data);case NoteDeletion$ErrorState() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( NoteDeletionData data)  idle,required TResult Function( NoteDeletionData data)  processing,required TResult Function( NoteDeletionData data)  successful,required TResult Function( NoteDeletionData data,  Object error)  error,}) {final _that = this;
switch (_that) {
case NoteDeletion$IdleState():
return idle(_that.data);case NoteDeletion$ProcessingState():
return processing(_that.data);case NoteDeletion$SuccessfulState():
return successful(_that.data);case NoteDeletion$ErrorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( NoteDeletionData data)?  idle,TResult? Function( NoteDeletionData data)?  processing,TResult? Function( NoteDeletionData data)?  successful,TResult? Function( NoteDeletionData data,  Object error)?  error,}) {final _that = this;
switch (_that) {
case NoteDeletion$IdleState() when idle != null:
return idle(_that.data);case NoteDeletion$ProcessingState() when processing != null:
return processing(_that.data);case NoteDeletion$SuccessfulState() when successful != null:
return successful(_that.data);case NoteDeletion$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class NoteDeletion$IdleState implements NoteDeletionState {
  const NoteDeletion$IdleState({required this.data});
  

@override final  NoteDeletionData data;

/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteDeletion$IdleStateCopyWith<NoteDeletion$IdleState> get copyWith => _$NoteDeletion$IdleStateCopyWithImpl<NoteDeletion$IdleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteDeletion$IdleState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'NoteDeletionState.idle(data: $data)';
}


}

/// @nodoc
abstract mixin class $NoteDeletion$IdleStateCopyWith<$Res> implements $NoteDeletionStateCopyWith<$Res> {
  factory $NoteDeletion$IdleStateCopyWith(NoteDeletion$IdleState value, $Res Function(NoteDeletion$IdleState) _then) = _$NoteDeletion$IdleStateCopyWithImpl;
@override @useResult
$Res call({
 NoteDeletionData data
});


@override $NoteDeletionDataCopyWith<$Res> get data;

}
/// @nodoc
class _$NoteDeletion$IdleStateCopyWithImpl<$Res>
    implements $NoteDeletion$IdleStateCopyWith<$Res> {
  _$NoteDeletion$IdleStateCopyWithImpl(this._self, this._then);

  final NoteDeletion$IdleState _self;
  final $Res Function(NoteDeletion$IdleState) _then;

/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(NoteDeletion$IdleState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NoteDeletionData,
  ));
}

/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteDeletionDataCopyWith<$Res> get data {
  
  return $NoteDeletionDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class NoteDeletion$ProcessingState implements NoteDeletionState {
  const NoteDeletion$ProcessingState({required this.data});
  

@override final  NoteDeletionData data;

/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteDeletion$ProcessingStateCopyWith<NoteDeletion$ProcessingState> get copyWith => _$NoteDeletion$ProcessingStateCopyWithImpl<NoteDeletion$ProcessingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteDeletion$ProcessingState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'NoteDeletionState.processing(data: $data)';
}


}

/// @nodoc
abstract mixin class $NoteDeletion$ProcessingStateCopyWith<$Res> implements $NoteDeletionStateCopyWith<$Res> {
  factory $NoteDeletion$ProcessingStateCopyWith(NoteDeletion$ProcessingState value, $Res Function(NoteDeletion$ProcessingState) _then) = _$NoteDeletion$ProcessingStateCopyWithImpl;
@override @useResult
$Res call({
 NoteDeletionData data
});


@override $NoteDeletionDataCopyWith<$Res> get data;

}
/// @nodoc
class _$NoteDeletion$ProcessingStateCopyWithImpl<$Res>
    implements $NoteDeletion$ProcessingStateCopyWith<$Res> {
  _$NoteDeletion$ProcessingStateCopyWithImpl(this._self, this._then);

  final NoteDeletion$ProcessingState _self;
  final $Res Function(NoteDeletion$ProcessingState) _then;

/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(NoteDeletion$ProcessingState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NoteDeletionData,
  ));
}

/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteDeletionDataCopyWith<$Res> get data {
  
  return $NoteDeletionDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class NoteDeletion$SuccessfulState implements NoteDeletionState {
  const NoteDeletion$SuccessfulState({required this.data});
  

@override final  NoteDeletionData data;

/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteDeletion$SuccessfulStateCopyWith<NoteDeletion$SuccessfulState> get copyWith => _$NoteDeletion$SuccessfulStateCopyWithImpl<NoteDeletion$SuccessfulState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteDeletion$SuccessfulState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'NoteDeletionState.successful(data: $data)';
}


}

/// @nodoc
abstract mixin class $NoteDeletion$SuccessfulStateCopyWith<$Res> implements $NoteDeletionStateCopyWith<$Res> {
  factory $NoteDeletion$SuccessfulStateCopyWith(NoteDeletion$SuccessfulState value, $Res Function(NoteDeletion$SuccessfulState) _then) = _$NoteDeletion$SuccessfulStateCopyWithImpl;
@override @useResult
$Res call({
 NoteDeletionData data
});


@override $NoteDeletionDataCopyWith<$Res> get data;

}
/// @nodoc
class _$NoteDeletion$SuccessfulStateCopyWithImpl<$Res>
    implements $NoteDeletion$SuccessfulStateCopyWith<$Res> {
  _$NoteDeletion$SuccessfulStateCopyWithImpl(this._self, this._then);

  final NoteDeletion$SuccessfulState _self;
  final $Res Function(NoteDeletion$SuccessfulState) _then;

/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(NoteDeletion$SuccessfulState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NoteDeletionData,
  ));
}

/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteDeletionDataCopyWith<$Res> get data {
  
  return $NoteDeletionDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class NoteDeletion$ErrorState implements NoteDeletionState {
  const NoteDeletion$ErrorState({required this.data, required this.error});
  

@override final  NoteDeletionData data;
 final  Object error;

/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteDeletion$ErrorStateCopyWith<NoteDeletion$ErrorState> get copyWith => _$NoteDeletion$ErrorStateCopyWithImpl<NoteDeletion$ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteDeletion$ErrorState&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'NoteDeletionState.error(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class $NoteDeletion$ErrorStateCopyWith<$Res> implements $NoteDeletionStateCopyWith<$Res> {
  factory $NoteDeletion$ErrorStateCopyWith(NoteDeletion$ErrorState value, $Res Function(NoteDeletion$ErrorState) _then) = _$NoteDeletion$ErrorStateCopyWithImpl;
@override @useResult
$Res call({
 NoteDeletionData data, Object error
});


@override $NoteDeletionDataCopyWith<$Res> get data;

}
/// @nodoc
class _$NoteDeletion$ErrorStateCopyWithImpl<$Res>
    implements $NoteDeletion$ErrorStateCopyWith<$Res> {
  _$NoteDeletion$ErrorStateCopyWithImpl(this._self, this._then);

  final NoteDeletion$ErrorState _self;
  final $Res Function(NoteDeletion$ErrorState) _then;

/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? error = null,}) {
  return _then(NoteDeletion$ErrorState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NoteDeletionData,error: null == error ? _self.error : error ,
  ));
}

/// Create a copy of NoteDeletionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteDeletionDataCopyWith<$Res> get data {
  
  return $NoteDeletionDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
