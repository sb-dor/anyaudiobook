// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_download_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VoiceDownloadEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceDownloadEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceDownloadEvent()';
}


}

/// @nodoc
class $VoiceDownloadEventCopyWith<$Res>  {
$VoiceDownloadEventCopyWith(VoiceDownloadEvent _, $Res Function(VoiceDownloadEvent) __);
}


/// Adds pattern-matching-related methods to [VoiceDownloadEvent].
extension VoiceDownloadEventPatterns on VoiceDownloadEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _VoiceDownload$CheckEvent value)?  check,TResult Function( _VoiceDownload$StartEvent value)?  start,TResult Function( _VoiceDownload$PauseEvent value)?  pause,TResult Function( _VoiceDownload$LeftEvent value)?  left,TResult Function( _VoiceDownload$ReturnedEvent value)?  returned,TResult Function( _VoiceDownload$RemoveEvent value)?  remove,TResult Function( _VoiceDownload$ProgressedEvent value)?  progressed,TResult Function( _VoiceDownload$FinishedEvent value)?  finished,TResult Function( _VoiceDownload$FailedEvent value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoiceDownload$CheckEvent() when check != null:
return check(_that);case _VoiceDownload$StartEvent() when start != null:
return start(_that);case _VoiceDownload$PauseEvent() when pause != null:
return pause(_that);case _VoiceDownload$LeftEvent() when left != null:
return left(_that);case _VoiceDownload$ReturnedEvent() when returned != null:
return returned(_that);case _VoiceDownload$RemoveEvent() when remove != null:
return remove(_that);case _VoiceDownload$ProgressedEvent() when progressed != null:
return progressed(_that);case _VoiceDownload$FinishedEvent() when finished != null:
return finished(_that);case _VoiceDownload$FailedEvent() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _VoiceDownload$CheckEvent value)  check,required TResult Function( _VoiceDownload$StartEvent value)  start,required TResult Function( _VoiceDownload$PauseEvent value)  pause,required TResult Function( _VoiceDownload$LeftEvent value)  left,required TResult Function( _VoiceDownload$ReturnedEvent value)  returned,required TResult Function( _VoiceDownload$RemoveEvent value)  remove,required TResult Function( _VoiceDownload$ProgressedEvent value)  progressed,required TResult Function( _VoiceDownload$FinishedEvent value)  finished,required TResult Function( _VoiceDownload$FailedEvent value)  failed,}){
final _that = this;
switch (_that) {
case _VoiceDownload$CheckEvent():
return check(_that);case _VoiceDownload$StartEvent():
return start(_that);case _VoiceDownload$PauseEvent():
return pause(_that);case _VoiceDownload$LeftEvent():
return left(_that);case _VoiceDownload$ReturnedEvent():
return returned(_that);case _VoiceDownload$RemoveEvent():
return remove(_that);case _VoiceDownload$ProgressedEvent():
return progressed(_that);case _VoiceDownload$FinishedEvent():
return finished(_that);case _VoiceDownload$FailedEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _VoiceDownload$CheckEvent value)?  check,TResult? Function( _VoiceDownload$StartEvent value)?  start,TResult? Function( _VoiceDownload$PauseEvent value)?  pause,TResult? Function( _VoiceDownload$LeftEvent value)?  left,TResult? Function( _VoiceDownload$ReturnedEvent value)?  returned,TResult? Function( _VoiceDownload$RemoveEvent value)?  remove,TResult? Function( _VoiceDownload$ProgressedEvent value)?  progressed,TResult? Function( _VoiceDownload$FinishedEvent value)?  finished,TResult? Function( _VoiceDownload$FailedEvent value)?  failed,}){
final _that = this;
switch (_that) {
case _VoiceDownload$CheckEvent() when check != null:
return check(_that);case _VoiceDownload$StartEvent() when start != null:
return start(_that);case _VoiceDownload$PauseEvent() when pause != null:
return pause(_that);case _VoiceDownload$LeftEvent() when left != null:
return left(_that);case _VoiceDownload$ReturnedEvent() when returned != null:
return returned(_that);case _VoiceDownload$RemoveEvent() when remove != null:
return remove(_that);case _VoiceDownload$ProgressedEvent() when progressed != null:
return progressed(_that);case _VoiceDownload$FinishedEvent() when finished != null:
return finished(_that);case _VoiceDownload$FailedEvent() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  check,TResult Function()?  start,TResult Function()?  pause,TResult Function()?  left,TResult Function()?  returned,TResult Function()?  remove,TResult Function( int download,  int done)?  progressed,TResult Function( int download)?  finished,TResult Function( int download,  Object error,  StackTrace stackTrace)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoiceDownload$CheckEvent() when check != null:
return check();case _VoiceDownload$StartEvent() when start != null:
return start();case _VoiceDownload$PauseEvent() when pause != null:
return pause();case _VoiceDownload$LeftEvent() when left != null:
return left();case _VoiceDownload$ReturnedEvent() when returned != null:
return returned();case _VoiceDownload$RemoveEvent() when remove != null:
return remove();case _VoiceDownload$ProgressedEvent() when progressed != null:
return progressed(_that.download,_that.done);case _VoiceDownload$FinishedEvent() when finished != null:
return finished(_that.download);case _VoiceDownload$FailedEvent() when failed != null:
return failed(_that.download,_that.error,_that.stackTrace);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  check,required TResult Function()  start,required TResult Function()  pause,required TResult Function()  left,required TResult Function()  returned,required TResult Function()  remove,required TResult Function( int download,  int done)  progressed,required TResult Function( int download)  finished,required TResult Function( int download,  Object error,  StackTrace stackTrace)  failed,}) {final _that = this;
switch (_that) {
case _VoiceDownload$CheckEvent():
return check();case _VoiceDownload$StartEvent():
return start();case _VoiceDownload$PauseEvent():
return pause();case _VoiceDownload$LeftEvent():
return left();case _VoiceDownload$ReturnedEvent():
return returned();case _VoiceDownload$RemoveEvent():
return remove();case _VoiceDownload$ProgressedEvent():
return progressed(_that.download,_that.done);case _VoiceDownload$FinishedEvent():
return finished(_that.download);case _VoiceDownload$FailedEvent():
return failed(_that.download,_that.error,_that.stackTrace);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  check,TResult? Function()?  start,TResult? Function()?  pause,TResult? Function()?  left,TResult? Function()?  returned,TResult? Function()?  remove,TResult? Function( int download,  int done)?  progressed,TResult? Function( int download)?  finished,TResult? Function( int download,  Object error,  StackTrace stackTrace)?  failed,}) {final _that = this;
switch (_that) {
case _VoiceDownload$CheckEvent() when check != null:
return check();case _VoiceDownload$StartEvent() when start != null:
return start();case _VoiceDownload$PauseEvent() when pause != null:
return pause();case _VoiceDownload$LeftEvent() when left != null:
return left();case _VoiceDownload$ReturnedEvent() when returned != null:
return returned();case _VoiceDownload$RemoveEvent() when remove != null:
return remove();case _VoiceDownload$ProgressedEvent() when progressed != null:
return progressed(_that.download,_that.done);case _VoiceDownload$FinishedEvent() when finished != null:
return finished(_that.download);case _VoiceDownload$FailedEvent() when failed != null:
return failed(_that.download,_that.error,_that.stackTrace);case _:
  return null;

}
}

}

