// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_places_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SavedPlacesEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedPlacesEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SavedPlacesEvent()';
}


}

/// @nodoc
class $SavedPlacesEventCopyWith<$Res>  {
$SavedPlacesEventCopyWith(SavedPlacesEvent _, $Res Function(SavedPlacesEvent) __);
}


/// Adds pattern-matching-related methods to [SavedPlacesEvent].
extension SavedPlacesEventPatterns on SavedPlacesEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _SavedPlaces$LoadEvent value)?  load,TResult Function( _SavedPlaces$ToggleEvent value)?  toggle,TResult Function( _SavedPlaces$MessageReadEvent value)?  messageRead,TResult Function( _SavedPlaces$PlacesReadEvent value)?  placesRead,TResult Function( _SavedPlaces$FailedEvent value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedPlaces$LoadEvent() when load != null:
return load(_that);case _SavedPlaces$ToggleEvent() when toggle != null:
return toggle(_that);case _SavedPlaces$MessageReadEvent() when messageRead != null:
return messageRead(_that);case _SavedPlaces$PlacesReadEvent() when placesRead != null:
return placesRead(_that);case _SavedPlaces$FailedEvent() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _SavedPlaces$LoadEvent value)  load,required TResult Function( _SavedPlaces$ToggleEvent value)  toggle,required TResult Function( _SavedPlaces$MessageReadEvent value)  messageRead,required TResult Function( _SavedPlaces$PlacesReadEvent value)  placesRead,required TResult Function( _SavedPlaces$FailedEvent value)  failed,}){
final _that = this;
switch (_that) {
case _SavedPlaces$LoadEvent():
return load(_that);case _SavedPlaces$ToggleEvent():
return toggle(_that);case _SavedPlaces$MessageReadEvent():
return messageRead(_that);case _SavedPlaces$PlacesReadEvent():
return placesRead(_that);case _SavedPlaces$FailedEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _SavedPlaces$LoadEvent value)?  load,TResult? Function( _SavedPlaces$ToggleEvent value)?  toggle,TResult? Function( _SavedPlaces$MessageReadEvent value)?  messageRead,TResult? Function( _SavedPlaces$PlacesReadEvent value)?  placesRead,TResult? Function( _SavedPlaces$FailedEvent value)?  failed,}){
final _that = this;
switch (_that) {
case _SavedPlaces$LoadEvent() when load != null:
return load(_that);case _SavedPlaces$ToggleEvent() when toggle != null:
return toggle(_that);case _SavedPlaces$MessageReadEvent() when messageRead != null:
return messageRead(_that);case _SavedPlaces$PlacesReadEvent() when placesRead != null:
return placesRead(_that);case _SavedPlaces$FailedEvent() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function( int sentence)?  toggle,TResult Function()?  messageRead,TResult Function( List<SavedPlace> places)?  placesRead,TResult Function( Object error,  StackTrace stackTrace)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedPlaces$LoadEvent() when load != null:
return load();case _SavedPlaces$ToggleEvent() when toggle != null:
return toggle(_that.sentence);case _SavedPlaces$MessageReadEvent() when messageRead != null:
return messageRead();case _SavedPlaces$PlacesReadEvent() when placesRead != null:
return placesRead(_that.places);case _SavedPlaces$FailedEvent() when failed != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function( int sentence)  toggle,required TResult Function()  messageRead,required TResult Function( List<SavedPlace> places)  placesRead,required TResult Function( Object error,  StackTrace stackTrace)  failed,}) {final _that = this;
switch (_that) {
case _SavedPlaces$LoadEvent():
return load();case _SavedPlaces$ToggleEvent():
return toggle(_that.sentence);case _SavedPlaces$MessageReadEvent():
return messageRead();case _SavedPlaces$PlacesReadEvent():
return placesRead(_that.places);case _SavedPlaces$FailedEvent():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function( int sentence)?  toggle,TResult? Function()?  messageRead,TResult? Function( List<SavedPlace> places)?  placesRead,TResult? Function( Object error,  StackTrace stackTrace)?  failed,}) {final _that = this;
switch (_that) {
case _SavedPlaces$LoadEvent() when load != null:
return load();case _SavedPlaces$ToggleEvent() when toggle != null:
return toggle(_that.sentence);case _SavedPlaces$MessageReadEvent() when messageRead != null:
return messageRead();case _SavedPlaces$PlacesReadEvent() when placesRead != null:
return placesRead(_that.places);case _SavedPlaces$FailedEvent() when failed != null:
return failed(_that.error,_that.stackTrace);case _:
  return null;

}
}

}

