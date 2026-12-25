// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_editing_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoteEditingEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteEditingEvent);
}


@override
int get hashCode => runtimeType.hashCode;



}

/// @nodoc
class $NoteEditingEventCopyWith<$Res>  {
$NoteEditingEventCopyWith(NoteEditingEvent _, $Res Function(NoteEditingEvent) __);
}


/// Adds pattern-matching-related methods to [NoteEditingEvent].
extension NoteEditingEventPatterns on NoteEditingEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _NoteEditing$LoadEvent value)?  load,TResult Function( _NoteEditing$SaveEvent value)?  save,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteEditing$LoadEvent() when load != null:
return load(_that);case _NoteEditing$SaveEvent() when save != null:
return save(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _NoteEditing$LoadEvent value)  load,required TResult Function( _NoteEditing$SaveEvent value)  save,}){
final _that = this;
switch (_that) {
case _NoteEditing$LoadEvent():
return load(_that);case _NoteEditing$SaveEvent():
return save(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _NoteEditing$LoadEvent value)?  load,TResult? Function( _NoteEditing$SaveEvent value)?  save,}){
final _that = this;
switch (_that) {
case _NoteEditing$LoadEvent() when load != null:
return load(_that);case _NoteEditing$SaveEvent() when save != null:
return save(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function( String content)?  save,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteEditing$LoadEvent() when load != null:
return load();case _NoteEditing$SaveEvent() when save != null:
return save(_that.content);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function( String content)  save,}) {final _that = this;
switch (_that) {
case _NoteEditing$LoadEvent():
return load();case _NoteEditing$SaveEvent():
return save(_that.content);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function( String content)?  save,}) {final _that = this;
switch (_that) {
case _NoteEditing$LoadEvent() when load != null:
return load();case _NoteEditing$SaveEvent() when save != null:
return save(_that.content);case _:
  return null;

}
}

}

/// @nodoc


class _NoteEditing$LoadEvent implements NoteEditingEvent {
  const _NoteEditing$LoadEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteEditing$LoadEvent);
}


@override
int get hashCode => runtimeType.hashCode;



}




/// @nodoc


class _NoteEditing$SaveEvent implements NoteEditingEvent {
  const _NoteEditing$SaveEvent(this.content);
  

 final  String content;

/// Create a copy of NoteEditingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteEditing$SaveEventCopyWith<_NoteEditing$SaveEvent> get copyWith => __$NoteEditing$SaveEventCopyWithImpl<_NoteEditing$SaveEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteEditing$SaveEvent&&(identical(other.content, content) || other.content == content));
}


@override
int get hashCode {
    return Object.hash(runtimeType,content);
}



}

