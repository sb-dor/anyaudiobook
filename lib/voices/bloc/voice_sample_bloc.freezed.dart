// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_sample_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VoiceSampleEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceSampleEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceSampleEvent()';
}


}

/// @nodoc
class $VoiceSampleEventCopyWith<$Res>  {
$VoiceSampleEventCopyWith(VoiceSampleEvent _, $Res Function(VoiceSampleEvent) __);
}


/// Adds pattern-matching-related methods to [VoiceSampleEvent].
extension VoiceSampleEventPatterns on VoiceSampleEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _VoiceSample$PlayEvent value)?  play,TResult Function( _VoiceSample$StopEvent value)?  stop,TResult Function( _VoiceSample$LanguageChangedEvent value)?  languageChanged,TResult Function( _VoiceSample$EndedEvent value)?  ended,TResult Function( _VoiceSample$FailedEvent value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoiceSample$PlayEvent() when play != null:
return play(_that);case _VoiceSample$StopEvent() when stop != null:
return stop(_that);case _VoiceSample$LanguageChangedEvent() when languageChanged != null:
return languageChanged(_that);case _VoiceSample$EndedEvent() when ended != null:
return ended(_that);case _VoiceSample$FailedEvent() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _VoiceSample$PlayEvent value)  play,required TResult Function( _VoiceSample$StopEvent value)  stop,required TResult Function( _VoiceSample$LanguageChangedEvent value)  languageChanged,required TResult Function( _VoiceSample$EndedEvent value)  ended,required TResult Function( _VoiceSample$FailedEvent value)  failed,}){
final _that = this;
switch (_that) {
case _VoiceSample$PlayEvent():
return play(_that);case _VoiceSample$StopEvent():
return stop(_that);case _VoiceSample$LanguageChangedEvent():
return languageChanged(_that);case _VoiceSample$EndedEvent():
return ended(_that);case _VoiceSample$FailedEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _VoiceSample$PlayEvent value)?  play,TResult? Function( _VoiceSample$StopEvent value)?  stop,TResult? Function( _VoiceSample$LanguageChangedEvent value)?  languageChanged,TResult? Function( _VoiceSample$EndedEvent value)?  ended,TResult? Function( _VoiceSample$FailedEvent value)?  failed,}){
final _that = this;
switch (_that) {
case _VoiceSample$PlayEvent() when play != null:
return play(_that);case _VoiceSample$StopEvent() when stop != null:
return stop(_that);case _VoiceSample$LanguageChangedEvent() when languageChanged != null:
return languageChanged(_that);case _VoiceSample$EndedEvent() when ended != null:
return ended(_that);case _VoiceSample$FailedEvent() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int voice)?  play,TResult Function()?  stop,TResult Function( bool russian)?  languageChanged,TResult Function( int sample)?  ended,TResult Function( int sample,  Object error,  StackTrace stackTrace)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoiceSample$PlayEvent() when play != null:
return play(_that.voice);case _VoiceSample$StopEvent() when stop != null:
return stop();case _VoiceSample$LanguageChangedEvent() when languageChanged != null:
return languageChanged(_that.russian);case _VoiceSample$EndedEvent() when ended != null:
return ended(_that.sample);case _VoiceSample$FailedEvent() when failed != null:
return failed(_that.sample,_that.error,_that.stackTrace);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int voice)  play,required TResult Function()  stop,required TResult Function( bool russian)  languageChanged,required TResult Function( int sample)  ended,required TResult Function( int sample,  Object error,  StackTrace stackTrace)  failed,}) {final _that = this;
switch (_that) {
case _VoiceSample$PlayEvent():
return play(_that.voice);case _VoiceSample$StopEvent():
return stop();case _VoiceSample$LanguageChangedEvent():
return languageChanged(_that.russian);case _VoiceSample$EndedEvent():
return ended(_that.sample);case _VoiceSample$FailedEvent():
return failed(_that.sample,_that.error,_that.stackTrace);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int voice)?  play,TResult? Function()?  stop,TResult? Function( bool russian)?  languageChanged,TResult? Function( int sample)?  ended,TResult? Function( int sample,  Object error,  StackTrace stackTrace)?  failed,}) {final _that = this;
switch (_that) {
case _VoiceSample$PlayEvent() when play != null:
return play(_that.voice);case _VoiceSample$StopEvent() when stop != null:
return stop();case _VoiceSample$LanguageChangedEvent() when languageChanged != null:
return languageChanged(_that.russian);case _VoiceSample$EndedEvent() when ended != null:
return ended(_that.sample);case _VoiceSample$FailedEvent() when failed != null:
return failed(_that.sample,_that.error,_that.stackTrace);case _:
  return null;

}
}

}

