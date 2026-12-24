// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'settings_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SettingsEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SettingsEvent()';
}


}

/// @nodoc
class $SettingsEventCopyWith<$Res>  {
$SettingsEventCopyWith(SettingsEvent _, $Res Function(SettingsEvent) __);
}


/// Adds pattern-matching-related methods to [SettingsEvent].
extension SettingsEventPatterns on SettingsEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Settings$ThemeChangedEvent value)?  themeChanged,TResult Function( _Settings$ReadingSizeChangedEvent value)?  readingSizeChanged,TResult Function( _Settings$SpeedChangedEvent value)?  speedChanged,TResult Function( _Settings$DefaultVoiceChangedEvent value)?  defaultVoiceChanged,TResult Function( _Settings$VoiceChosenEvent value)?  voiceChosen,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Settings$ThemeChangedEvent() when themeChanged != null:
return themeChanged(_that);case _Settings$ReadingSizeChangedEvent() when readingSizeChanged != null:
return readingSizeChanged(_that);case _Settings$SpeedChangedEvent() when speedChanged != null:
return speedChanged(_that);case _Settings$DefaultVoiceChangedEvent() when defaultVoiceChanged != null:
return defaultVoiceChanged(_that);case _Settings$VoiceChosenEvent() when voiceChosen != null:
return voiceChosen(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Settings$ThemeChangedEvent value)  themeChanged,required TResult Function( _Settings$ReadingSizeChangedEvent value)  readingSizeChanged,required TResult Function( _Settings$SpeedChangedEvent value)  speedChanged,required TResult Function( _Settings$DefaultVoiceChangedEvent value)  defaultVoiceChanged,required TResult Function( _Settings$VoiceChosenEvent value)  voiceChosen,}){
final _that = this;
switch (_that) {
case _Settings$ThemeChangedEvent():
return themeChanged(_that);case _Settings$ReadingSizeChangedEvent():
return readingSizeChanged(_that);case _Settings$SpeedChangedEvent():
return speedChanged(_that);case _Settings$DefaultVoiceChangedEvent():
return defaultVoiceChanged(_that);case _Settings$VoiceChosenEvent():
return voiceChosen(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Settings$ThemeChangedEvent value)?  themeChanged,TResult? Function( _Settings$ReadingSizeChangedEvent value)?  readingSizeChanged,TResult? Function( _Settings$SpeedChangedEvent value)?  speedChanged,TResult? Function( _Settings$DefaultVoiceChangedEvent value)?  defaultVoiceChanged,TResult? Function( _Settings$VoiceChosenEvent value)?  voiceChosen,}){
final _that = this;
switch (_that) {
case _Settings$ThemeChangedEvent() when themeChanged != null:
return themeChanged(_that);case _Settings$ReadingSizeChangedEvent() when readingSizeChanged != null:
return readingSizeChanged(_that);case _Settings$SpeedChangedEvent() when speedChanged != null:
return speedChanged(_that);case _Settings$DefaultVoiceChangedEvent() when defaultVoiceChanged != null:
return defaultVoiceChanged(_that);case _Settings$VoiceChosenEvent() when voiceChosen != null:
return voiceChosen(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( ThemeChoice theme)?  themeChanged,TResult Function( int readingSize)?  readingSizeChanged,TResult Function( double speed)?  speedChanged,TResult Function( int voice)?  defaultVoiceChanged,TResult Function()?  voiceChosen,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Settings$ThemeChangedEvent() when themeChanged != null:
return themeChanged(_that.theme);case _Settings$ReadingSizeChangedEvent() when readingSizeChanged != null:
return readingSizeChanged(_that.readingSize);case _Settings$SpeedChangedEvent() when speedChanged != null:
return speedChanged(_that.speed);case _Settings$DefaultVoiceChangedEvent() when defaultVoiceChanged != null:
return defaultVoiceChanged(_that.voice);case _Settings$VoiceChosenEvent() when voiceChosen != null:
return voiceChosen();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( ThemeChoice theme)  themeChanged,required TResult Function( int readingSize)  readingSizeChanged,required TResult Function( double speed)  speedChanged,required TResult Function( int voice)  defaultVoiceChanged,required TResult Function()  voiceChosen,}) {final _that = this;
switch (_that) {
case _Settings$ThemeChangedEvent():
return themeChanged(_that.theme);case _Settings$ReadingSizeChangedEvent():
return readingSizeChanged(_that.readingSize);case _Settings$SpeedChangedEvent():
return speedChanged(_that.speed);case _Settings$DefaultVoiceChangedEvent():
return defaultVoiceChanged(_that.voice);case _Settings$VoiceChosenEvent():
return voiceChosen();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( ThemeChoice theme)?  themeChanged,TResult? Function( int readingSize)?  readingSizeChanged,TResult? Function( double speed)?  speedChanged,TResult? Function( int voice)?  defaultVoiceChanged,TResult? Function()?  voiceChosen,}) {final _that = this;
switch (_that) {
case _Settings$ThemeChangedEvent() when themeChanged != null:
return themeChanged(_that.theme);case _Settings$ReadingSizeChangedEvent() when readingSizeChanged != null:
return readingSizeChanged(_that.readingSize);case _Settings$SpeedChangedEvent() when speedChanged != null:
return speedChanged(_that.speed);case _Settings$DefaultVoiceChangedEvent() when defaultVoiceChanged != null:
return defaultVoiceChanged(_that.voice);case _Settings$VoiceChosenEvent() when voiceChosen != null:
return voiceChosen();case _:
  return null;

}
}

}