/// @nodoc


class _SavedPlaces$LoadEvent implements SavedPlacesEvent {
  const _SavedPlaces$LoadEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedPlaces$LoadEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SavedPlacesEvent.load()';
}


}




/// @nodoc


class _SavedPlaces$ToggleEvent implements SavedPlacesEvent {
  const _SavedPlaces$ToggleEvent(this.sentence);
  

 final  int sentence;

/// Create a copy of SavedPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedPlaces$ToggleEventCopyWith<_SavedPlaces$ToggleEvent> get copyWith => __$SavedPlaces$ToggleEventCopyWithImpl<_SavedPlaces$ToggleEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedPlaces$ToggleEvent&&(identical(other.sentence, sentence) || other.sentence == sentence));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sentence);
}

@override
String toString() {
    return 'SavedPlacesEvent.toggle(sentence: $sentence)';
}


}

/// @nodoc
abstract mixin class _$SavedPlaces$ToggleEventCopyWith<$Res> implements $SavedPlacesEventCopyWith<$Res> {
  factory _$SavedPlaces$ToggleEventCopyWith(_SavedPlaces$ToggleEvent value, $Res Function(_SavedPlaces$ToggleEvent) _then) = __$SavedPlaces$ToggleEventCopyWithImpl;
@useResult
$Res call({
 int sentence
});




}
/// @nodoc
class __$SavedPlaces$ToggleEventCopyWithImpl<$Res>
    implements _$SavedPlaces$ToggleEventCopyWith<$Res> {
  __$SavedPlaces$ToggleEventCopyWithImpl(this._self, this._then);

  final _SavedPlaces$ToggleEvent _self;
  final $Res Function(_SavedPlaces$ToggleEvent) _then;

/// Create a copy of SavedPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sentence = null,}) {
  return _then(_SavedPlaces$ToggleEvent(
null == sentence ? _self.sentence : sentence // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _SavedPlaces$MessageReadEvent implements SavedPlacesEvent {
  const _SavedPlaces$MessageReadEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedPlaces$MessageReadEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SavedPlacesEvent.messageRead()';
}


}




/// @nodoc


class _SavedPlaces$PlacesReadEvent implements SavedPlacesEvent {
  const _SavedPlaces$PlacesReadEvent( List<SavedPlace> places): _places = places;
  

 final  List<SavedPlace> _places;
 List<SavedPlace> get places {
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_places);
}


/// Create a copy of SavedPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedPlaces$PlacesReadEventCopyWith<_SavedPlaces$PlacesReadEvent> get copyWith => __$SavedPlaces$PlacesReadEventCopyWithImpl<_SavedPlaces$PlacesReadEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedPlaces$PlacesReadEvent&&const DeepCollectionEquality().equals(other.places, _places));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_places));
}

@override
String toString() {
    return 'SavedPlacesEvent.placesRead(places: $places)';
}


}