/// @nodoc


class _VoiceDownload$CheckEvent implements VoiceDownloadEvent {
  const _VoiceDownload$CheckEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceDownload$CheckEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceDownloadEvent.check()';
}


}




/// @nodoc


class _VoiceDownload$StartEvent implements VoiceDownloadEvent {
  const _VoiceDownload$StartEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceDownload$StartEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceDownloadEvent.start()';
}


}




/// @nodoc


class _VoiceDownload$PauseEvent implements VoiceDownloadEvent {
  const _VoiceDownload$PauseEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceDownload$PauseEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceDownloadEvent.pause()';
}


}




/// @nodoc


class _VoiceDownload$LeftEvent implements VoiceDownloadEvent {
  const _VoiceDownload$LeftEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceDownload$LeftEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceDownloadEvent.left()';
}


}




/// @nodoc


class _VoiceDownload$ReturnedEvent implements VoiceDownloadEvent {
  const _VoiceDownload$ReturnedEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceDownload$ReturnedEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceDownloadEvent.returned()';
}


}




/// @nodoc


class _VoiceDownload$RemoveEvent implements VoiceDownloadEvent {
  const _VoiceDownload$RemoveEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceDownload$RemoveEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceDownloadEvent.remove()';
}


}