/// @nodoc


class _Settings$ThemeChangedEvent implements SettingsEvent {
  const _Settings$ThemeChangedEvent(this.theme);
  

 final  ThemeChoice theme;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Settings$ThemeChangedEventCopyWith<_Settings$ThemeChangedEvent> get copyWith => __$Settings$ThemeChangedEventCopyWithImpl<_Settings$ThemeChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Settings$ThemeChangedEvent&&(identical(other.theme, theme) || other.theme == theme));
}


@override
int get hashCode {
    return Object.hash(runtimeType,theme);
}

@override
String toString() {
    return 'SettingsEvent.themeChanged(theme: $theme)';
}


}

/// @nodoc
abstract mixin class _$Settings$ThemeChangedEventCopyWith<$Res> implements $SettingsEventCopyWith<$Res> {
  factory _$Settings$ThemeChangedEventCopyWith(_Settings$ThemeChangedEvent value, $Res Function(_Settings$ThemeChangedEvent) _then) = __$Settings$ThemeChangedEventCopyWithImpl;
@useResult
$Res call({
 ThemeChoice theme
});




}
/// @nodoc
class __$Settings$ThemeChangedEventCopyWithImpl<$Res>
    implements _$Settings$ThemeChangedEventCopyWith<$Res> {
  __$Settings$ThemeChangedEventCopyWithImpl(this._self, this._then);

  final _Settings$ThemeChangedEvent _self;
  final $Res Function(_Settings$ThemeChangedEvent) _then;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? theme = null,}) {
  return _then(_Settings$ThemeChangedEvent(
null == theme ? _self.theme : theme // ignore: cast_nullable_to_non_nullable
as ThemeChoice,
  ));
}


}

/// @nodoc


class _Settings$ReadingSizeChangedEvent implements SettingsEvent {
  const _Settings$ReadingSizeChangedEvent(this.readingSize);
  

 final  int readingSize;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Settings$ReadingSizeChangedEventCopyWith<_Settings$ReadingSizeChangedEvent> get copyWith => __$Settings$ReadingSizeChangedEventCopyWithImpl<_Settings$ReadingSizeChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Settings$ReadingSizeChangedEvent&&(identical(other.readingSize, readingSize) || other.readingSize == readingSize));
}


@override
int get hashCode {
    return Object.hash(runtimeType,readingSize);
}

@override
String toString() {
    return 'SettingsEvent.readingSizeChanged(readingSize: $readingSize)';
}


}