/// @nodoc
abstract mixin class _$SavedPlaces$PlacesReadEventCopyWith<$Res> implements $SavedPlacesEventCopyWith<$Res> {
  factory _$SavedPlaces$PlacesReadEventCopyWith(_SavedPlaces$PlacesReadEvent value, $Res Function(_SavedPlaces$PlacesReadEvent) _then) = __$SavedPlaces$PlacesReadEventCopyWithImpl;
@useResult
$Res call({
 List<SavedPlace> places
});




}
/// @nodoc
class __$SavedPlaces$PlacesReadEventCopyWithImpl<$Res>
    implements _$SavedPlaces$PlacesReadEventCopyWith<$Res> {
  __$SavedPlaces$PlacesReadEventCopyWithImpl(this._self, this._then);

  final _SavedPlaces$PlacesReadEvent _self;
  final $Res Function(_SavedPlaces$PlacesReadEvent) _then;

/// Create a copy of SavedPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? places = null,}) {
  return _then(_SavedPlaces$PlacesReadEvent(
null == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<SavedPlace>,
  ));
}


}

/// @nodoc


class _SavedPlaces$FailedEvent implements SavedPlacesEvent {
  const _SavedPlaces$FailedEvent(this.error, this.stackTrace);
  

 final  Object error;
 final  StackTrace stackTrace;

/// Create a copy of SavedPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedPlaces$FailedEventCopyWith<_SavedPlaces$FailedEvent> get copyWith => __$SavedPlaces$FailedEventCopyWithImpl<_SavedPlaces$FailedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedPlaces$FailedEvent&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.stackTrace, stackTrace) || other.stackTrace == stackTrace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(error),stackTrace);
}

@override
String toString() {
    return 'SavedPlacesEvent.failed(error: $error, stackTrace: $stackTrace)';
}


}

/// @nodoc
abstract mixin class _$SavedPlaces$FailedEventCopyWith<$Res> implements $SavedPlacesEventCopyWith<$Res> {
  factory _$SavedPlaces$FailedEventCopyWith(_SavedPlaces$FailedEvent value, $Res Function(_SavedPlaces$FailedEvent) _then) = __$SavedPlaces$FailedEventCopyWithImpl;
@useResult
$Res call({
 Object error, StackTrace stackTrace
});




}
/// @nodoc
class __$SavedPlaces$FailedEventCopyWithImpl<$Res>
    implements _$SavedPlaces$FailedEventCopyWith<$Res> {
  __$SavedPlaces$FailedEventCopyWithImpl(this._self, this._then);

  final _SavedPlaces$FailedEvent _self;
  final $Res Function(_SavedPlaces$FailedEvent) _then;

/// Create a copy of SavedPlacesEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,Object? stackTrace = null,}) {
  return _then(_SavedPlaces$FailedEvent(
null == error ? _self.error : error ,null == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace,
  ));
}


}

/// @nodoc
mixin _$SavedPlacesData {

/// In the order of the book; `null` until the first answer.
 List<SavedPlace>? get places;/// Why the places could not be read.
 Object? get error;/// The sentences whose mark is being changed, until [places] show it: another change of one would
/// undo what the listener does not see yet.
 Set<int> get changing;/// Whether the last mark could be neither made nor taken away.
 bool get notChanged;
/// Create a copy of SavedPlacesData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedPlacesDataCopyWith<SavedPlacesData> get copyWith => _$SavedPlacesDataCopyWithImpl<SavedPlacesData>(this as SavedPlacesData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SavedPlacesData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedPlacesData&&const DeepCollectionEquality().equals(other.places, _this.places)&&const DeepCollectionEquality().equals(other.error, _this.error)&&const DeepCollectionEquality().equals(other.changing, _this.changing)&&(identical(other.notChanged, _this.notChanged) || other.notChanged == _this.notChanged));
}


@override
int get hashCode {
  final _this = this as SavedPlacesData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.places),const DeepCollectionEquality().hash(_this.error),const DeepCollectionEquality().hash(_this.changing),_this.notChanged);
}

@override
String toString() {
  final _this = this as SavedPlacesData;
  return 'SavedPlacesData(places: ${_this.places}, error: ${_this.error}, changing: ${_this.changing}, notChanged: ${_this.notChanged})';
}


}

