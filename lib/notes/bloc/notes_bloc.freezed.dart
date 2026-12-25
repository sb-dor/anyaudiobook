// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'notes_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NotesEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NotesEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotesEvent()';
}


}

/// @nodoc
class $NotesEventCopyWith<$Res>  {
$NotesEventCopyWith(NotesEvent _, $Res Function(NotesEvent) __);
}


/// Adds pattern-matching-related methods to [NotesEvent].
extension NotesEventPatterns on NotesEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Notes$LoadEvent value)?  load,TResult Function( _Notes$NotesReadEvent value)?  notesRead,TResult Function( _Notes$FailedEvent value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Notes$LoadEvent() when load != null:
return load(_that);case _Notes$NotesReadEvent() when notesRead != null:
return notesRead(_that);case _Notes$FailedEvent() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Notes$LoadEvent value)  load,required TResult Function( _Notes$NotesReadEvent value)  notesRead,required TResult Function( _Notes$FailedEvent value)  failed,}){
final _that = this;
switch (_that) {
case _Notes$LoadEvent():
return load(_that);case _Notes$NotesReadEvent():
return notesRead(_that);case _Notes$FailedEvent():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Notes$LoadEvent value)?  load,TResult? Function( _Notes$NotesReadEvent value)?  notesRead,TResult? Function( _Notes$FailedEvent value)?  failed,}){
final _that = this;
switch (_that) {
case _Notes$LoadEvent() when load != null:
return load(_that);case _Notes$NotesReadEvent() when notesRead != null:
return notesRead(_that);case _Notes$FailedEvent() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function( List<BookNote> notes)?  notesRead,TResult Function( Object error,  StackTrace stackTrace)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Notes$LoadEvent() when load != null:
return load();case _Notes$NotesReadEvent() when notesRead != null:
return notesRead(_that.notes);case _Notes$FailedEvent() when failed != null:
return failed(_that.error,_that.stackTrace);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function( List<BookNote> notes)  notesRead,required TResult Function( Object error,  StackTrace stackTrace)  failed,}) {final _that = this;
switch (_that) {
case _Notes$LoadEvent():
return load();case _Notes$NotesReadEvent():
return notesRead(_that.notes);case _Notes$FailedEvent():
return failed(_that.error,_that.stackTrace);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function( List<BookNote> notes)?  notesRead,TResult? Function( Object error,  StackTrace stackTrace)?  failed,}) {final _that = this;
switch (_that) {
case _Notes$LoadEvent() when load != null:
return load();case _Notes$NotesReadEvent() when notesRead != null:
return notesRead(_that.notes);case _Notes$FailedEvent() when failed != null:
return failed(_that.error,_that.stackTrace);case _:
  return null;

}
}

}

/// @nodoc


class _Notes$LoadEvent implements NotesEvent {
  const _Notes$LoadEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Notes$LoadEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'NotesEvent.load()';
}


}




/// @nodoc


class _Notes$NotesReadEvent implements NotesEvent {
  const _Notes$NotesReadEvent( List<BookNote> notes): _notes = notes;
  

 final  List<BookNote> _notes;
 List<BookNote> get notes {
  if (_notes is EqualUnmodifiableListView) return _notes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_notes);
}


/// Create a copy of NotesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Notes$NotesReadEventCopyWith<_Notes$NotesReadEvent> get copyWith => __$Notes$NotesReadEventCopyWithImpl<_Notes$NotesReadEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Notes$NotesReadEvent&&const DeepCollectionEquality().equals(other.notes, _notes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_notes));
}

@override
String toString() {
    return 'NotesEvent.notesRead(notes: $notes)';
}


}

/// @nodoc
abstract mixin class _$Notes$NotesReadEventCopyWith<$Res> implements $NotesEventCopyWith<$Res> {
  factory _$Notes$NotesReadEventCopyWith(_Notes$NotesReadEvent value, $Res Function(_Notes$NotesReadEvent) _then) = __$Notes$NotesReadEventCopyWithImpl;
@useResult
$Res call({
 List<BookNote> notes
});




}
/// @nodoc
class __$Notes$NotesReadEventCopyWithImpl<$Res>
    implements _$Notes$NotesReadEventCopyWith<$Res> {
  __$Notes$NotesReadEventCopyWithImpl(this._self, this._then);

  final _Notes$NotesReadEvent _self;
  final $Res Function(_Notes$NotesReadEvent) _then;

/// Create a copy of NotesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? notes = null,}) {
  return _then(_Notes$NotesReadEvent(
null == notes ? _self._notes : notes // ignore: cast_nullable_to_non_nullable
as List<BookNote>,
  ));
}


}

/// @nodoc


class _Notes$FailedEvent implements NotesEvent {
  const _Notes$FailedEvent(this.error, this.stackTrace);
  