/// @nodoc
abstract mixin class _$Settings$ReadingSizeChangedEventCopyWith<$Res> implements $SettingsEventCopyWith<$Res> {
  factory _$Settings$ReadingSizeChangedEventCopyWith(_Settings$ReadingSizeChangedEvent value, $Res Function(_Settings$ReadingSizeChangedEvent) _then) = __$Settings$ReadingSizeChangedEventCopyWithImpl;
@useResult
$Res call({
 int readingSize
});




}
/// @nodoc
class __$Settings$ReadingSizeChangedEventCopyWithImpl<$Res>
    implements _$Settings$ReadingSizeChangedEventCopyWith<$Res> {
  __$Settings$ReadingSizeChangedEventCopyWithImpl(this._self, this._then);

  final _Settings$ReadingSizeChangedEvent _self;
  final $Res Function(_Settings$ReadingSizeChangedEvent) _then;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? readingSize = null,}) {
  return _then(_Settings$ReadingSizeChangedEvent(
null == readingSize ? _self.readingSize : readingSize // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _Settings$SpeedChangedEvent implements SettingsEvent {
  const _Settings$SpeedChangedEvent(this.speed);
  

 final  double speed;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Settings$SpeedChangedEventCopyWith<_Settings$SpeedChangedEvent> get copyWith => __$Settings$SpeedChangedEventCopyWithImpl<_Settings$SpeedChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Settings$SpeedChangedEvent&&(identical(other.speed, speed) || other.speed == speed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,speed);
}

@override
String toString() {
    return 'SettingsEvent.speedChanged(speed: $speed)';
}


}

/// @nodoc
abstract mixin class _$Settings$SpeedChangedEventCopyWith<$Res> implements $SettingsEventCopyWith<$Res> {
  factory _$Settings$SpeedChangedEventCopyWith(_Settings$SpeedChangedEvent value, $Res Function(_Settings$SpeedChangedEvent) _then) = __$Settings$SpeedChangedEventCopyWithImpl;
@useResult
$Res call({
 double speed
});




}
/// @nodoc
class __$Settings$SpeedChangedEventCopyWithImpl<$Res>
    implements _$Settings$SpeedChangedEventCopyWith<$Res> {
  __$Settings$SpeedChangedEventCopyWithImpl(this._self, this._then);

  final _Settings$SpeedChangedEvent _self;
  final $Res Function(_Settings$SpeedChangedEvent) _then;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? speed = null,}) {
  return _then(_Settings$SpeedChangedEvent(
null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class _Settings$DefaultVoiceChangedEvent implements SettingsEvent {
  const _Settings$DefaultVoiceChangedEvent(this.voice);
  

 final  int voice;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Settings$DefaultVoiceChangedEventCopyWith<_Settings$DefaultVoiceChangedEvent> get copyWith => __$Settings$DefaultVoiceChangedEventCopyWithImpl<_Settings$DefaultVoiceChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Settings$DefaultVoiceChangedEvent&&(identical(other.voice, voice) || other.voice == voice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,voice);
}

@override
String toString() {
    return 'SettingsEvent.defaultVoiceChanged(voice: $voice)';
}


}

/// @nodoc
abstract mixin class _$Settings$DefaultVoiceChangedEventCopyWith<$Res> implements $SettingsEventCopyWith<$Res> {
  factory _$Settings$DefaultVoiceChangedEventCopyWith(_Settings$DefaultVoiceChangedEvent value, $Res Function(_Settings$DefaultVoiceChangedEvent) _then) = __$Settings$DefaultVoiceChangedEventCopyWithImpl;
@useResult
$Res call({
 int voice
});




}
/// @nodoc
class __$Settings$DefaultVoiceChangedEventCopyWithImpl<$Res>
    implements _$Settings$DefaultVoiceChangedEventCopyWith<$Res> {
  __$Settings$DefaultVoiceChangedEventCopyWithImpl(this._self, this._then);

  final _Settings$DefaultVoiceChangedEvent _self;
  final $Res Function(_Settings$DefaultVoiceChangedEvent) _then;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? voice = null,}) {
  return _then(_Settings$DefaultVoiceChangedEvent(
null == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _Settings$VoiceChosenEvent implements SettingsEvent {
  const _Settings$VoiceChosenEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Settings$VoiceChosenEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'SettingsEvent.voiceChosen()';
}


}




/// @nodoc
mixin _$SettingsState {

 AppSettings get data;
/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsStateCopyWith<SettingsState> get copyWith => _$SettingsStateCopyWithImpl<SettingsState>(this as SettingsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SettingsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as SettingsState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as SettingsState;
  return 'SettingsState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $SettingsStateCopyWith<$Res>  {
  factory $SettingsStateCopyWith(SettingsState value, $Res Function(SettingsState) _then) = _$SettingsStateCopyWithImpl;
@useResult
$Res call({
 AppSettings data
});




}
/// @nodoc
class _$SettingsStateCopyWithImpl<$Res>
    implements $SettingsStateCopyWith<$Res> {
  _$SettingsStateCopyWithImpl(this._self, this._then);

  final SettingsState _self;
  final $Res Function(SettingsState) _then;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(_self.copyWith(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as AppSettings,
  ));
}

}


/// Adds pattern-matching-related methods to [SettingsState].
extension SettingsStatePatterns on SettingsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Settings$IdleState value)?  idle,TResult Function( Settings$ProcessingState value)?  processing,TResult Function( Settings$SuccessfulState value)?  successful,TResult Function( Settings$ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Settings$IdleState() when idle != null:
return idle(_that);case Settings$ProcessingState() when processing != null:
return processing(_that);case Settings$SuccessfulState() when successful != null:
return successful(_that);case Settings$ErrorState() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Settings$IdleState value)  idle,required TResult Function( Settings$ProcessingState value)  processing,required TResult Function( Settings$SuccessfulState value)  successful,required TResult Function( Settings$ErrorState value)  error,}){
final _that = this;
switch (_that) {
case Settings$IdleState():
return idle(_that);case Settings$ProcessingState():
return processing(_that);case Settings$SuccessfulState():
return successful(_that);case Settings$ErrorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Settings$IdleState value)?  idle,TResult? Function( Settings$ProcessingState value)?  processing,TResult? Function( Settings$SuccessfulState value)?  successful,TResult? Function( Settings$ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case Settings$IdleState() when idle != null:
return idle(_that);case Settings$ProcessingState() when processing != null:
return processing(_that);case Settings$SuccessfulState() when successful != null:
return successful(_that);case Settings$ErrorState() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( AppSettings data)?  idle,TResult Function( AppSettings data)?  processing,TResult Function( AppSettings data)?  successful,TResult Function( AppSettings data,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Settings$IdleState() when idle != null:
return idle(_that.data);case Settings$ProcessingState() when processing != null:
return processing(_that.data);case Settings$SuccessfulState() when successful != null:
return successful(_that.data);case Settings$ErrorState() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( AppSettings data)  idle,required TResult Function( AppSettings data)  processing,required TResult Function( AppSettings data)  successful,required TResult Function( AppSettings data,  Object error)  error,}) {final _that = this;
switch (_that) {
case Settings$IdleState():
return idle(_that.data);case Settings$ProcessingState():
return processing(_that.data);case Settings$SuccessfulState():
return successful(_that.data);case Settings$ErrorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( AppSettings data)?  idle,TResult? Function( AppSettings data)?  processing,TResult? Function( AppSettings data)?  successful,TResult? Function( AppSettings data,  Object error)?  error,}) {final _that = this;
switch (_that) {
case Settings$IdleState() when idle != null:
return idle(_that.data);case Settings$ProcessingState() when processing != null:
return processing(_that.data);case Settings$SuccessfulState() when successful != null:
return successful(_that.data);case Settings$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class Settings$IdleState extends SettingsState {
  const Settings$IdleState({required this.data}): super._();
  

@override final  AppSettings data;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Settings$IdleStateCopyWith<Settings$IdleState> get copyWith => _$Settings$IdleStateCopyWithImpl<Settings$IdleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Settings$IdleState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'SettingsState.idle(data: $data)';
}


}

/// @nodoc
abstract mixin class $Settings$IdleStateCopyWith<$Res> implements $SettingsStateCopyWith<$Res> {
  factory $Settings$IdleStateCopyWith(Settings$IdleState value, $Res Function(Settings$IdleState) _then) = _$Settings$IdleStateCopyWithImpl;
@override @useResult
$Res call({
 AppSettings data
});




}
/// @nodoc
class _$Settings$IdleStateCopyWithImpl<$Res>
    implements $Settings$IdleStateCopyWith<$Res> {
  _$Settings$IdleStateCopyWithImpl(this._self, this._then);

  final Settings$IdleState _self;
  final $Res Function(Settings$IdleState) _then;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(Settings$IdleState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as AppSettings,
  ));
}


}