/// @nodoc
abstract mixin class $SavedPlacesDataCopyWith<$Res>  {
  factory $SavedPlacesDataCopyWith(SavedPlacesData value, $Res Function(SavedPlacesData) _then) = _$SavedPlacesDataCopyWithImpl;
@useResult
$Res call({
 List<SavedPlace>? places, Object? error, Set<int> changing, bool notChanged
});




}
/// @nodoc
class _$SavedPlacesDataCopyWithImpl<$Res>
    implements $SavedPlacesDataCopyWith<$Res> {
  _$SavedPlacesDataCopyWithImpl(this._self, this._then);

  final SavedPlacesData _self;
  final $Res Function(SavedPlacesData) _then;

/// Create a copy of SavedPlacesData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? places = freezed,Object? error = freezed,Object? changing = null,Object? notChanged = null,}) {
  return _then(SavedPlacesData(
places: freezed == places ? _self.places : places // ignore: cast_nullable_to_non_nullable
as List<SavedPlace>?,error: freezed == error ? _self.error : error ,changing: null == changing ? _self.changing : changing // ignore: cast_nullable_to_non_nullable
as Set<int>,notChanged: null == notChanged ? _self.notChanged : notChanged // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SavedPlacesData].
extension SavedPlacesDataPatterns on SavedPlacesData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedPlacesData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedPlacesData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedPlacesData value)  $default,){
final _that = this;
switch (_that) {
case _SavedPlacesData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedPlacesData value)?  $default,){
final _that = this;
switch (_that) {
case _SavedPlacesData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SavedPlace>? places,  Object? error,  Set<int> changing,  bool notChanged)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedPlacesData() when $default != null:
return $default(_that.places,_that.error,_that.changing,_that.notChanged);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SavedPlace>? places,  Object? error,  Set<int> changing,  bool notChanged)  $default,) {final _that = this;
switch (_that) {
case _SavedPlacesData():
return $default(_that.places,_that.error,_that.changing,_that.notChanged);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SavedPlace>? places,  Object? error,  Set<int> changing,  bool notChanged)?  $default,) {final _that = this;
switch (_that) {
case _SavedPlacesData() when $default != null:
return $default(_that.places,_that.error,_that.changing,_that.notChanged);case _:
  return null;

}
}

}

/// @nodoc


class _SavedPlacesData extends SavedPlacesData {
  const _SavedPlacesData({required  List<SavedPlace>? places, required this.error, required  Set<int> changing, required this.notChanged}): _places = places,_changing = changing,super._();
  

/// In the order of the book; `null` until the first answer.
 final  List<SavedPlace>? _places;
/// In the order of the book; `null` until the first answer.
@override List<SavedPlace>? get places {
  final value = _places;
  if (value == null) return null;
  if (_places is EqualUnmodifiableListView) return _places;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Why the places could not be read.
@override final  Object? error;
/// The sentences whose mark is being changed, until [places] show it: another change of one would
/// undo what the listener does not see yet.
 final  Set<int> _changing;
/// The sentences whose mark is being changed, until [places] show it: another change of one would
/// undo what the listener does not see yet.
@override Set<int> get changing {
  if (_changing is EqualUnmodifiableSetView) return _changing;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_changing);
}

/// Whether the last mark could be neither made nor taken away.
@override final  bool notChanged;

/// Create a copy of SavedPlacesData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedPlacesDataCopyWith<_SavedPlacesData> get copyWith => __$SavedPlacesDataCopyWithImpl<_SavedPlacesData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedPlacesData&&const DeepCollectionEquality().equals(other.places, _places)&&const DeepCollectionEquality().equals(other.error, error)&&const DeepCollectionEquality().equals(other.changing, _changing)&&(identical(other.notChanged, notChanged) || other.notChanged == notChanged));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_places),const DeepCollectionEquality().hash(error),const DeepCollectionEquality().hash(_changing),notChanged);
}

@override
String toString() {
    return 'SavedPlacesData(places: $places, error: $error, changing: $changing, notChanged: $notChanged)';
}


}