/// @nodoc


class _VoiceSample$PlayEvent implements VoiceSampleEvent {
  const _VoiceSample$PlayEvent(this.voice);
  

 final  int voice;

/// Create a copy of VoiceSampleEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceSample$PlayEventCopyWith<_VoiceSample$PlayEvent> get copyWith => __$VoiceSample$PlayEventCopyWithImpl<_VoiceSample$PlayEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceSample$PlayEvent&&(identical(other.voice, voice) || other.voice == voice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,voice);
}

@override
String toString() {
    return 'VoiceSampleEvent.play(voice: $voice)';
}


}

/// @nodoc
abstract mixin class _$VoiceSample$PlayEventCopyWith<$Res> implements $VoiceSampleEventCopyWith<$Res> {
  factory _$VoiceSample$PlayEventCopyWith(_VoiceSample$PlayEvent value, $Res Function(_VoiceSample$PlayEvent) _then) = __$VoiceSample$PlayEventCopyWithImpl;
@useResult
$Res call({
 int voice
});




}
/// @nodoc
class __$VoiceSample$PlayEventCopyWithImpl<$Res>
    implements _$VoiceSample$PlayEventCopyWith<$Res> {
  __$VoiceSample$PlayEventCopyWithImpl(this._self, this._then);

  final _VoiceSample$PlayEvent _self;
  final $Res Function(_VoiceSample$PlayEvent) _then;

/// Create a copy of VoiceSampleEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? voice = null,}) {
  return _then(_VoiceSample$PlayEvent(
null == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _VoiceSample$StopEvent implements VoiceSampleEvent {
  const _VoiceSample$StopEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceSample$StopEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceSampleEvent.stop()';
}


}




/// @nodoc


class _VoiceSample$LanguageChangedEvent implements VoiceSampleEvent {
  const _VoiceSample$LanguageChangedEvent({required this.russian});
  

 final  bool russian;

/// Create a copy of VoiceSampleEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceSample$LanguageChangedEventCopyWith<_VoiceSample$LanguageChangedEvent> get copyWith => __$VoiceSample$LanguageChangedEventCopyWithImpl<_VoiceSample$LanguageChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceSample$LanguageChangedEvent&&(identical(other.russian, russian) || other.russian == russian));
}


@override
int get hashCode {
    return Object.hash(runtimeType,russian);
}

@override
String toString() {
    return 'VoiceSampleEvent.languageChanged(russian: $russian)';
}


}

/// @nodoc
abstract mixin class _$VoiceSample$LanguageChangedEventCopyWith<$Res> implements $VoiceSampleEventCopyWith<$Res> {
  factory _$VoiceSample$LanguageChangedEventCopyWith(_VoiceSample$LanguageChangedEvent value, $Res Function(_VoiceSample$LanguageChangedEvent) _then) = __$VoiceSample$LanguageChangedEventCopyWithImpl;
@useResult
$Res call({
 bool russian
});




}
/// @nodoc
class __$VoiceSample$LanguageChangedEventCopyWithImpl<$Res>
    implements _$VoiceSample$LanguageChangedEventCopyWith<$Res> {
  __$VoiceSample$LanguageChangedEventCopyWithImpl(this._self, this._then);

  final _VoiceSample$LanguageChangedEvent _self;
  final $Res Function(_VoiceSample$LanguageChangedEvent) _then;

/// Create a copy of VoiceSampleEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? russian = null,}) {
  return _then(_VoiceSample$LanguageChangedEvent(
russian: null == russian ? _self.russian : russian // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _VoiceSample$EndedEvent implements VoiceSampleEvent {
  const _VoiceSample$EndedEvent(this.sample);
  

 final  int sample;

/// Create a copy of VoiceSampleEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceSample$EndedEventCopyWith<_VoiceSample$EndedEvent> get copyWith => __$VoiceSample$EndedEventCopyWithImpl<_VoiceSample$EndedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceSample$EndedEvent&&(identical(other.sample, sample) || other.sample == sample));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sample);
}

@override
String toString() {
    return 'VoiceSampleEvent.ended(sample: $sample)';
}


}

/// @nodoc
abstract mixin class _$VoiceSample$EndedEventCopyWith<$Res> implements $VoiceSampleEventCopyWith<$Res> {
  factory _$VoiceSample$EndedEventCopyWith(_VoiceSample$EndedEvent value, $Res Function(_VoiceSample$EndedEvent) _then) = __$VoiceSample$EndedEventCopyWithImpl;
@useResult
$Res call({
 int sample
});




}
/// @nodoc
class __$VoiceSample$EndedEventCopyWithImpl<$Res>
    implements _$VoiceSample$EndedEventCopyWith<$Res> {
  __$VoiceSample$EndedEventCopyWithImpl(this._self, this._then);

  final _VoiceSample$EndedEvent _self;
  final $Res Function(_VoiceSample$EndedEvent) _then;

/// Create a copy of VoiceSampleEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sample = null,}) {
  return _then(_VoiceSample$EndedEvent(
null == sample ? _self.sample : sample // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _VoiceSample$FailedEvent implements VoiceSampleEvent {
  const _VoiceSample$FailedEvent(this.sample, this.error, this.stackTrace);
  

 final  int sample;
 final  Object error;
 final  StackTrace stackTrace;

/// Create a copy of VoiceSampleEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceSample$FailedEventCopyWith<_VoiceSample$FailedEvent> get copyWith => __$VoiceSample$FailedEventCopyWithImpl<_VoiceSample$FailedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceSample$FailedEvent&&(identical(other.sample, sample) || other.sample == sample)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.stackTrace, stackTrace) || other.stackTrace == stackTrace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sample,const DeepCollectionEquality().hash(error),stackTrace);
}

@override
String toString() {
    return 'VoiceSampleEvent.failed(sample: $sample, error: $error, stackTrace: $stackTrace)';
}


}

/// @nodoc
abstract mixin class _$VoiceSample$FailedEventCopyWith<$Res> implements $VoiceSampleEventCopyWith<$Res> {
  factory _$VoiceSample$FailedEventCopyWith(_VoiceSample$FailedEvent value, $Res Function(_VoiceSample$FailedEvent) _then) = __$VoiceSample$FailedEventCopyWithImpl;
@useResult
$Res call({
 int sample, Object error, StackTrace stackTrace
});




}
/// @nodoc
class __$VoiceSample$FailedEventCopyWithImpl<$Res>
    implements _$VoiceSample$FailedEventCopyWith<$Res> {
  __$VoiceSample$FailedEventCopyWithImpl(this._self, this._then);

  final _VoiceSample$FailedEvent _self;
  final $Res Function(_VoiceSample$FailedEvent) _then;

/// Create a copy of VoiceSampleEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sample = null,Object? error = null,Object? stackTrace = null,}) {
  return _then(_VoiceSample$FailedEvent(
null == sample ? _self.sample : sample // ignore: cast_nullable_to_non_nullable
as int,null == error ? _self.error : error ,null == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace,
  ));
}


}

/// @nodoc
mixin _$VoiceSamples {

/// The voice that is heard, `null` in silence.
 int? get playing;/// Whether the samples are in Russian; otherwise they are in English.
 bool get russian;
/// Create a copy of VoiceSamples
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceSamplesCopyWith<VoiceSamples> get copyWith => _$VoiceSamplesCopyWithImpl<VoiceSamples>(this as VoiceSamples, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VoiceSamples;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceSamples&&(identical(other.playing, _this.playing) || other.playing == _this.playing)&&(identical(other.russian, _this.russian) || other.russian == _this.russian));
}


@override
int get hashCode {
  final _this = this as VoiceSamples;
  return Object.hash(runtimeType,_this.playing,_this.russian);
}

@override
String toString() {
  final _this = this as VoiceSamples;
  return 'VoiceSamples(playing: ${_this.playing}, russian: ${_this.russian})';
}


}

/// @nodoc
abstract mixin class $VoiceSamplesCopyWith<$Res>  {
  factory $VoiceSamplesCopyWith(VoiceSamples value, $Res Function(VoiceSamples) _then) = _$VoiceSamplesCopyWithImpl;
@useResult
$Res call({
 int? playing, bool russian
});




}
/// @nodoc
class _$VoiceSamplesCopyWithImpl<$Res>
    implements $VoiceSamplesCopyWith<$Res> {
  _$VoiceSamplesCopyWithImpl(this._self, this._then);

  final VoiceSamples _self;
  final $Res Function(VoiceSamples) _then;

/// Create a copy of VoiceSamples
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? playing = freezed,Object? russian = null,}) {
  return _then(VoiceSamples(
playing: freezed == playing ? _self.playing : playing // ignore: cast_nullable_to_non_nullable
as int?,russian: null == russian ? _self.russian : russian // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [VoiceSamples].
extension VoiceSamplesPatterns on VoiceSamples {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VoiceSamples value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoiceSamples() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VoiceSamples value)  $default,){
final _that = this;
switch (_that) {
case _VoiceSamples():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VoiceSamples value)?  $default,){
final _that = this;
switch (_that) {
case _VoiceSamples() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? playing,  bool russian)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoiceSamples() when $default != null:
return $default(_that.playing,_that.russian);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? playing,  bool russian)  $default,) {final _that = this;
switch (_that) {
case _VoiceSamples():
return $default(_that.playing,_that.russian);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? playing,  bool russian)?  $default,) {final _that = this;
switch (_that) {
case _VoiceSamples() when $default != null:
return $default(_that.playing,_that.russian);case _:
  return null;

}
}

}