/// @nodoc


class _VoiceDownload$ProgressedEvent implements VoiceDownloadEvent {
  const _VoiceDownload$ProgressedEvent(this.download, this.done);
  

 final  int download;
 final  int done;

/// Create a copy of VoiceDownloadEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceDownload$ProgressedEventCopyWith<_VoiceDownload$ProgressedEvent> get copyWith => __$VoiceDownload$ProgressedEventCopyWithImpl<_VoiceDownload$ProgressedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceDownload$ProgressedEvent&&(identical(other.download, download) || other.download == download)&&(identical(other.done, done) || other.done == done));
}


@override
int get hashCode {
    return Object.hash(runtimeType,download,done);
}

@override
String toString() {
    return 'VoiceDownloadEvent.progressed(download: $download, done: $done)';
}


}

/// @nodoc
abstract mixin class _$VoiceDownload$ProgressedEventCopyWith<$Res> implements $VoiceDownloadEventCopyWith<$Res> {
  factory _$VoiceDownload$ProgressedEventCopyWith(_VoiceDownload$ProgressedEvent value, $Res Function(_VoiceDownload$ProgressedEvent) _then) = __$VoiceDownload$ProgressedEventCopyWithImpl;
@useResult
$Res call({
 int download, int done
});




}
/// @nodoc
class __$VoiceDownload$ProgressedEventCopyWithImpl<$Res>
    implements _$VoiceDownload$ProgressedEventCopyWith<$Res> {
  __$VoiceDownload$ProgressedEventCopyWithImpl(this._self, this._then);

  final _VoiceDownload$ProgressedEvent _self;
  final $Res Function(_VoiceDownload$ProgressedEvent) _then;

/// Create a copy of VoiceDownloadEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? download = null,Object? done = null,}) {
  return _then(_VoiceDownload$ProgressedEvent(
null == download ? _self.download : download // ignore: cast_nullable_to_non_nullable
as int,null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _VoiceDownload$FinishedEvent implements VoiceDownloadEvent {
  const _VoiceDownload$FinishedEvent(this.download);
  

 final  int download;

/// Create a copy of VoiceDownloadEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceDownload$FinishedEventCopyWith<_VoiceDownload$FinishedEvent> get copyWith => __$VoiceDownload$FinishedEventCopyWithImpl<_VoiceDownload$FinishedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceDownload$FinishedEvent&&(identical(other.download, download) || other.download == download));
}


@override
int get hashCode {
    return Object.hash(runtimeType,download);
}

@override
String toString() {
    return 'VoiceDownloadEvent.finished(download: $download)';
}


}

/// @nodoc
abstract mixin class _$VoiceDownload$FinishedEventCopyWith<$Res> implements $VoiceDownloadEventCopyWith<$Res> {
  factory _$VoiceDownload$FinishedEventCopyWith(_VoiceDownload$FinishedEvent value, $Res Function(_VoiceDownload$FinishedEvent) _then) = __$VoiceDownload$FinishedEventCopyWithImpl;
@useResult
$Res call({
 int download
});




}
/// @nodoc
class __$VoiceDownload$FinishedEventCopyWithImpl<$Res>
    implements _$VoiceDownload$FinishedEventCopyWith<$Res> {
  __$VoiceDownload$FinishedEventCopyWithImpl(this._self, this._then);

  final _VoiceDownload$FinishedEvent _self;
  final $Res Function(_VoiceDownload$FinishedEvent) _then;

/// Create a copy of VoiceDownloadEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? download = null,}) {
  return _then(_VoiceDownload$FinishedEvent(
null == download ? _self.download : download // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _VoiceDownload$FailedEvent implements VoiceDownloadEvent {
  const _VoiceDownload$FailedEvent(this.download, this.error, this.stackTrace);
  

 final  int download;
 final  Object error;
 final  StackTrace stackTrace;

/// Create a copy of VoiceDownloadEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceDownload$FailedEventCopyWith<_VoiceDownload$FailedEvent> get copyWith => __$VoiceDownload$FailedEventCopyWithImpl<_VoiceDownload$FailedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceDownload$FailedEvent&&(identical(other.download, download) || other.download == download)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.stackTrace, stackTrace) || other.stackTrace == stackTrace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,download,const DeepCollectionEquality().hash(error),stackTrace);
}

@override
String toString() {
    return 'VoiceDownloadEvent.failed(download: $download, error: $error, stackTrace: $stackTrace)';
}


}

/// @nodoc
abstract mixin class _$VoiceDownload$FailedEventCopyWith<$Res> implements $VoiceDownloadEventCopyWith<$Res> {
  factory _$VoiceDownload$FailedEventCopyWith(_VoiceDownload$FailedEvent value, $Res Function(_VoiceDownload$FailedEvent) _then) = __$VoiceDownload$FailedEventCopyWithImpl;
@useResult
$Res call({
 int download, Object error, StackTrace stackTrace
});




}
/// @nodoc
class __$VoiceDownload$FailedEventCopyWithImpl<$Res>
    implements _$VoiceDownload$FailedEventCopyWith<$Res> {
  __$VoiceDownload$FailedEventCopyWithImpl(this._self, this._then);

  final _VoiceDownload$FailedEvent _self;
  final $Res Function(_VoiceDownload$FailedEvent) _then;

/// Create a copy of VoiceDownloadEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? download = null,Object? error = null,Object? stackTrace = null,}) {
  return _then(_VoiceDownload$FailedEvent(
null == download ? _self.download : download // ignore: cast_nullable_to_non_nullable
as int,null == error ? _self.error : error ,null == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace,
  ));
}


}

/// @nodoc
mixin _$VoicesOnDevice {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoicesOnDevice);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoicesOnDevice()';
}


}