/// @nodoc
abstract mixin class _$SavedPlacesDataCopyWith<$Res> implements $SavedPlacesDataCopyWith<$Res> {
  factory _$SavedPlacesDataCopyWith(_SavedPlacesData value, $Res Function(_SavedPlacesData) _then) = __$SavedPlacesDataCopyWithImpl;
@override @useResult
$Res call({
 List<SavedPlace>? places, Object? error, Set<int> changing, bool notChanged
});




}
/// @nodoc
class __$SavedPlacesDataCopyWithImpl<$Res>
    implements _$SavedPlacesDataCopyWith<$Res> {
  __$SavedPlacesDataCopyWithImpl(this._self, this._then);

  final _SavedPlacesData _self;
  final $Res Function(_SavedPlacesData) _then;

/// Create a copy of SavedPlacesData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? places = freezed,Object? error = freezed,Object? changing = null,Object? notChanged = null,}) {
  return _then(_SavedPlacesData(
places: freezed == places ? _self._places : places // ignore: cast_nullable_to_non_nullable
as List<SavedPlace>?,error: freezed == error ? _self.error : error ,changing: null == changing ? _self._changing : changing // ignore: cast_nullable_to_non_nullable
as Set<int>,notChanged: null == notChanged ? _self.notChanged : notChanged // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$SavedPlacesState {

 SavedPlacesData get data;
/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedPlacesStateCopyWith<SavedPlacesState> get copyWith => _$SavedPlacesStateCopyWithImpl<SavedPlacesState>(this as SavedPlacesState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SavedPlacesState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedPlacesState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as SavedPlacesState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as SavedPlacesState;
  return 'SavedPlacesState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $SavedPlacesStateCopyWith<$Res>  {
  factory $SavedPlacesStateCopyWith(SavedPlacesState value, $Res Function(SavedPlacesState) _then) = _$SavedPlacesStateCopyWithImpl;
@useResult
$Res call({
 SavedPlacesData data
});


$SavedPlacesDataCopyWith<$Res> get data;

}
/// @nodoc
class _$SavedPlacesStateCopyWithImpl<$Res>
    implements $SavedPlacesStateCopyWith<$Res> {
  _$SavedPlacesStateCopyWithImpl(this._self, this._then);

  final SavedPlacesState _self;
  final $Res Function(SavedPlacesState) _then;

/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(_self.copyWith(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as SavedPlacesData,
  ));
}
/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedPlacesDataCopyWith<$Res> get data {
  
  return $SavedPlacesDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [SavedPlacesState].
extension SavedPlacesStatePatterns on SavedPlacesState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( SavedPlaces$IdleState value)?  idle,TResult Function( SavedPlaces$ProcessingState value)?  processing,TResult Function( SavedPlaces$SuccessfulState value)?  successful,TResult Function( SavedPlaces$ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case SavedPlaces$IdleState() when idle != null:
return idle(_that);case SavedPlaces$ProcessingState() when processing != null:
return processing(_that);case SavedPlaces$SuccessfulState() when successful != null:
return successful(_that);case SavedPlaces$ErrorState() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( SavedPlaces$IdleState value)  idle,required TResult Function( SavedPlaces$ProcessingState value)  processing,required TResult Function( SavedPlaces$SuccessfulState value)  successful,required TResult Function( SavedPlaces$ErrorState value)  error,}){
final _that = this;
switch (_that) {
case SavedPlaces$IdleState():
return idle(_that);case SavedPlaces$ProcessingState():
return processing(_that);case SavedPlaces$SuccessfulState():
return successful(_that);case SavedPlaces$ErrorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( SavedPlaces$IdleState value)?  idle,TResult? Function( SavedPlaces$ProcessingState value)?  processing,TResult? Function( SavedPlaces$SuccessfulState value)?  successful,TResult? Function( SavedPlaces$ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case SavedPlaces$IdleState() when idle != null:
return idle(_that);case SavedPlaces$ProcessingState() when processing != null:
return processing(_that);case SavedPlaces$SuccessfulState() when successful != null:
return successful(_that);case SavedPlaces$ErrorState() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( SavedPlacesData data)?  idle,TResult Function( SavedPlacesData data)?  processing,TResult Function( SavedPlacesData data)?  successful,TResult Function( SavedPlacesData data,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case SavedPlaces$IdleState() when idle != null:
return idle(_that.data);case SavedPlaces$ProcessingState() when processing != null:
return processing(_that.data);case SavedPlaces$SuccessfulState() when successful != null:
return successful(_that.data);case SavedPlaces$ErrorState() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( SavedPlacesData data)  idle,required TResult Function( SavedPlacesData data)  processing,required TResult Function( SavedPlacesData data)  successful,required TResult Function( SavedPlacesData data,  Object error)  error,}) {final _that = this;
switch (_that) {
case SavedPlaces$IdleState():
return idle(_that.data);case SavedPlaces$ProcessingState():
return processing(_that.data);case SavedPlaces$SuccessfulState():
return successful(_that.data);case SavedPlaces$ErrorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( SavedPlacesData data)?  idle,TResult? Function( SavedPlacesData data)?  processing,TResult? Function( SavedPlacesData data)?  successful,TResult? Function( SavedPlacesData data,  Object error)?  error,}) {final _that = this;
switch (_that) {
case SavedPlaces$IdleState() when idle != null:
return idle(_that.data);case SavedPlaces$ProcessingState() when processing != null:
return processing(_that.data);case SavedPlaces$SuccessfulState() when successful != null:
return successful(_that.data);case SavedPlaces$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class SavedPlaces$IdleState implements SavedPlacesState {
  const SavedPlaces$IdleState({required this.data});
  

@override final  SavedPlacesData data;

/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedPlaces$IdleStateCopyWith<SavedPlaces$IdleState> get copyWith => _$SavedPlaces$IdleStateCopyWithImpl<SavedPlaces$IdleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedPlaces$IdleState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'SavedPlacesState.idle(data: $data)';
}


}

/// @nodoc
abstract mixin class $SavedPlaces$IdleStateCopyWith<$Res> implements $SavedPlacesStateCopyWith<$Res> {
  factory $SavedPlaces$IdleStateCopyWith(SavedPlaces$IdleState value, $Res Function(SavedPlaces$IdleState) _then) = _$SavedPlaces$IdleStateCopyWithImpl;
@override @useResult
$Res call({
 SavedPlacesData data
});


@override $SavedPlacesDataCopyWith<$Res> get data;

}
/// @nodoc
class _$SavedPlaces$IdleStateCopyWithImpl<$Res>
    implements $SavedPlaces$IdleStateCopyWith<$Res> {
  _$SavedPlaces$IdleStateCopyWithImpl(this._self, this._then);

  final SavedPlaces$IdleState _self;
  final $Res Function(SavedPlaces$IdleState) _then;

/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(SavedPlaces$IdleState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as SavedPlacesData,
  ));
}

/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedPlacesDataCopyWith<$Res> get data {
  
  return $SavedPlacesDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class SavedPlaces$ProcessingState implements SavedPlacesState {
  const SavedPlaces$ProcessingState({required this.data});
  

@override final  SavedPlacesData data;

/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedPlaces$ProcessingStateCopyWith<SavedPlaces$ProcessingState> get copyWith => _$SavedPlaces$ProcessingStateCopyWithImpl<SavedPlaces$ProcessingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedPlaces$ProcessingState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'SavedPlacesState.processing(data: $data)';
}


}

/// @nodoc
abstract mixin class $SavedPlaces$ProcessingStateCopyWith<$Res> implements $SavedPlacesStateCopyWith<$Res> {
  factory $SavedPlaces$ProcessingStateCopyWith(SavedPlaces$ProcessingState value, $Res Function(SavedPlaces$ProcessingState) _then) = _$SavedPlaces$ProcessingStateCopyWithImpl;
@override @useResult
$Res call({
 SavedPlacesData data
});


@override $SavedPlacesDataCopyWith<$Res> get data;

}
/// @nodoc
class _$SavedPlaces$ProcessingStateCopyWithImpl<$Res>
    implements $SavedPlaces$ProcessingStateCopyWith<$Res> {
  _$SavedPlaces$ProcessingStateCopyWithImpl(this._self, this._then);

  final SavedPlaces$ProcessingState _self;
  final $Res Function(SavedPlaces$ProcessingState) _then;

/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(SavedPlaces$ProcessingState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as SavedPlacesData,
  ));
}

/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedPlacesDataCopyWith<$Res> get data {
  
  return $SavedPlacesDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class SavedPlaces$SuccessfulState implements SavedPlacesState {
  const SavedPlaces$SuccessfulState({required this.data});
  

@override final  SavedPlacesData data;

/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedPlaces$SuccessfulStateCopyWith<SavedPlaces$SuccessfulState> get copyWith => _$SavedPlaces$SuccessfulStateCopyWithImpl<SavedPlaces$SuccessfulState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedPlaces$SuccessfulState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'SavedPlacesState.successful(data: $data)';
}


}

/// @nodoc
abstract mixin class $SavedPlaces$SuccessfulStateCopyWith<$Res> implements $SavedPlacesStateCopyWith<$Res> {
  factory $SavedPlaces$SuccessfulStateCopyWith(SavedPlaces$SuccessfulState value, $Res Function(SavedPlaces$SuccessfulState) _then) = _$SavedPlaces$SuccessfulStateCopyWithImpl;
@override @useResult
$Res call({
 SavedPlacesData data
});


@override $SavedPlacesDataCopyWith<$Res> get data;

}
/// @nodoc
class _$SavedPlaces$SuccessfulStateCopyWithImpl<$Res>
    implements $SavedPlaces$SuccessfulStateCopyWith<$Res> {
  _$SavedPlaces$SuccessfulStateCopyWithImpl(this._self, this._then);

  final SavedPlaces$SuccessfulState _self;
  final $Res Function(SavedPlaces$SuccessfulState) _then;

/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(SavedPlaces$SuccessfulState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as SavedPlacesData,
  ));
}

/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedPlacesDataCopyWith<$Res> get data {
  
  return $SavedPlacesDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class SavedPlaces$ErrorState implements SavedPlacesState {
  const SavedPlaces$ErrorState({required this.data, required this.error});
  

@override final  SavedPlacesData data;
 final  Object error;

/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedPlaces$ErrorStateCopyWith<SavedPlaces$ErrorState> get copyWith => _$SavedPlaces$ErrorStateCopyWithImpl<SavedPlaces$ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedPlaces$ErrorState&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'SavedPlacesState.error(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class $SavedPlaces$ErrorStateCopyWith<$Res> implements $SavedPlacesStateCopyWith<$Res> {
  factory $SavedPlaces$ErrorStateCopyWith(SavedPlaces$ErrorState value, $Res Function(SavedPlaces$ErrorState) _then) = _$SavedPlaces$ErrorStateCopyWithImpl;
@override @useResult
$Res call({
 SavedPlacesData data, Object error
});


@override $SavedPlacesDataCopyWith<$Res> get data;

}
/// @nodoc
class _$SavedPlaces$ErrorStateCopyWithImpl<$Res>
    implements $SavedPlaces$ErrorStateCopyWith<$Res> {
  _$SavedPlaces$ErrorStateCopyWithImpl(this._self, this._then);

  final SavedPlaces$ErrorState _self;
  final $Res Function(SavedPlaces$ErrorState) _then;

/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? error = null,}) {
  return _then(SavedPlaces$ErrorState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as SavedPlacesData,error: null == error ? _self.error : error ,
  ));
}

/// Create a copy of SavedPlacesState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$SavedPlacesDataCopyWith<$Res> get data {
  
  return $SavedPlacesDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