/// @nodoc


class Settings$ProcessingState extends SettingsState {
  const Settings$ProcessingState({required this.data}): super._();
  

@override final  AppSettings data;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Settings$ProcessingStateCopyWith<Settings$ProcessingState> get copyWith => _$Settings$ProcessingStateCopyWithImpl<Settings$ProcessingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Settings$ProcessingState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'SettingsState.processing(data: $data)';
}


}

/// @nodoc
abstract mixin class $Settings$ProcessingStateCopyWith<$Res> implements $SettingsStateCopyWith<$Res> {
  factory $Settings$ProcessingStateCopyWith(Settings$ProcessingState value, $Res Function(Settings$ProcessingState) _then) = _$Settings$ProcessingStateCopyWithImpl;
@override @useResult
$Res call({
 AppSettings data
});




}
/// @nodoc
class _$Settings$ProcessingStateCopyWithImpl<$Res>
    implements $Settings$ProcessingStateCopyWith<$Res> {
  _$Settings$ProcessingStateCopyWithImpl(this._self, this._then);

  final Settings$ProcessingState _self;
  final $Res Function(Settings$ProcessingState) _then;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(Settings$ProcessingState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as AppSettings,
  ));
}


}

/// @nodoc


class Settings$SuccessfulState extends SettingsState {
  const Settings$SuccessfulState({required this.data}): super._();
  

@override final  AppSettings data;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Settings$SuccessfulStateCopyWith<Settings$SuccessfulState> get copyWith => _$Settings$SuccessfulStateCopyWithImpl<Settings$SuccessfulState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Settings$SuccessfulState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'SettingsState.successful(data: $data)';
}


}