/// @nodoc
class $VoicesOnDeviceCopyWith<$Res>  {
$VoicesOnDeviceCopyWith(VoicesOnDevice _, $Res Function(VoicesOnDevice) __);
}


/// Adds pattern-matching-related methods to [VoicesOnDevice].
extension VoicesOnDevicePatterns on VoicesOnDevice {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( VoicesMissing value)?  missing,TResult Function( VoicesDownloading value)?  downloading,TResult Function( VoicesPaused value)?  paused,TResult Function( VoicesReady value)?  ready,TResult Function( VoicesFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case VoicesMissing() when missing != null:
return missing(_that);case VoicesDownloading() when downloading != null:
return downloading(_that);case VoicesPaused() when paused != null:
return paused(_that);case VoicesReady() when ready != null:
return ready(_that);case VoicesFailed() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( VoicesMissing value)  missing,required TResult Function( VoicesDownloading value)  downloading,required TResult Function( VoicesPaused value)  paused,required TResult Function( VoicesReady value)  ready,required TResult Function( VoicesFailed value)  failed,}){
final _that = this;
switch (_that) {
case VoicesMissing():
return missing(_that);case VoicesDownloading():
return downloading(_that);case VoicesPaused():
return paused(_that);case VoicesReady():
return ready(_that);case VoicesFailed():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( VoicesMissing value)?  missing,TResult? Function( VoicesDownloading value)?  downloading,TResult? Function( VoicesPaused value)?  paused,TResult? Function( VoicesReady value)?  ready,TResult? Function( VoicesFailed value)?  failed,}){
final _that = this;
switch (_that) {
case VoicesMissing() when missing != null:
return missing(_that);case VoicesDownloading() when downloading != null:
return downloading(_that);case VoicesPaused() when paused != null:
return paused(_that);case VoicesReady() when ready != null:
return ready(_that);case VoicesFailed() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  missing,TResult Function( int done,  int total)?  downloading,TResult Function( int done,  int total)?  paused,TResult Function( String directory)?  ready,TResult Function( VoiceDownloadProblem problem)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case VoicesMissing() when missing != null:
return missing();case VoicesDownloading() when downloading != null:
return downloading(_that.done,_that.total);case VoicesPaused() when paused != null:
return paused(_that.done,_that.total);case VoicesReady() when ready != null:
return ready(_that.directory);case VoicesFailed() when failed != null:
return failed(_that.problem);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  missing,required TResult Function( int done,  int total)  downloading,required TResult Function( int done,  int total)  paused,required TResult Function( String directory)  ready,required TResult Function( VoiceDownloadProblem problem)  failed,}) {final _that = this;
switch (_that) {
case VoicesMissing():
return missing();case VoicesDownloading():
return downloading(_that.done,_that.total);case VoicesPaused():
return paused(_that.done,_that.total);case VoicesReady():
return ready(_that.directory);case VoicesFailed():
return failed(_that.problem);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  missing,TResult? Function( int done,  int total)?  downloading,TResult? Function( int done,  int total)?  paused,TResult? Function( String directory)?  ready,TResult? Function( VoiceDownloadProblem problem)?  failed,}) {final _that = this;
switch (_that) {
case VoicesMissing() when missing != null:
return missing();case VoicesDownloading() when downloading != null:
return downloading(_that.done,_that.total);case VoicesPaused() when paused != null:
return paused(_that.done,_that.total);case VoicesReady() when ready != null:
return ready(_that.directory);case VoicesFailed() when failed != null:
return failed(_that.problem);case _:
  return null;

}
}

}

