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

 AppSettings get settings;
/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettingsEventCopyWith<SettingsEvent> get copyWith => _$SettingsEventCopyWithImpl<SettingsEvent>(this as SettingsEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SettingsEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SettingsEvent&&(identical(other.settings, _this.settings) || other.settings == _this.settings));
}


@override
int get hashCode {
  final _this = this as SettingsEvent;
  return Object.hash(runtimeType,_this.settings);
}

@override
String toString() {
  final _this = this as SettingsEvent;
  return 'SettingsEvent(settings: ${_this.settings})';
}


}

/// @nodoc
abstract mixin class $SettingsEventCopyWith<$Res>  {
  factory $SettingsEventCopyWith(SettingsEvent value, $Res Function(SettingsEvent) _then) = _$SettingsEventCopyWithImpl;
@useResult
$Res call({
 AppSettings settings
});




}
/// @nodoc
class _$SettingsEventCopyWithImpl<$Res>
    implements $SettingsEventCopyWith<$Res> {
  _$SettingsEventCopyWithImpl(this._self, this._then);

  final SettingsEvent _self;
  final $Res Function(SettingsEvent) _then;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? settings = null,}) {
  return _then(SettingsEvent.save(
null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as AppSettings,
  ));
}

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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Settings$SaveEvent value)?  save,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Settings$SaveEvent() when save != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Settings$SaveEvent value)  save,}){
final _that = this;
switch (_that) {
case _Settings$SaveEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Settings$SaveEvent value)?  save,}){
final _that = this;
switch (_that) {
case _Settings$SaveEvent() when save != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( AppSettings settings)?  save,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Settings$SaveEvent() when save != null:
return save(_that.settings);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( AppSettings settings)  save,}) {final _that = this;
switch (_that) {
case _Settings$SaveEvent():
return save(_that.settings);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( AppSettings settings)?  save,}) {final _that = this;
switch (_that) {
case _Settings$SaveEvent() when save != null:
return save(_that.settings);case _:
  return null;

}
}

}

/// @nodoc


class _Settings$SaveEvent implements SettingsEvent {
  const _Settings$SaveEvent(this.settings);
  

@override final  AppSettings settings;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Settings$SaveEventCopyWith<_Settings$SaveEvent> get copyWith => __$Settings$SaveEventCopyWithImpl<_Settings$SaveEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Settings$SaveEvent&&(identical(other.settings, settings) || other.settings == settings));
}


@override
int get hashCode {
    return Object.hash(runtimeType,settings);
}

@override
String toString() {
    return 'SettingsEvent.save(settings: $settings)';
}


}

/// @nodoc
abstract mixin class _$Settings$SaveEventCopyWith<$Res> implements $SettingsEventCopyWith<$Res> {
  factory _$Settings$SaveEventCopyWith(_Settings$SaveEvent value, $Res Function(_Settings$SaveEvent) _then) = __$Settings$SaveEventCopyWithImpl;
@override @useResult
$Res call({
 AppSettings settings
});




}
/// @nodoc
class __$Settings$SaveEventCopyWithImpl<$Res>
    implements _$Settings$SaveEventCopyWith<$Res> {
  __$Settings$SaveEventCopyWithImpl(this._self, this._then);

  final _Settings$SaveEvent _self;
  final $Res Function(_Settings$SaveEvent) _then;

/// Create a copy of SettingsEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? settings = null,}) {
  return _then(_Settings$SaveEvent(
null == settings ? _self.settings : settings // ignore: cast_nullable_to_non_nullable
as AppSettings,
  ));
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