/// @nodoc


class _VoiceSamples implements VoiceSamples {
  const _VoiceSamples({required this.playing, required this.russian});
  

/// The voice that is heard, `null` in silence.
@override final  int? playing;
/// Whether the samples are in Russian; otherwise they are in English.
@override final  bool russian;

/// Create a copy of VoiceSamples
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceSamplesCopyWith<_VoiceSamples> get copyWith => __$VoiceSamplesCopyWithImpl<_VoiceSamples>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceSamples&&(identical(other.playing, playing) || other.playing == playing)&&(identical(other.russian, russian) || other.russian == russian));
}


@override
int get hashCode {
    return Object.hash(runtimeType,playing,russian);
}

@override
String toString() {
    return 'VoiceSamples(playing: $playing, russian: $russian)';
}


}

/// @nodoc
abstract mixin class _$VoiceSamplesCopyWith<$Res> implements $VoiceSamplesCopyWith<$Res> {
  factory _$VoiceSamplesCopyWith(_VoiceSamples value, $Res Function(_VoiceSamples) _then) = __$VoiceSamplesCopyWithImpl;
@override @useResult
$Res call({
 int? playing, bool russian
});




}
/// @nodoc
class __$VoiceSamplesCopyWithImpl<$Res>
    implements _$VoiceSamplesCopyWith<$Res> {
  __$VoiceSamplesCopyWithImpl(this._self, this._then);

  final _VoiceSamples _self;
  final $Res Function(_VoiceSamples) _then;

/// Create a copy of VoiceSamples
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? playing = freezed,Object? russian = null,}) {
  return _then(_VoiceSamples(
playing: freezed == playing ? _self.playing : playing // ignore: cast_nullable_to_non_nullable
as int?,russian: null == russian ? _self.russian : russian // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$VoiceSampleState {

 VoiceSamples get data;
/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceSampleStateCopyWith<VoiceSampleState> get copyWith => _$VoiceSampleStateCopyWithImpl<VoiceSampleState>(this as VoiceSampleState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VoiceSampleState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceSampleState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as VoiceSampleState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as VoiceSampleState;
  return 'VoiceSampleState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $VoiceSampleStateCopyWith<$Res>  {
  factory $VoiceSampleStateCopyWith(VoiceSampleState value, $Res Function(VoiceSampleState) _then) = _$VoiceSampleStateCopyWithImpl;
@useResult
$Res call({
 VoiceSamples data
});


$VoiceSamplesCopyWith<$Res> get data;

}
/// @nodoc
class _$VoiceSampleStateCopyWithImpl<$Res>
    implements $VoiceSampleStateCopyWith<$Res> {
  _$VoiceSampleStateCopyWithImpl(this._self, this._then);

  final VoiceSampleState _self;
  final $Res Function(VoiceSampleState) _then;

/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(_self.copyWith(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as VoiceSamples,
  ));
}
/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoiceSamplesCopyWith<$Res> get data {
  
  return $VoiceSamplesCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [VoiceSampleState].
extension VoiceSampleStatePatterns on VoiceSampleState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( VoiceSample$IdleState value)?  idle,TResult Function( VoiceSample$ProcessingState value)?  processing,TResult Function( VoiceSample$SuccessfulState value)?  successful,TResult Function( VoiceSample$ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case VoiceSample$IdleState() when idle != null:
return idle(_that);case VoiceSample$ProcessingState() when processing != null:
return processing(_that);case VoiceSample$SuccessfulState() when successful != null:
return successful(_that);case VoiceSample$ErrorState() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( VoiceSample$IdleState value)  idle,required TResult Function( VoiceSample$ProcessingState value)  processing,required TResult Function( VoiceSample$SuccessfulState value)  successful,required TResult Function( VoiceSample$ErrorState value)  error,}){
final _that = this;
switch (_that) {
case VoiceSample$IdleState():
return idle(_that);case VoiceSample$ProcessingState():
return processing(_that);case VoiceSample$SuccessfulState():
return successful(_that);case VoiceSample$ErrorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( VoiceSample$IdleState value)?  idle,TResult? Function( VoiceSample$ProcessingState value)?  processing,TResult? Function( VoiceSample$SuccessfulState value)?  successful,TResult? Function( VoiceSample$ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case VoiceSample$IdleState() when idle != null:
return idle(_that);case VoiceSample$ProcessingState() when processing != null:
return processing(_that);case VoiceSample$SuccessfulState() when successful != null:
return successful(_that);case VoiceSample$ErrorState() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( VoiceSamples data)?  idle,TResult Function( VoiceSamples data)?  processing,TResult Function( VoiceSamples data)?  successful,TResult Function( VoiceSamples data,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case VoiceSample$IdleState() when idle != null:
return idle(_that.data);case VoiceSample$ProcessingState() when processing != null:
return processing(_that.data);case VoiceSample$SuccessfulState() when successful != null:
return successful(_that.data);case VoiceSample$ErrorState() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( VoiceSamples data)  idle,required TResult Function( VoiceSamples data)  processing,required TResult Function( VoiceSamples data)  successful,required TResult Function( VoiceSamples data,  Object error)  error,}) {final _that = this;
switch (_that) {
case VoiceSample$IdleState():
return idle(_that.data);case VoiceSample$ProcessingState():
return processing(_that.data);case VoiceSample$SuccessfulState():
return successful(_that.data);case VoiceSample$ErrorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( VoiceSamples data)?  idle,TResult? Function( VoiceSamples data)?  processing,TResult? Function( VoiceSamples data)?  successful,TResult? Function( VoiceSamples data,  Object error)?  error,}) {final _that = this;
switch (_that) {
case VoiceSample$IdleState() when idle != null:
return idle(_that.data);case VoiceSample$ProcessingState() when processing != null:
return processing(_that.data);case VoiceSample$SuccessfulState() when successful != null:
return successful(_that.data);case VoiceSample$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class VoiceSample$IdleState implements VoiceSampleState {
  const VoiceSample$IdleState({required this.data});
  

@override final  VoiceSamples data;

/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceSample$IdleStateCopyWith<VoiceSample$IdleState> get copyWith => _$VoiceSample$IdleStateCopyWithImpl<VoiceSample$IdleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceSample$IdleState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'VoiceSampleState.idle(data: $data)';
}


}

/// @nodoc
abstract mixin class $VoiceSample$IdleStateCopyWith<$Res> implements $VoiceSampleStateCopyWith<$Res> {
  factory $VoiceSample$IdleStateCopyWith(VoiceSample$IdleState value, $Res Function(VoiceSample$IdleState) _then) = _$VoiceSample$IdleStateCopyWithImpl;
@override @useResult
$Res call({
 VoiceSamples data
});


@override $VoiceSamplesCopyWith<$Res> get data;

}
/// @nodoc
class _$VoiceSample$IdleStateCopyWithImpl<$Res>
    implements $VoiceSample$IdleStateCopyWith<$Res> {
  _$VoiceSample$IdleStateCopyWithImpl(this._self, this._then);

  final VoiceSample$IdleState _self;
  final $Res Function(VoiceSample$IdleState) _then;

/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(VoiceSample$IdleState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as VoiceSamples,
  ));
}

/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoiceSamplesCopyWith<$Res> get data {
  
  return $VoiceSamplesCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class VoiceSample$ProcessingState implements VoiceSampleState {
  const VoiceSample$ProcessingState({required this.data});
  

@override final  VoiceSamples data;

/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceSample$ProcessingStateCopyWith<VoiceSample$ProcessingState> get copyWith => _$VoiceSample$ProcessingStateCopyWithImpl<VoiceSample$ProcessingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceSample$ProcessingState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'VoiceSampleState.processing(data: $data)';
}


}

/// @nodoc
abstract mixin class $VoiceSample$ProcessingStateCopyWith<$Res> implements $VoiceSampleStateCopyWith<$Res> {
  factory $VoiceSample$ProcessingStateCopyWith(VoiceSample$ProcessingState value, $Res Function(VoiceSample$ProcessingState) _then) = _$VoiceSample$ProcessingStateCopyWithImpl;
@override @useResult
$Res call({
 VoiceSamples data
});


@override $VoiceSamplesCopyWith<$Res> get data;

}
/// @nodoc
class _$VoiceSample$ProcessingStateCopyWithImpl<$Res>
    implements $VoiceSample$ProcessingStateCopyWith<$Res> {
  _$VoiceSample$ProcessingStateCopyWithImpl(this._self, this._then);

  final VoiceSample$ProcessingState _self;
  final $Res Function(VoiceSample$ProcessingState) _then;

/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(VoiceSample$ProcessingState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as VoiceSamples,
  ));
}

/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoiceSamplesCopyWith<$Res> get data {
  
  return $VoiceSamplesCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class VoiceSample$SuccessfulState implements VoiceSampleState {
  const VoiceSample$SuccessfulState({required this.data});
  

@override final  VoiceSamples data;

/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceSample$SuccessfulStateCopyWith<VoiceSample$SuccessfulState> get copyWith => _$VoiceSample$SuccessfulStateCopyWithImpl<VoiceSample$SuccessfulState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceSample$SuccessfulState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'VoiceSampleState.successful(data: $data)';
}


}

/// @nodoc
abstract mixin class $VoiceSample$SuccessfulStateCopyWith<$Res> implements $VoiceSampleStateCopyWith<$Res> {
  factory $VoiceSample$SuccessfulStateCopyWith(VoiceSample$SuccessfulState value, $Res Function(VoiceSample$SuccessfulState) _then) = _$VoiceSample$SuccessfulStateCopyWithImpl;
@override @useResult
$Res call({
 VoiceSamples data
});


@override $VoiceSamplesCopyWith<$Res> get data;

}
/// @nodoc
class _$VoiceSample$SuccessfulStateCopyWithImpl<$Res>
    implements $VoiceSample$SuccessfulStateCopyWith<$Res> {
  _$VoiceSample$SuccessfulStateCopyWithImpl(this._self, this._then);

  final VoiceSample$SuccessfulState _self;
  final $Res Function(VoiceSample$SuccessfulState) _then;

/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(VoiceSample$SuccessfulState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as VoiceSamples,
  ));
}

/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoiceSamplesCopyWith<$Res> get data {
  
  return $VoiceSamplesCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class VoiceSample$ErrorState implements VoiceSampleState {
  const VoiceSample$ErrorState({required this.data, required this.error});
  

@override final  VoiceSamples data;
 final  Object error;

/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceSample$ErrorStateCopyWith<VoiceSample$ErrorState> get copyWith => _$VoiceSample$ErrorStateCopyWithImpl<VoiceSample$ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceSample$ErrorState&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'VoiceSampleState.error(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class $VoiceSample$ErrorStateCopyWith<$Res> implements $VoiceSampleStateCopyWith<$Res> {
  factory $VoiceSample$ErrorStateCopyWith(VoiceSample$ErrorState value, $Res Function(VoiceSample$ErrorState) _then) = _$VoiceSample$ErrorStateCopyWithImpl;
@override @useResult
$Res call({
 VoiceSamples data, Object error
});


@override $VoiceSamplesCopyWith<$Res> get data;

}
/// @nodoc
class _$VoiceSample$ErrorStateCopyWithImpl<$Res>
    implements $VoiceSample$ErrorStateCopyWith<$Res> {
  _$VoiceSample$ErrorStateCopyWithImpl(this._self, this._then);

  final VoiceSample$ErrorState _self;
  final $Res Function(VoiceSample$ErrorState) _then;

/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? error = null,}) {
  return _then(VoiceSample$ErrorState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as VoiceSamples,error: null == error ? _self.error : error ,
  ));
}

/// Create a copy of VoiceSampleState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoiceSamplesCopyWith<$Res> get data {
  
  return $VoiceSamplesCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