/// @nodoc
abstract mixin class $Settings$SuccessfulStateCopyWith<$Res> implements $SettingsStateCopyWith<$Res> {
  factory $Settings$SuccessfulStateCopyWith(Settings$SuccessfulState value, $Res Function(Settings$SuccessfulState) _then) = _$Settings$SuccessfulStateCopyWithImpl;
@override @useResult
$Res call({
 AppSettings data
});




}
/// @nodoc
class _$Settings$SuccessfulStateCopyWithImpl<$Res>
    implements $Settings$SuccessfulStateCopyWith<$Res> {
  _$Settings$SuccessfulStateCopyWithImpl(this._self, this._then);

  final Settings$SuccessfulState _self;
  final $Res Function(Settings$SuccessfulState) _then;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(Settings$SuccessfulState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as AppSettings,
  ));
}


}

/// @nodoc


class Settings$ErrorState extends SettingsState {
  const Settings$ErrorState({required this.data, required this.error}): super._();
  

@override final  AppSettings data;
 final  Object error;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Settings$ErrorStateCopyWith<Settings$ErrorState> get copyWith => _$Settings$ErrorStateCopyWithImpl<Settings$ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Settings$ErrorState&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'SettingsState.error(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class $Settings$ErrorStateCopyWith<$Res> implements $SettingsStateCopyWith<$Res> {
  factory $Settings$ErrorStateCopyWith(Settings$ErrorState value, $Res Function(Settings$ErrorState) _then) = _$Settings$ErrorStateCopyWithImpl;
@override @useResult
$Res call({
 AppSettings data, Object error
});




}
/// @nodoc
class _$Settings$ErrorStateCopyWithImpl<$Res>
    implements $Settings$ErrorStateCopyWith<$Res> {
  _$Settings$ErrorStateCopyWithImpl(this._self, this._then);

  final Settings$ErrorState _self;
  final $Res Function(Settings$ErrorState) _then;

/// Create a copy of SettingsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? error = null,}) {
  return _then(Settings$ErrorState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as AppSettings,error: null == error ? _self.error : error ,
  ));
}


}

// dart format on