/// @nodoc


class VoicesMissing implements VoicesOnDevice {
  const VoicesMissing();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoicesMissing);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoicesOnDevice.missing()';
}


}




/// @nodoc


class VoicesDownloading implements VoicesOnDevice {
  const VoicesDownloading({required this.done, required this.total});
  

 final  int done;
 final  int total;

/// Create a copy of VoicesOnDevice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoicesDownloadingCopyWith<VoicesDownloading> get copyWith => _$VoicesDownloadingCopyWithImpl<VoicesDownloading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoicesDownloading&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total));
}


@override
int get hashCode {
    return Object.hash(runtimeType,done,total);
}

@override
String toString() {
    return 'VoicesOnDevice.downloading(done: $done, total: $total)';
}


}

/// @nodoc
abstract mixin class $VoicesDownloadingCopyWith<$Res> implements $VoicesOnDeviceCopyWith<$Res> {
  factory $VoicesDownloadingCopyWith(VoicesDownloading value, $Res Function(VoicesDownloading) _then) = _$VoicesDownloadingCopyWithImpl;
@useResult
$Res call({
 int done, int total
});




}
/// @nodoc
class _$VoicesDownloadingCopyWithImpl<$Res>
    implements $VoicesDownloadingCopyWith<$Res> {
  _$VoicesDownloadingCopyWithImpl(this._self, this._then);

  final VoicesDownloading _self;
  final $Res Function(VoicesDownloading) _then;

/// Create a copy of VoicesOnDevice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? done = null,Object? total = null,}) {
  return _then(VoicesDownloading(
done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class VoicesPaused implements VoicesOnDevice {
  const VoicesPaused({required this.done, required this.total});
  

 final  int done;
 final  int total;

/// Create a copy of VoicesOnDevice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoicesPausedCopyWith<VoicesPaused> get copyWith => _$VoicesPausedCopyWithImpl<VoicesPaused>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoicesPaused&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total));
}


@override
int get hashCode {
    return Object.hash(runtimeType,done,total);
}

@override
String toString() {
    return 'VoicesOnDevice.paused(done: $done, total: $total)';
}


}

/// @nodoc
abstract mixin class $VoicesPausedCopyWith<$Res> implements $VoicesOnDeviceCopyWith<$Res> {
  factory $VoicesPausedCopyWith(VoicesPaused value, $Res Function(VoicesPaused) _then) = _$VoicesPausedCopyWithImpl;
@useResult
$Res call({
 int done, int total
});




}
/// @nodoc
class _$VoicesPausedCopyWithImpl<$Res>
    implements $VoicesPausedCopyWith<$Res> {
  _$VoicesPausedCopyWithImpl(this._self, this._then);

  final VoicesPaused _self;
  final $Res Function(VoicesPaused) _then;

/// Create a copy of VoicesOnDevice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? done = null,Object? total = null,}) {
  return _then(VoicesPaused(
done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class VoicesReady implements VoicesOnDevice {
  const VoicesReady({required this.directory});
  

 final  String directory;

/// Create a copy of VoicesOnDevice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoicesReadyCopyWith<VoicesReady> get copyWith => _$VoicesReadyCopyWithImpl<VoicesReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoicesReady&&(identical(other.directory, directory) || other.directory == directory));
}


@override
int get hashCode {
    return Object.hash(runtimeType,directory);
}

@override
String toString() {
    return 'VoicesOnDevice.ready(directory: $directory)';
}


}

/// @nodoc
abstract mixin class $VoicesReadyCopyWith<$Res> implements $VoicesOnDeviceCopyWith<$Res> {
  factory $VoicesReadyCopyWith(VoicesReady value, $Res Function(VoicesReady) _then) = _$VoicesReadyCopyWithImpl;
@useResult
$Res call({
 String directory
});




}
/// @nodoc
class _$VoicesReadyCopyWithImpl<$Res>
    implements $VoicesReadyCopyWith<$Res> {
  _$VoicesReadyCopyWithImpl(this._self, this._then);

  final VoicesReady _self;
  final $Res Function(VoicesReady) _then;

/// Create a copy of VoicesOnDevice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? directory = null,}) {
  return _then(VoicesReady(
directory: null == directory ? _self.directory : directory // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

/// @nodoc


class VoicesFailed implements VoicesOnDevice {
  const VoicesFailed({required this.problem});
  

 final  VoiceDownloadProblem problem;

/// Create a copy of VoicesOnDevice
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoicesFailedCopyWith<VoicesFailed> get copyWith => _$VoicesFailedCopyWithImpl<VoicesFailed>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoicesFailed&&(identical(other.problem, problem) || other.problem == problem));
}


@override
int get hashCode {
    return Object.hash(runtimeType,problem);
}

@override
String toString() {
    return 'VoicesOnDevice.failed(problem: $problem)';
}


}

/// @nodoc
abstract mixin class $VoicesFailedCopyWith<$Res> implements $VoicesOnDeviceCopyWith<$Res> {
  factory $VoicesFailedCopyWith(VoicesFailed value, $Res Function(VoicesFailed) _then) = _$VoicesFailedCopyWithImpl;
@useResult
$Res call({
 VoiceDownloadProblem problem
});




}
/// @nodoc
class _$VoicesFailedCopyWithImpl<$Res>
    implements $VoicesFailedCopyWith<$Res> {
  _$VoicesFailedCopyWithImpl(this._self, this._then);

  final VoicesFailed _self;
  final $Res Function(VoicesFailed) _then;

/// Create a copy of VoicesOnDevice
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? problem = null,}) {
  return _then(VoicesFailed(
problem: null == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as VoiceDownloadProblem,
  ));
}


}

/// @nodoc
mixin _$VoiceDownloadState {

 VoicesOnDevice get data;
/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceDownloadStateCopyWith<VoiceDownloadState> get copyWith => _$VoiceDownloadStateCopyWithImpl<VoiceDownloadState>(this as VoiceDownloadState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VoiceDownloadState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceDownloadState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as VoiceDownloadState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as VoiceDownloadState;
  return 'VoiceDownloadState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $VoiceDownloadStateCopyWith<$Res>  {
  factory $VoiceDownloadStateCopyWith(VoiceDownloadState value, $Res Function(VoiceDownloadState) _then) = _$VoiceDownloadStateCopyWithImpl;
@useResult
$Res call({
 VoicesOnDevice data
});


$VoicesOnDeviceCopyWith<$Res> get data;

}
/// @nodoc
class _$VoiceDownloadStateCopyWithImpl<$Res>
    implements $VoiceDownloadStateCopyWith<$Res> {
  _$VoiceDownloadStateCopyWithImpl(this._self, this._then);

  final VoiceDownloadState _self;
  final $Res Function(VoiceDownloadState) _then;

/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(_self.copyWith(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as VoicesOnDevice,
  ));
}
/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoicesOnDeviceCopyWith<$Res> get data {
  
  return $VoicesOnDeviceCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [VoiceDownloadState].
extension VoiceDownloadStatePatterns on VoiceDownloadState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( VoiceDownload$IdleState value)?  idle,TResult Function( VoiceDownload$ProcessingState value)?  processing,TResult Function( VoiceDownload$SuccessfulState value)?  successful,TResult Function( VoiceDownload$ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case VoiceDownload$IdleState() when idle != null:
return idle(_that);case VoiceDownload$ProcessingState() when processing != null:
return processing(_that);case VoiceDownload$SuccessfulState() when successful != null:
return successful(_that);case VoiceDownload$ErrorState() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( VoiceDownload$IdleState value)  idle,required TResult Function( VoiceDownload$ProcessingState value)  processing,required TResult Function( VoiceDownload$SuccessfulState value)  successful,required TResult Function( VoiceDownload$ErrorState value)  error,}){
final _that = this;
switch (_that) {
case VoiceDownload$IdleState():
return idle(_that);case VoiceDownload$ProcessingState():
return processing(_that);case VoiceDownload$SuccessfulState():
return successful(_that);case VoiceDownload$ErrorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( VoiceDownload$IdleState value)?  idle,TResult? Function( VoiceDownload$ProcessingState value)?  processing,TResult? Function( VoiceDownload$SuccessfulState value)?  successful,TResult? Function( VoiceDownload$ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case VoiceDownload$IdleState() when idle != null:
return idle(_that);case VoiceDownload$ProcessingState() when processing != null:
return processing(_that);case VoiceDownload$SuccessfulState() when successful != null:
return successful(_that);case VoiceDownload$ErrorState() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( VoicesOnDevice data)?  idle,TResult Function( VoicesOnDevice data)?  processing,TResult Function( VoicesOnDevice data)?  successful,TResult Function( VoicesOnDevice data,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case VoiceDownload$IdleState() when idle != null:
return idle(_that.data);case VoiceDownload$ProcessingState() when processing != null:
return processing(_that.data);case VoiceDownload$SuccessfulState() when successful != null:
return successful(_that.data);case VoiceDownload$ErrorState() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( VoicesOnDevice data)  idle,required TResult Function( VoicesOnDevice data)  processing,required TResult Function( VoicesOnDevice data)  successful,required TResult Function( VoicesOnDevice data,  Object error)  error,}) {final _that = this;
switch (_that) {
case VoiceDownload$IdleState():
return idle(_that.data);case VoiceDownload$ProcessingState():
return processing(_that.data);case VoiceDownload$SuccessfulState():
return successful(_that.data);case VoiceDownload$ErrorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( VoicesOnDevice data)?  idle,TResult? Function( VoicesOnDevice data)?  processing,TResult? Function( VoicesOnDevice data)?  successful,TResult? Function( VoicesOnDevice data,  Object error)?  error,}) {final _that = this;
switch (_that) {
case VoiceDownload$IdleState() when idle != null:
return idle(_that.data);case VoiceDownload$ProcessingState() when processing != null:
return processing(_that.data);case VoiceDownload$SuccessfulState() when successful != null:
return successful(_that.data);case VoiceDownload$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class VoiceDownload$IdleState implements VoiceDownloadState {
  const VoiceDownload$IdleState({required this.data});
  

@override final  VoicesOnDevice data;

/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceDownload$IdleStateCopyWith<VoiceDownload$IdleState> get copyWith => _$VoiceDownload$IdleStateCopyWithImpl<VoiceDownload$IdleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceDownload$IdleState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'VoiceDownloadState.idle(data: $data)';
}


}

/// @nodoc
abstract mixin class $VoiceDownload$IdleStateCopyWith<$Res> implements $VoiceDownloadStateCopyWith<$Res> {
  factory $VoiceDownload$IdleStateCopyWith(VoiceDownload$IdleState value, $Res Function(VoiceDownload$IdleState) _then) = _$VoiceDownload$IdleStateCopyWithImpl;
@override @useResult
$Res call({
 VoicesOnDevice data
});


@override $VoicesOnDeviceCopyWith<$Res> get data;

}
/// @nodoc
class _$VoiceDownload$IdleStateCopyWithImpl<$Res>
    implements $VoiceDownload$IdleStateCopyWith<$Res> {
  _$VoiceDownload$IdleStateCopyWithImpl(this._self, this._then);

  final VoiceDownload$IdleState _self;
  final $Res Function(VoiceDownload$IdleState) _then;

/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(VoiceDownload$IdleState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as VoicesOnDevice,
  ));
}

/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoicesOnDeviceCopyWith<$Res> get data {
  
  return $VoicesOnDeviceCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class VoiceDownload$ProcessingState implements VoiceDownloadState {
  const VoiceDownload$ProcessingState({required this.data});
  

@override final  VoicesOnDevice data;

/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceDownload$ProcessingStateCopyWith<VoiceDownload$ProcessingState> get copyWith => _$VoiceDownload$ProcessingStateCopyWithImpl<VoiceDownload$ProcessingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceDownload$ProcessingState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'VoiceDownloadState.processing(data: $data)';
}


}

/// @nodoc
abstract mixin class $VoiceDownload$ProcessingStateCopyWith<$Res> implements $VoiceDownloadStateCopyWith<$Res> {
  factory $VoiceDownload$ProcessingStateCopyWith(VoiceDownload$ProcessingState value, $Res Function(VoiceDownload$ProcessingState) _then) = _$VoiceDownload$ProcessingStateCopyWithImpl;
@override @useResult
$Res call({
 VoicesOnDevice data
});


@override $VoicesOnDeviceCopyWith<$Res> get data;

}
/// @nodoc
class _$VoiceDownload$ProcessingStateCopyWithImpl<$Res>
    implements $VoiceDownload$ProcessingStateCopyWith<$Res> {
  _$VoiceDownload$ProcessingStateCopyWithImpl(this._self, this._then);

  final VoiceDownload$ProcessingState _self;
  final $Res Function(VoiceDownload$ProcessingState) _then;

/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(VoiceDownload$ProcessingState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as VoicesOnDevice,
  ));
}

/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoicesOnDeviceCopyWith<$Res> get data {
  
  return $VoicesOnDeviceCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class VoiceDownload$SuccessfulState implements VoiceDownloadState {
  const VoiceDownload$SuccessfulState({required this.data});
  

@override final  VoicesOnDevice data;

/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceDownload$SuccessfulStateCopyWith<VoiceDownload$SuccessfulState> get copyWith => _$VoiceDownload$SuccessfulStateCopyWithImpl<VoiceDownload$SuccessfulState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceDownload$SuccessfulState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'VoiceDownloadState.successful(data: $data)';
}


}

/// @nodoc
abstract mixin class $VoiceDownload$SuccessfulStateCopyWith<$Res> implements $VoiceDownloadStateCopyWith<$Res> {
  factory $VoiceDownload$SuccessfulStateCopyWith(VoiceDownload$SuccessfulState value, $Res Function(VoiceDownload$SuccessfulState) _then) = _$VoiceDownload$SuccessfulStateCopyWithImpl;
@override @useResult
$Res call({
 VoicesOnDevice data
});


@override $VoicesOnDeviceCopyWith<$Res> get data;

}
/// @nodoc
class _$VoiceDownload$SuccessfulStateCopyWithImpl<$Res>
    implements $VoiceDownload$SuccessfulStateCopyWith<$Res> {
  _$VoiceDownload$SuccessfulStateCopyWithImpl(this._self, this._then);

  final VoiceDownload$SuccessfulState _self;
  final $Res Function(VoiceDownload$SuccessfulState) _then;

/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(VoiceDownload$SuccessfulState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as VoicesOnDevice,
  ));
}

/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoicesOnDeviceCopyWith<$Res> get data {
  
  return $VoicesOnDeviceCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class VoiceDownload$ErrorState implements VoiceDownloadState {
  const VoiceDownload$ErrorState({required this.data, required this.error});
  

@override final  VoicesOnDevice data;
 final  Object error;

/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceDownload$ErrorStateCopyWith<VoiceDownload$ErrorState> get copyWith => _$VoiceDownload$ErrorStateCopyWithImpl<VoiceDownload$ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceDownload$ErrorState&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'VoiceDownloadState.error(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class $VoiceDownload$ErrorStateCopyWith<$Res> implements $VoiceDownloadStateCopyWith<$Res> {
  factory $VoiceDownload$ErrorStateCopyWith(VoiceDownload$ErrorState value, $Res Function(VoiceDownload$ErrorState) _then) = _$VoiceDownload$ErrorStateCopyWithImpl;
@override @useResult
$Res call({
 VoicesOnDevice data, Object error
});


@override $VoicesOnDeviceCopyWith<$Res> get data;

}
/// @nodoc
class _$VoiceDownload$ErrorStateCopyWithImpl<$Res>
    implements $VoiceDownload$ErrorStateCopyWith<$Res> {
  _$VoiceDownload$ErrorStateCopyWithImpl(this._self, this._then);

  final VoiceDownload$ErrorState _self;
  final $Res Function(VoiceDownload$ErrorState) _then;

/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? error = null,}) {
  return _then(VoiceDownload$ErrorState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as VoicesOnDevice,error: null == error ? _self.error : error ,
  ));
}

/// Create a copy of VoiceDownloadState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoicesOnDeviceCopyWith<$Res> get data {
  
  return $VoicesOnDeviceCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