 final  Object error;
 final  StackTrace stackTrace;

/// Create a copy of NotesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Notes$FailedEventCopyWith<_Notes$FailedEvent> get copyWith => __$Notes$FailedEventCopyWithImpl<_Notes$FailedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Notes$FailedEvent&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.stackTrace, stackTrace) || other.stackTrace == stackTrace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(error),stackTrace);
}

@override
String toString() {
    return 'NotesEvent.failed(error: $error, stackTrace: $stackTrace)';
}


}

/// @nodoc
abstract mixin class _$Notes$FailedEventCopyWith<$Res> implements $NotesEventCopyWith<$Res> {
  factory _$Notes$FailedEventCopyWith(_Notes$FailedEvent value, $Res Function(_Notes$FailedEvent) _then) = __$Notes$FailedEventCopyWithImpl;
@useResult
$Res call({
 Object error, StackTrace stackTrace
});




}
/// @nodoc
class __$Notes$FailedEventCopyWithImpl<$Res>
    implements _$Notes$FailedEventCopyWith<$Res> {
  __$Notes$FailedEventCopyWithImpl(this._self, this._then);

  final _Notes$FailedEvent _self;
  final $Res Function(_Notes$FailedEvent) _then;

/// Create a copy of NotesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,Object? stackTrace = null,}) {
  return _then(_Notes$FailedEvent(
null == error ? _self.error : error ,null == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace,
  ));
}


}

/// @nodoc
mixin _$NotesData {

/// By book, and in the order of each book; `null` until the first answer.
 List<BookNote>? get notes;/// Why the notes could not be read.
 Object? get error;
/// Create a copy of NotesData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotesDataCopyWith<NotesData> get copyWith => _$NotesDataCopyWithImpl<NotesData>(this as NotesData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotesData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotesData&&const DeepCollectionEquality().equals(other.notes, _this.notes)&&const DeepCollectionEquality().equals(other.error, _this.error));
}


@override
int get hashCode {
  final _this = this as NotesData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.notes),const DeepCollectionEquality().hash(_this.error));
}

@override
String toString() {
  final _this = this as NotesData;
  return 'NotesData(notes: ${_this.notes}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $NotesDataCopyWith<$Res>  {
  factory $NotesDataCopyWith(NotesData value, $Res Function(NotesData) _then) = _$NotesDataCopyWithImpl;
@useResult
$Res call({
 List<BookNote>? notes, Object? error
});




}
/// @nodoc
class _$NotesDataCopyWithImpl<$Res>
    implements $NotesDataCopyWith<$Res> {
  _$NotesDataCopyWithImpl(this._self, this._then);

  final NotesData _self;
  final $Res Function(NotesData) _then;

/// Create a copy of NotesData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? notes = freezed,Object? error = freezed,}) {
  return _then(NotesData(
notes: freezed == notes ? _self.notes : notes // ignore: cast_nullable_to_non_nullable
as List<BookNote>?,error: freezed == error ? _self.error : error ,
  ));
}

}