/// @nodoc
abstract mixin class _$NoteEditing$SaveEventCopyWith<$Res> implements $NoteEditingEventCopyWith<$Res> {
  factory _$NoteEditing$SaveEventCopyWith(_NoteEditing$SaveEvent value, $Res Function(_NoteEditing$SaveEvent) _then) = __$NoteEditing$SaveEventCopyWithImpl;
@useResult
$Res call({
 String content
});




}
/// @nodoc
class __$NoteEditing$SaveEventCopyWithImpl<$Res>
    implements _$NoteEditing$SaveEventCopyWith<$Res> {
  __$NoteEditing$SaveEventCopyWithImpl(this._self, this._then);

  final _NoteEditing$SaveEvent _self;
  final $Res Function(_NoteEditing$SaveEvent) _then;

/// Create a copy of NoteEditingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? content = null,}) {
  return _then(_NoteEditing$SaveEvent(
null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc
mixin _$NoteEditingData {

/// As it is saved; `null` until it is read.
 NoteDraft? get note;/// Why the last work failed; with a [note] it is the saving that did.
 Object? get error;/// What was written is saved: nothing is left to do.
 bool get saved;
/// Create a copy of NoteEditingData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteEditingDataCopyWith<NoteEditingData> get copyWith => _$NoteEditingDataCopyWithImpl<NoteEditingData>(this as NoteEditingData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoteEditingData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteEditingData&&(identical(other.note, _this.note) || other.note == _this.note)&&const DeepCollectionEquality().equals(other.error, _this.error)&&(identical(other.saved, _this.saved) || other.saved == _this.saved));
}


@override
int get hashCode {
  final _this = this as NoteEditingData;
  return Object.hash(runtimeType,_this.note,const DeepCollectionEquality().hash(_this.error),_this.saved);
}

@override
String toString() {
  final _this = this as NoteEditingData;
  return 'NoteEditingData(note: ${_this.note}, error: ${_this.error}, saved: ${_this.saved})';
}


}

/// @nodoc
abstract mixin class $NoteEditingDataCopyWith<$Res>  {
  factory $NoteEditingDataCopyWith(NoteEditingData value, $Res Function(NoteEditingData) _then) = _$NoteEditingDataCopyWithImpl;
@useResult
$Res call({
 NoteDraft? note, Object? error, bool saved
});




}
/// @nodoc
class _$NoteEditingDataCopyWithImpl<$Res>
    implements $NoteEditingDataCopyWith<$Res> {
  _$NoteEditingDataCopyWithImpl(this._self, this._then);

  final NoteEditingData _self;
  final $Res Function(NoteEditingData) _then;

/// Create a copy of NoteEditingData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? note = freezed,Object? error = freezed,Object? saved = null,}) {
  return _then(NoteEditingData(
note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as NoteDraft?,error: freezed == error ? _self.error : error ,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteEditingData].
extension NoteEditingDataPatterns on NoteEditingData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteEditingData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteEditingData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteEditingData value)  $default,){
final _that = this;
switch (_that) {
case _NoteEditingData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteEditingData value)?  $default,){
final _that = this;
switch (_that) {
case _NoteEditingData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( NoteDraft? note,  Object? error,  bool saved)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteEditingData() when $default != null:
return $default(_that.note,_that.error,_that.saved);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( NoteDraft? note,  Object? error,  bool saved)  $default,) {final _that = this;
switch (_that) {
case _NoteEditingData():
return $default(_that.note,_that.error,_that.saved);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( NoteDraft? note,  Object? error,  bool saved)?  $default,) {final _that = this;
switch (_that) {
case _NoteEditingData() when $default != null:
return $default(_that.note,_that.error,_that.saved);case _:
  return null;

}
}

}

/// @nodoc


class _NoteEditingData implements NoteEditingData {
  const _NoteEditingData({required this.note, required this.error, required this.saved});
  

/// As it is saved; `null` until it is read.
@override final  NoteDraft? note;
/// Why the last work failed; with a [note] it is the saving that did.
@override final  Object? error;
/// What was written is saved: nothing is left to do.
@override final  bool saved;

/// Create a copy of NoteEditingData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteEditingDataCopyWith<_NoteEditingData> get copyWith => __$NoteEditingDataCopyWithImpl<_NoteEditingData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteEditingData&&(identical(other.note, note) || other.note == note)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.saved, saved) || other.saved == saved));
}


@override
int get hashCode {
    return Object.hash(runtimeType,note,const DeepCollectionEquality().hash(error),saved);
}

@override
String toString() {
    return 'NoteEditingData(note: $note, error: $error, saved: $saved)';
}


}

/// @nodoc
abstract mixin class _$NoteEditingDataCopyWith<$Res> implements $NoteEditingDataCopyWith<$Res> {
  factory _$NoteEditingDataCopyWith(_NoteEditingData value, $Res Function(_NoteEditingData) _then) = __$NoteEditingDataCopyWithImpl;
@override @useResult
$Res call({
 NoteDraft? note, Object? error, bool saved
});




}
/// @nodoc
class __$NoteEditingDataCopyWithImpl<$Res>
    implements _$NoteEditingDataCopyWith<$Res> {
  __$NoteEditingDataCopyWithImpl(this._self, this._then);

  final _NoteEditingData _self;
  final $Res Function(_NoteEditingData) _then;

/// Create a copy of NoteEditingData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? note = freezed,Object? error = freezed,Object? saved = null,}) {
  return _then(_NoteEditingData(
note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as NoteDraft?,error: freezed == error ? _self.error : error ,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$NoteEditingState {

 NoteEditingData get data;
/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteEditingStateCopyWith<NoteEditingState> get copyWith => _$NoteEditingStateCopyWithImpl<NoteEditingState>(this as NoteEditingState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoteEditingState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteEditingState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as NoteEditingState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as NoteEditingState;
  return 'NoteEditingState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $NoteEditingStateCopyWith<$Res>  {
  factory $NoteEditingStateCopyWith(NoteEditingState value, $Res Function(NoteEditingState) _then) = _$NoteEditingStateCopyWithImpl;
@useResult
$Res call({
 NoteEditingData data
});


$NoteEditingDataCopyWith<$Res> get data;

}
/// @nodoc
class _$NoteEditingStateCopyWithImpl<$Res>
    implements $NoteEditingStateCopyWith<$Res> {
  _$NoteEditingStateCopyWithImpl(this._self, this._then);

  final NoteEditingState _self;
  final $Res Function(NoteEditingState) _then;

/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(_self.copyWith(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NoteEditingData,
  ));
}
/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteEditingDataCopyWith<$Res> get data {
  
  return $NoteEditingDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [NoteEditingState].
extension NoteEditingStatePatterns on NoteEditingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( NoteEditing$IdleState value)?  idle,TResult Function( NoteEditing$ProcessingState value)?  processing,TResult Function( NoteEditing$SuccessfulState value)?  successful,TResult Function( NoteEditing$ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case NoteEditing$IdleState() when idle != null:
return idle(_that);case NoteEditing$ProcessingState() when processing != null:
return processing(_that);case NoteEditing$SuccessfulState() when successful != null:
return successful(_that);case NoteEditing$ErrorState() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( NoteEditing$IdleState value)  idle,required TResult Function( NoteEditing$ProcessingState value)  processing,required TResult Function( NoteEditing$SuccessfulState value)  successful,required TResult Function( NoteEditing$ErrorState value)  error,}){
final _that = this;
switch (_that) {
case NoteEditing$IdleState():
return idle(_that);case NoteEditing$ProcessingState():
return processing(_that);case NoteEditing$SuccessfulState():
return successful(_that);case NoteEditing$ErrorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( NoteEditing$IdleState value)?  idle,TResult? Function( NoteEditing$ProcessingState value)?  processing,TResult? Function( NoteEditing$SuccessfulState value)?  successful,TResult? Function( NoteEditing$ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case NoteEditing$IdleState() when idle != null:
return idle(_that);case NoteEditing$ProcessingState() when processing != null:
return processing(_that);case NoteEditing$SuccessfulState() when successful != null:
return successful(_that);case NoteEditing$ErrorState() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( NoteEditingData data)?  idle,TResult Function( NoteEditingData data)?  processing,TResult Function( NoteEditingData data)?  successful,TResult Function( NoteEditingData data,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case NoteEditing$IdleState() when idle != null:
return idle(_that.data);case NoteEditing$ProcessingState() when processing != null:
return processing(_that.data);case NoteEditing$SuccessfulState() when successful != null:
return successful(_that.data);case NoteEditing$ErrorState() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( NoteEditingData data)  idle,required TResult Function( NoteEditingData data)  processing,required TResult Function( NoteEditingData data)  successful,required TResult Function( NoteEditingData data,  Object error)  error,}) {final _that = this;
switch (_that) {
case NoteEditing$IdleState():
return idle(_that.data);case NoteEditing$ProcessingState():
return processing(_that.data);case NoteEditing$SuccessfulState():
return successful(_that.data);case NoteEditing$ErrorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( NoteEditingData data)?  idle,TResult? Function( NoteEditingData data)?  processing,TResult? Function( NoteEditingData data)?  successful,TResult? Function( NoteEditingData data,  Object error)?  error,}) {final _that = this;
switch (_that) {
case NoteEditing$IdleState() when idle != null:
return idle(_that.data);case NoteEditing$ProcessingState() when processing != null:
return processing(_that.data);case NoteEditing$SuccessfulState() when successful != null:
return successful(_that.data);case NoteEditing$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class NoteEditing$IdleState implements NoteEditingState {
  const NoteEditing$IdleState({required this.data});
  

@override final  NoteEditingData data;

/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteEditing$IdleStateCopyWith<NoteEditing$IdleState> get copyWith => _$NoteEditing$IdleStateCopyWithImpl<NoteEditing$IdleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteEditing$IdleState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'NoteEditingState.idle(data: $data)';
}


}

/// @nodoc
abstract mixin class $NoteEditing$IdleStateCopyWith<$Res> implements $NoteEditingStateCopyWith<$Res> {
  factory $NoteEditing$IdleStateCopyWith(NoteEditing$IdleState value, $Res Function(NoteEditing$IdleState) _then) = _$NoteEditing$IdleStateCopyWithImpl;
@override @useResult
$Res call({
 NoteEditingData data
});


@override $NoteEditingDataCopyWith<$Res> get data;

}
/// @nodoc
class _$NoteEditing$IdleStateCopyWithImpl<$Res>
    implements $NoteEditing$IdleStateCopyWith<$Res> {
  _$NoteEditing$IdleStateCopyWithImpl(this._self, this._then);

  final NoteEditing$IdleState _self;
  final $Res Function(NoteEditing$IdleState) _then;

/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(NoteEditing$IdleState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NoteEditingData,
  ));
}

/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteEditingDataCopyWith<$Res> get data {
  
  return $NoteEditingDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class NoteEditing$ProcessingState implements NoteEditingState {
  const NoteEditing$ProcessingState({required this.data});
  

@override final  NoteEditingData data;

/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteEditing$ProcessingStateCopyWith<NoteEditing$ProcessingState> get copyWith => _$NoteEditing$ProcessingStateCopyWithImpl<NoteEditing$ProcessingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteEditing$ProcessingState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'NoteEditingState.processing(data: $data)';
}


}

/// @nodoc
abstract mixin class $NoteEditing$ProcessingStateCopyWith<$Res> implements $NoteEditingStateCopyWith<$Res> {
  factory $NoteEditing$ProcessingStateCopyWith(NoteEditing$ProcessingState value, $Res Function(NoteEditing$ProcessingState) _then) = _$NoteEditing$ProcessingStateCopyWithImpl;
@override @useResult
$Res call({
 NoteEditingData data
});


@override $NoteEditingDataCopyWith<$Res> get data;

}
/// @nodoc
class _$NoteEditing$ProcessingStateCopyWithImpl<$Res>
    implements $NoteEditing$ProcessingStateCopyWith<$Res> {
  _$NoteEditing$ProcessingStateCopyWithImpl(this._self, this._then);

  final NoteEditing$ProcessingState _self;
  final $Res Function(NoteEditing$ProcessingState) _then;

/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(NoteEditing$ProcessingState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NoteEditingData,
  ));
}

/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteEditingDataCopyWith<$Res> get data {
  
  return $NoteEditingDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class NoteEditing$SuccessfulState implements NoteEditingState {
  const NoteEditing$SuccessfulState({required this.data});
  

@override final  NoteEditingData data;

/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteEditing$SuccessfulStateCopyWith<NoteEditing$SuccessfulState> get copyWith => _$NoteEditing$SuccessfulStateCopyWithImpl<NoteEditing$SuccessfulState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteEditing$SuccessfulState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'NoteEditingState.successful(data: $data)';
}


}

/// @nodoc
abstract mixin class $NoteEditing$SuccessfulStateCopyWith<$Res> implements $NoteEditingStateCopyWith<$Res> {
  factory $NoteEditing$SuccessfulStateCopyWith(NoteEditing$SuccessfulState value, $Res Function(NoteEditing$SuccessfulState) _then) = _$NoteEditing$SuccessfulStateCopyWithImpl;
@override @useResult
$Res call({
 NoteEditingData data
});


@override $NoteEditingDataCopyWith<$Res> get data;

}
/// @nodoc
class _$NoteEditing$SuccessfulStateCopyWithImpl<$Res>
    implements $NoteEditing$SuccessfulStateCopyWith<$Res> {
  _$NoteEditing$SuccessfulStateCopyWithImpl(this._self, this._then);

  final NoteEditing$SuccessfulState _self;
  final $Res Function(NoteEditing$SuccessfulState) _then;

/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(NoteEditing$SuccessfulState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NoteEditingData,
  ));
}

/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteEditingDataCopyWith<$Res> get data {
  
  return $NoteEditingDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class NoteEditing$ErrorState implements NoteEditingState {
  const NoteEditing$ErrorState({required this.data, required this.error});
  

@override final  NoteEditingData data;
 final  Object error;

/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteEditing$ErrorStateCopyWith<NoteEditing$ErrorState> get copyWith => _$NoteEditing$ErrorStateCopyWithImpl<NoteEditing$ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteEditing$ErrorState&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'NoteEditingState.error(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class $NoteEditing$ErrorStateCopyWith<$Res> implements $NoteEditingStateCopyWith<$Res> {
  factory $NoteEditing$ErrorStateCopyWith(NoteEditing$ErrorState value, $Res Function(NoteEditing$ErrorState) _then) = _$NoteEditing$ErrorStateCopyWithImpl;
@override @useResult
$Res call({
 NoteEditingData data, Object error
});


@override $NoteEditingDataCopyWith<$Res> get data;

}
/// @nodoc
class _$NoteEditing$ErrorStateCopyWithImpl<$Res>
    implements $NoteEditing$ErrorStateCopyWith<$Res> {
  _$NoteEditing$ErrorStateCopyWithImpl(this._self, this._then);

  final NoteEditing$ErrorState _self;
  final $Res Function(NoteEditing$ErrorState) _then;

/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? error = null,}) {
  return _then(NoteEditing$ErrorState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NoteEditingData,error: null == error ? _self.error : error ,
  ));
}

/// Create a copy of NoteEditingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NoteEditingDataCopyWith<$Res> get data {
  
  return $NoteEditingDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