/// Adds pattern-matching-related methods to [NotesData].
extension NotesDataPatterns on NotesData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NotesData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NotesData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NotesData value)  $default,){
final _that = this;
switch (_that) {
case _NotesData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NotesData value)?  $default,){
final _that = this;
switch (_that) {
case _NotesData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<BookNote>? notes,  Object? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NotesData() when $default != null:
return $default(_that.notes,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<BookNote>? notes,  Object? error)  $default,) {final _that = this;
switch (_that) {
case _NotesData():
return $default(_that.notes,_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<BookNote>? notes,  Object? error)?  $default,) {final _that = this;
switch (_that) {
case _NotesData() when $default != null:
return $default(_that.notes,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _NotesData implements NotesData {
  const _NotesData({required  List<BookNote>? notes, required this.error}): _notes = notes;
  

/// By book, and in the order of each book; `null` until the first answer.
 final  List<BookNote>? _notes;
/// By book, and in the order of each book; `null` until the first answer.
@override List<BookNote>? get notes {
  final value = _notes;
  if (value == null) return null;
  if (_notes is EqualUnmodifiableListView) return _notes;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Why the notes could not be read.
@override final  Object? error;

/// Create a copy of NotesData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NotesDataCopyWith<_NotesData> get copyWith => __$NotesDataCopyWithImpl<_NotesData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NotesData&&const DeepCollectionEquality().equals(other.notes, _notes)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_notes),const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'NotesData(notes: $notes, error: $error)';
}


}

/// @nodoc
abstract mixin class _$NotesDataCopyWith<$Res> implements $NotesDataCopyWith<$Res> {
  factory _$NotesDataCopyWith(_NotesData value, $Res Function(_NotesData) _then) = __$NotesDataCopyWithImpl;
@override @useResult
$Res call({
 List<BookNote>? notes, Object? error
});




}
/// @nodoc
class __$NotesDataCopyWithImpl<$Res>
    implements _$NotesDataCopyWith<$Res> {
  __$NotesDataCopyWithImpl(this._self, this._then);

  final _NotesData _self;
  final $Res Function(_NotesData) _then;

/// Create a copy of NotesData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? notes = freezed,Object? error = freezed,}) {
  return _then(_NotesData(
notes: freezed == notes ? _self._notes : notes // ignore: cast_nullable_to_non_nullable
as List<BookNote>?,error: freezed == error ? _self.error : error ,
  ));
}


}

/// @nodoc
mixin _$NotesState {

 NotesData get data;
/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NotesStateCopyWith<NotesState> get copyWith => _$NotesStateCopyWithImpl<NotesState>(this as NotesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NotesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NotesState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as NotesState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as NotesState;
  return 'NotesState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $NotesStateCopyWith<$Res>  {
  factory $NotesStateCopyWith(NotesState value, $Res Function(NotesState) _then) = _$NotesStateCopyWithImpl;
@useResult
$Res call({
 NotesData data
});


$NotesDataCopyWith<$Res> get data;

}
/// @nodoc
class _$NotesStateCopyWithImpl<$Res>
    implements $NotesStateCopyWith<$Res> {
  _$NotesStateCopyWithImpl(this._self, this._then);

  final NotesState _self;
  final $Res Function(NotesState) _then;

/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(_self.copyWith(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NotesData,
  ));
}
/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotesDataCopyWith<$Res> get data {
  
  return $NotesDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [NotesState].
extension NotesStatePatterns on NotesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Notes$IdleState value)?  idle,TResult Function( Notes$ProcessingState value)?  processing,TResult Function( Notes$SuccessfulState value)?  successful,TResult Function( Notes$ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Notes$IdleState() when idle != null:
return idle(_that);case Notes$ProcessingState() when processing != null:
return processing(_that);case Notes$SuccessfulState() when successful != null:
return successful(_that);case Notes$ErrorState() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Notes$IdleState value)  idle,required TResult Function( Notes$ProcessingState value)  processing,required TResult Function( Notes$SuccessfulState value)  successful,required TResult Function( Notes$ErrorState value)  error,}){
final _that = this;
switch (_that) {
case Notes$IdleState():
return idle(_that);case Notes$ProcessingState():
return processing(_that);case Notes$SuccessfulState():
return successful(_that);case Notes$ErrorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Notes$IdleState value)?  idle,TResult? Function( Notes$ProcessingState value)?  processing,TResult? Function( Notes$SuccessfulState value)?  successful,TResult? Function( Notes$ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case Notes$IdleState() when idle != null:
return idle(_that);case Notes$ProcessingState() when processing != null:
return processing(_that);case Notes$SuccessfulState() when successful != null:
return successful(_that);case Notes$ErrorState() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( NotesData data)?  idle,TResult Function( NotesData data)?  processing,TResult Function( NotesData data)?  successful,TResult Function( NotesData data,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Notes$IdleState() when idle != null:
return idle(_that.data);case Notes$ProcessingState() when processing != null:
return processing(_that.data);case Notes$SuccessfulState() when successful != null:
return successful(_that.data);case Notes$ErrorState() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( NotesData data)  idle,required TResult Function( NotesData data)  processing,required TResult Function( NotesData data)  successful,required TResult Function( NotesData data,  Object error)  error,}) {final _that = this;
switch (_that) {
case Notes$IdleState():
return idle(_that.data);case Notes$ProcessingState():
return processing(_that.data);case Notes$SuccessfulState():
return successful(_that.data);case Notes$ErrorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( NotesData data)?  idle,TResult? Function( NotesData data)?  processing,TResult? Function( NotesData data)?  successful,TResult? Function( NotesData data,  Object error)?  error,}) {final _that = this;
switch (_that) {
case Notes$IdleState() when idle != null:
return idle(_that.data);case Notes$ProcessingState() when processing != null:
return processing(_that.data);case Notes$SuccessfulState() when successful != null:
return successful(_that.data);case Notes$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class Notes$IdleState implements NotesState {
  const Notes$IdleState({required this.data});
  

@override final  NotesData data;

/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Notes$IdleStateCopyWith<Notes$IdleState> get copyWith => _$Notes$IdleStateCopyWithImpl<Notes$IdleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Notes$IdleState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'NotesState.idle(data: $data)';
}


}

/// @nodoc
abstract mixin class $Notes$IdleStateCopyWith<$Res> implements $NotesStateCopyWith<$Res> {
  factory $Notes$IdleStateCopyWith(Notes$IdleState value, $Res Function(Notes$IdleState) _then) = _$Notes$IdleStateCopyWithImpl;
@override @useResult
$Res call({
 NotesData data
});


@override $NotesDataCopyWith<$Res> get data;

}
/// @nodoc
class _$Notes$IdleStateCopyWithImpl<$Res>
    implements $Notes$IdleStateCopyWith<$Res> {
  _$Notes$IdleStateCopyWithImpl(this._self, this._then);

  final Notes$IdleState _self;
  final $Res Function(Notes$IdleState) _then;

/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(Notes$IdleState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NotesData,
  ));
}

/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotesDataCopyWith<$Res> get data {
  
  return $NotesDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class Notes$ProcessingState implements NotesState {
  const Notes$ProcessingState({required this.data});
  

@override final  NotesData data;

/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Notes$ProcessingStateCopyWith<Notes$ProcessingState> get copyWith => _$Notes$ProcessingStateCopyWithImpl<Notes$ProcessingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Notes$ProcessingState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'NotesState.processing(data: $data)';
}


}

/// @nodoc
abstract mixin class $Notes$ProcessingStateCopyWith<$Res> implements $NotesStateCopyWith<$Res> {
  factory $Notes$ProcessingStateCopyWith(Notes$ProcessingState value, $Res Function(Notes$ProcessingState) _then) = _$Notes$ProcessingStateCopyWithImpl;
@override @useResult
$Res call({
 NotesData data
});


@override $NotesDataCopyWith<$Res> get data;

}
/// @nodoc
class _$Notes$ProcessingStateCopyWithImpl<$Res>
    implements $Notes$ProcessingStateCopyWith<$Res> {
  _$Notes$ProcessingStateCopyWithImpl(this._self, this._then);

  final Notes$ProcessingState _self;
  final $Res Function(Notes$ProcessingState) _then;

/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(Notes$ProcessingState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NotesData,
  ));
}

/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotesDataCopyWith<$Res> get data {
  
  return $NotesDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class Notes$SuccessfulState implements NotesState {
  const Notes$SuccessfulState({required this.data});
  

@override final  NotesData data;

/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Notes$SuccessfulStateCopyWith<Notes$SuccessfulState> get copyWith => _$Notes$SuccessfulStateCopyWithImpl<Notes$SuccessfulState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Notes$SuccessfulState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'NotesState.successful(data: $data)';
}


}

/// @nodoc
abstract mixin class $Notes$SuccessfulStateCopyWith<$Res> implements $NotesStateCopyWith<$Res> {
  factory $Notes$SuccessfulStateCopyWith(Notes$SuccessfulState value, $Res Function(Notes$SuccessfulState) _then) = _$Notes$SuccessfulStateCopyWithImpl;
@override @useResult
$Res call({
 NotesData data
});


@override $NotesDataCopyWith<$Res> get data;

}
/// @nodoc
class _$Notes$SuccessfulStateCopyWithImpl<$Res>
    implements $Notes$SuccessfulStateCopyWith<$Res> {
  _$Notes$SuccessfulStateCopyWithImpl(this._self, this._then);

  final Notes$SuccessfulState _self;
  final $Res Function(Notes$SuccessfulState) _then;

/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(Notes$SuccessfulState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NotesData,
  ));
}

/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotesDataCopyWith<$Res> get data {
  
  return $NotesDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class Notes$ErrorState implements NotesState {
  const Notes$ErrorState({required this.data, required this.error});
  

@override final  NotesData data;
 final  Object error;

/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Notes$ErrorStateCopyWith<Notes$ErrorState> get copyWith => _$Notes$ErrorStateCopyWithImpl<Notes$ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Notes$ErrorState&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'NotesState.error(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class $Notes$ErrorStateCopyWith<$Res> implements $NotesStateCopyWith<$Res> {
  factory $Notes$ErrorStateCopyWith(Notes$ErrorState value, $Res Function(Notes$ErrorState) _then) = _$Notes$ErrorStateCopyWithImpl;
@override @useResult
$Res call({
 NotesData data, Object error
});


@override $NotesDataCopyWith<$Res> get data;

}
/// @nodoc
class _$Notes$ErrorStateCopyWithImpl<$Res>
    implements $Notes$ErrorStateCopyWith<$Res> {
  _$Notes$ErrorStateCopyWithImpl(this._self, this._then);

  final Notes$ErrorState _self;
  final $Res Function(Notes$ErrorState) _then;

/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? error = null,}) {
  return _then(Notes$ErrorState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as NotesData,error: null == error ? _self.error : error ,
  ));
}

/// Create a copy of NotesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$NotesDataCopyWith<$Res> get data {
  
  return $NotesDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
