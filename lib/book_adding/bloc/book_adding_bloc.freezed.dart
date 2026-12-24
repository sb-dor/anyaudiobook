// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'book_adding_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BookAddingEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookAddingEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BookAddingEvent()';
}


}

/// @nodoc
class $BookAddingEventCopyWith<$Res>  {
$BookAddingEventCopyWith(BookAddingEvent _, $Res Function(BookAddingEvent) __);
}


/// Adds pattern-matching-related methods to [BookAddingEvent].
extension BookAddingEventPatterns on BookAddingEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _BookAdding$PickEvent value)?  pick,TResult Function( _BookAdding$CancelEvent value)?  cancel,TResult Function( _BookAdding$SaveEvent value)?  save,TResult Function( _BookAdding$CopyingEvent value)?  copying,TResult Function( _BookAdding$PickedEvent value)?  picked,TResult Function( _BookAdding$PickFailedEvent value)?  pickFailed,TResult Function( _BookAdding$ProgressedEvent value)?  progressed,TResult Function( _BookAdding$FailedEvent value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookAdding$PickEvent() when pick != null:
return pick(_that);case _BookAdding$CancelEvent() when cancel != null:
return cancel(_that);case _BookAdding$SaveEvent() when save != null:
return save(_that);case _BookAdding$CopyingEvent() when copying != null:
return copying(_that);case _BookAdding$PickedEvent() when picked != null:
return picked(_that);case _BookAdding$PickFailedEvent() when pickFailed != null:
return pickFailed(_that);case _BookAdding$ProgressedEvent() when progressed != null:
return progressed(_that);case _BookAdding$FailedEvent() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _BookAdding$PickEvent value)  pick,required TResult Function( _BookAdding$CancelEvent value)  cancel,required TResult Function( _BookAdding$SaveEvent value)  save,required TResult Function( _BookAdding$CopyingEvent value)  copying,required TResult Function( _BookAdding$PickedEvent value)  picked,required TResult Function( _BookAdding$PickFailedEvent value)  pickFailed,required TResult Function( _BookAdding$ProgressedEvent value)  progressed,required TResult Function( _BookAdding$FailedEvent value)  failed,}){
final _that = this;
switch (_that) {
case _BookAdding$PickEvent():
return pick(_that);case _BookAdding$CancelEvent():
return cancel(_that);case _BookAdding$SaveEvent():
return save(_that);case _BookAdding$CopyingEvent():
return copying(_that);case _BookAdding$PickedEvent():
return picked(_that);case _BookAdding$PickFailedEvent():
return pickFailed(_that);case _BookAdding$ProgressedEvent():
return progressed(_that);case _BookAdding$FailedEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _BookAdding$PickEvent value)?  pick,TResult? Function( _BookAdding$CancelEvent value)?  cancel,TResult? Function( _BookAdding$SaveEvent value)?  save,TResult? Function( _BookAdding$CopyingEvent value)?  copying,TResult? Function( _BookAdding$PickedEvent value)?  picked,TResult? Function( _BookAdding$PickFailedEvent value)?  pickFailed,TResult? Function( _BookAdding$ProgressedEvent value)?  progressed,TResult? Function( _BookAdding$FailedEvent value)?  failed,}){
final _that = this;
switch (_that) {
case _BookAdding$PickEvent() when pick != null:
return pick(_that);case _BookAdding$CancelEvent() when cancel != null:
return cancel(_that);case _BookAdding$SaveEvent() when save != null:
return save(_that);case _BookAdding$CopyingEvent() when copying != null:
return copying(_that);case _BookAdding$PickedEvent() when picked != null:
return picked(_that);case _BookAdding$PickFailedEvent() when pickFailed != null:
return pickFailed(_that);case _BookAdding$ProgressedEvent() when progressed != null:
return progressed(_that);case _BookAdding$FailedEvent() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  pick,TResult Function()?  cancel,TResult Function( String title,  String? author,  String language,  int? voice)?  save,TResult Function( int reading)?  copying,TResult Function( int reading,  PickedBook? file)?  picked,TResult Function( int reading,  Object error,  StackTrace stackTrace)?  pickFailed,TResult Function( int reading,  BookAddingProgress progress)?  progressed,TResult Function( int reading,  Object error,  StackTrace stackTrace)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookAdding$PickEvent() when pick != null:
return pick();case _BookAdding$CancelEvent() when cancel != null:
return cancel();case _BookAdding$SaveEvent() when save != null:
return save(_that.title,_that.author,_that.language,_that.voice);case _BookAdding$CopyingEvent() when copying != null:
return copying(_that.reading);case _BookAdding$PickedEvent() when picked != null:
return picked(_that.reading,_that.file);case _BookAdding$PickFailedEvent() when pickFailed != null:
return pickFailed(_that.reading,_that.error,_that.stackTrace);case _BookAdding$ProgressedEvent() when progressed != null:
return progressed(_that.reading,_that.progress);case _BookAdding$FailedEvent() when failed != null:
return failed(_that.reading,_that.error,_that.stackTrace);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  pick,required TResult Function()  cancel,required TResult Function( String title,  String? author,  String language,  int? voice)  save,required TResult Function( int reading)  copying,required TResult Function( int reading,  PickedBook? file)  picked,required TResult Function( int reading,  Object error,  StackTrace stackTrace)  pickFailed,required TResult Function( int reading,  BookAddingProgress progress)  progressed,required TResult Function( int reading,  Object error,  StackTrace stackTrace)  failed,}) {final _that = this;
switch (_that) {
case _BookAdding$PickEvent():
return pick();case _BookAdding$CancelEvent():
return cancel();case _BookAdding$SaveEvent():
return save(_that.title,_that.author,_that.language,_that.voice);case _BookAdding$CopyingEvent():
return copying(_that.reading);case _BookAdding$PickedEvent():
return picked(_that.reading,_that.file);case _BookAdding$PickFailedEvent():
return pickFailed(_that.reading,_that.error,_that.stackTrace);case _BookAdding$ProgressedEvent():
return progressed(_that.reading,_that.progress);case _BookAdding$FailedEvent():
return failed(_that.reading,_that.error,_that.stackTrace);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  pick,TResult? Function()?  cancel,TResult? Function( String title,  String? author,  String language,  int? voice)?  save,TResult? Function( int reading)?  copying,TResult? Function( int reading,  PickedBook? file)?  picked,TResult? Function( int reading,  Object error,  StackTrace stackTrace)?  pickFailed,TResult? Function( int reading,  BookAddingProgress progress)?  progressed,TResult? Function( int reading,  Object error,  StackTrace stackTrace)?  failed,}) {final _that = this;
switch (_that) {
case _BookAdding$PickEvent() when pick != null:
return pick();case _BookAdding$CancelEvent() when cancel != null:
return cancel();case _BookAdding$SaveEvent() when save != null:
return save(_that.title,_that.author,_that.language,_that.voice);case _BookAdding$CopyingEvent() when copying != null:
return copying(_that.reading);case _BookAdding$PickedEvent() when picked != null:
return picked(_that.reading,_that.file);case _BookAdding$PickFailedEvent() when pickFailed != null:
return pickFailed(_that.reading,_that.error,_that.stackTrace);case _BookAdding$ProgressedEvent() when progressed != null:
return progressed(_that.reading,_that.progress);case _BookAdding$FailedEvent() when failed != null:
return failed(_that.reading,_that.error,_that.stackTrace);case _:
  return null;

}
}

}

/// @nodoc


class _BookAdding$PickEvent implements BookAddingEvent {
  const _BookAdding$PickEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookAdding$PickEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BookAddingEvent.pick()';
}


}




/// @nodoc


class _BookAdding$CancelEvent implements BookAddingEvent {
  const _BookAdding$CancelEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookAdding$CancelEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BookAddingEvent.cancel()';
}


}




/// @nodoc


class _BookAdding$SaveEvent implements BookAddingEvent {
  const _BookAdding$SaveEvent({required this.title, required this.author, required this.language, required this.voice});
  

 final  String title;
 final  String? author;
 final  String language;
 final  int? voice;

/// Create a copy of BookAddingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookAdding$SaveEventCopyWith<_BookAdding$SaveEvent> get copyWith => __$BookAdding$SaveEventCopyWithImpl<_BookAdding$SaveEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookAdding$SaveEvent&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.language, language) || other.language == language)&&(identical(other.voice, voice) || other.voice == voice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,author,language,voice);
}

@override
String toString() {
    return 'BookAddingEvent.save(title: $title, author: $author, language: $language, voice: $voice)';
}


}

/// @nodoc
abstract mixin class _$BookAdding$SaveEventCopyWith<$Res> implements $BookAddingEventCopyWith<$Res> {
  factory _$BookAdding$SaveEventCopyWith(_BookAdding$SaveEvent value, $Res Function(_BookAdding$SaveEvent) _then) = __$BookAdding$SaveEventCopyWithImpl;
@useResult
$Res call({
 String title, String? author, String language, int? voice
});




}
/// @nodoc
class __$BookAdding$SaveEventCopyWithImpl<$Res>
    implements _$BookAdding$SaveEventCopyWith<$Res> {
  __$BookAdding$SaveEventCopyWithImpl(this._self, this._then);

  final _BookAdding$SaveEvent _self;
  final $Res Function(_BookAdding$SaveEvent) _then;

/// Create a copy of BookAddingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? title = null,Object? author = freezed,Object? language = null,Object? voice = freezed,}) {
  return _then(_BookAdding$SaveEvent(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,voice: freezed == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class _BookAdding$CopyingEvent implements BookAddingEvent {
  const _BookAdding$CopyingEvent(this.reading);
  

 final  int reading;

/// Create a copy of BookAddingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookAdding$CopyingEventCopyWith<_BookAdding$CopyingEvent> get copyWith => __$BookAdding$CopyingEventCopyWithImpl<_BookAdding$CopyingEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookAdding$CopyingEvent&&(identical(other.reading, reading) || other.reading == reading));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reading);
}

@override
String toString() {
    return 'BookAddingEvent.copying(reading: $reading)';
}


}

/// @nodoc
abstract mixin class _$BookAdding$CopyingEventCopyWith<$Res> implements $BookAddingEventCopyWith<$Res> {
  factory _$BookAdding$CopyingEventCopyWith(_BookAdding$CopyingEvent value, $Res Function(_BookAdding$CopyingEvent) _then) = __$BookAdding$CopyingEventCopyWithImpl;
@useResult
$Res call({
 int reading
});




}
/// @nodoc
class __$BookAdding$CopyingEventCopyWithImpl<$Res>
    implements _$BookAdding$CopyingEventCopyWith<$Res> {
  __$BookAdding$CopyingEventCopyWithImpl(this._self, this._then);

  final _BookAdding$CopyingEvent _self;
  final $Res Function(_BookAdding$CopyingEvent) _then;

/// Create a copy of BookAddingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reading = null,}) {
  return _then(_BookAdding$CopyingEvent(
null == reading ? _self.reading : reading // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _BookAdding$PickedEvent implements BookAddingEvent {
  const _BookAdding$PickedEvent(this.reading, this.file);
  

 final  int reading;
 final  PickedBook? file;

/// Create a copy of BookAddingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookAdding$PickedEventCopyWith<_BookAdding$PickedEvent> get copyWith => __$BookAdding$PickedEventCopyWithImpl<_BookAdding$PickedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookAdding$PickedEvent&&(identical(other.reading, reading) || other.reading == reading)&&(identical(other.file, file) || other.file == file));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reading,file);
}

@override
String toString() {
    return 'BookAddingEvent.picked(reading: $reading, file: $file)';
}


}

/// @nodoc
abstract mixin class _$BookAdding$PickedEventCopyWith<$Res> implements $BookAddingEventCopyWith<$Res> {
  factory _$BookAdding$PickedEventCopyWith(_BookAdding$PickedEvent value, $Res Function(_BookAdding$PickedEvent) _then) = __$BookAdding$PickedEventCopyWithImpl;
@useResult
$Res call({
 int reading, PickedBook? file
});




}
/// @nodoc
class __$BookAdding$PickedEventCopyWithImpl<$Res>
    implements _$BookAdding$PickedEventCopyWith<$Res> {
  __$BookAdding$PickedEventCopyWithImpl(this._self, this._then);

  final _BookAdding$PickedEvent _self;
  final $Res Function(_BookAdding$PickedEvent) _then;

/// Create a copy of BookAddingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reading = null,Object? file = freezed,}) {
  return _then(_BookAdding$PickedEvent(
null == reading ? _self.reading : reading // ignore: cast_nullable_to_non_nullable
as int,freezed == file ? _self.file : file // ignore: cast_nullable_to_non_nullable
as PickedBook?,
  ));
}


}

/// @nodoc


class _BookAdding$PickFailedEvent implements BookAddingEvent {
  const _BookAdding$PickFailedEvent(this.reading, this.error, this.stackTrace);
  

 final  int reading;
 final  Object error;
 final  StackTrace stackTrace;

/// Create a copy of BookAddingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookAdding$PickFailedEventCopyWith<_BookAdding$PickFailedEvent> get copyWith => __$BookAdding$PickFailedEventCopyWithImpl<_BookAdding$PickFailedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookAdding$PickFailedEvent&&(identical(other.reading, reading) || other.reading == reading)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.stackTrace, stackTrace) || other.stackTrace == stackTrace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reading,const DeepCollectionEquality().hash(error),stackTrace);
}

@override
String toString() {
    return 'BookAddingEvent.pickFailed(reading: $reading, error: $error, stackTrace: $stackTrace)';
}


}

/// @nodoc
abstract mixin class _$BookAdding$PickFailedEventCopyWith<$Res> implements $BookAddingEventCopyWith<$Res> {
  factory _$BookAdding$PickFailedEventCopyWith(_BookAdding$PickFailedEvent value, $Res Function(_BookAdding$PickFailedEvent) _then) = __$BookAdding$PickFailedEventCopyWithImpl;
@useResult
$Res call({
 int reading, Object error, StackTrace stackTrace
});




}
/// @nodoc
class __$BookAdding$PickFailedEventCopyWithImpl<$Res>
    implements _$BookAdding$PickFailedEventCopyWith<$Res> {
  __$BookAdding$PickFailedEventCopyWithImpl(this._self, this._then);

  final _BookAdding$PickFailedEvent _self;
  final $Res Function(_BookAdding$PickFailedEvent) _then;

/// Create a copy of BookAddingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reading = null,Object? error = null,Object? stackTrace = null,}) {
  return _then(_BookAdding$PickFailedEvent(
null == reading ? _self.reading : reading // ignore: cast_nullable_to_non_nullable
as int,null == error ? _self.error : error ,null == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace,
  ));
}


}

/// @nodoc


class _BookAdding$ProgressedEvent implements BookAddingEvent {
  const _BookAdding$ProgressedEvent(this.reading, this.progress);
  

 final  int reading;
 final  BookAddingProgress progress;

/// Create a copy of BookAddingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookAdding$ProgressedEventCopyWith<_BookAdding$ProgressedEvent> get copyWith => __$BookAdding$ProgressedEventCopyWithImpl<_BookAdding$ProgressedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookAdding$ProgressedEvent&&(identical(other.reading, reading) || other.reading == reading)&&(identical(other.progress, progress) || other.progress == progress));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reading,progress);
}

@override
String toString() {
    return 'BookAddingEvent.progressed(reading: $reading, progress: $progress)';
}


}

/// @nodoc
abstract mixin class _$BookAdding$ProgressedEventCopyWith<$Res> implements $BookAddingEventCopyWith<$Res> {
  factory _$BookAdding$ProgressedEventCopyWith(_BookAdding$ProgressedEvent value, $Res Function(_BookAdding$ProgressedEvent) _then) = __$BookAdding$ProgressedEventCopyWithImpl;
@useResult
$Res call({
 int reading, BookAddingProgress progress
});




}
/// @nodoc
class __$BookAdding$ProgressedEventCopyWithImpl<$Res>
    implements _$BookAdding$ProgressedEventCopyWith<$Res> {
  __$BookAdding$ProgressedEventCopyWithImpl(this._self, this._then);

  final _BookAdding$ProgressedEvent _self;
  final $Res Function(_BookAdding$ProgressedEvent) _then;

/// Create a copy of BookAddingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reading = null,Object? progress = null,}) {
  return _then(_BookAdding$ProgressedEvent(
null == reading ? _self.reading : reading // ignore: cast_nullable_to_non_nullable
as int,null == progress ? _self.progress : progress // ignore: cast_nullable_to_non_nullable
as BookAddingProgress,
  ));
}


}

/// @nodoc


class _BookAdding$FailedEvent implements BookAddingEvent {
  const _BookAdding$FailedEvent(this.reading, this.error, this.stackTrace);
  

 final  int reading;
 final  Object error;
 final  StackTrace stackTrace;

/// Create a copy of BookAddingEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookAdding$FailedEventCopyWith<_BookAdding$FailedEvent> get copyWith => __$BookAdding$FailedEventCopyWithImpl<_BookAdding$FailedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookAdding$FailedEvent&&(identical(other.reading, reading) || other.reading == reading)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.stackTrace, stackTrace) || other.stackTrace == stackTrace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,reading,const DeepCollectionEquality().hash(error),stackTrace);
}

@override
String toString() {
    return 'BookAddingEvent.failed(reading: $reading, error: $error, stackTrace: $stackTrace)';
}


}

/// @nodoc
abstract mixin class _$BookAdding$FailedEventCopyWith<$Res> implements $BookAddingEventCopyWith<$Res> {
  factory _$BookAdding$FailedEventCopyWith(_BookAdding$FailedEvent value, $Res Function(_BookAdding$FailedEvent) _then) = __$BookAdding$FailedEventCopyWithImpl;
@useResult
$Res call({
 int reading, Object error, StackTrace stackTrace
});




}
/// @nodoc
class __$BookAdding$FailedEventCopyWithImpl<$Res>
    implements _$BookAdding$FailedEventCopyWith<$Res> {
  __$BookAdding$FailedEventCopyWithImpl(this._self, this._then);

  final _BookAdding$FailedEvent _self;
  final $Res Function(_BookAdding$FailedEvent) _then;

/// Create a copy of BookAddingEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? reading = null,Object? error = null,Object? stackTrace = null,}) {
  return _then(_BookAdding$FailedEvent(
null == reading ? _self.reading : reading // ignore: cast_nullable_to_non_nullable
as int,null == error ? _self.error : error ,null == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace,
  ));
}


}

/// @nodoc
mixin _$BookAddingData {

/// The name of the chosen file.
 String? get fileName;/// Pages of a PDF read so far.
 int get done;/// The pages of a PDF; `null` when there is no telling how much is left.
 int? get total;/// The book, once read.
 PreparedBook? get book;/// The book in the library: the one saved, or the one that was there.
 int? get addedId;/// Whether the chosen file was in the library already.
 bool get alreadyAdded;/// Whether the copy of the chosen file ended with nothing: there is nothing to show.
 bool get abandoned;/// Why the file could not be read or saved.
 Object? get error;
/// Create a copy of BookAddingData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookAddingDataCopyWith<BookAddingData> get copyWith => _$BookAddingDataCopyWithImpl<BookAddingData>(this as BookAddingData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookAddingData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookAddingData&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.done, _this.done) || other.done == _this.done)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.book, _this.book) || other.book == _this.book)&&(identical(other.addedId, _this.addedId) || other.addedId == _this.addedId)&&(identical(other.alreadyAdded, _this.alreadyAdded) || other.alreadyAdded == _this.alreadyAdded)&&(identical(other.abandoned, _this.abandoned) || other.abandoned == _this.abandoned)&&const DeepCollectionEquality().equals(other.error, _this.error));
}


@override
int get hashCode {
  final _this = this as BookAddingData;
  return Object.hash(runtimeType,_this.fileName,_this.done,_this.total,_this.book,_this.addedId,_this.alreadyAdded,_this.abandoned,const DeepCollectionEquality().hash(_this.error));
}

@override
String toString() {
  final _this = this as BookAddingData;
  return 'BookAddingData(fileName: ${_this.fileName}, done: ${_this.done}, total: ${_this.total}, book: ${_this.book}, addedId: ${_this.addedId}, alreadyAdded: ${_this.alreadyAdded}, abandoned: ${_this.abandoned}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $BookAddingDataCopyWith<$Res>  {
  factory $BookAddingDataCopyWith(BookAddingData value, $Res Function(BookAddingData) _then) = _$BookAddingDataCopyWithImpl;
@useResult
$Res call({
 String? fileName, int done, int? total, PreparedBook? book, int? addedId, bool alreadyAdded, bool abandoned, Object? error
});




}
/// @nodoc
class _$BookAddingDataCopyWithImpl<$Res>
    implements $BookAddingDataCopyWith<$Res> {
  _$BookAddingDataCopyWithImpl(this._self, this._then);

  final BookAddingData _self;
  final $Res Function(BookAddingData) _then;

/// Create a copy of BookAddingData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? fileName = freezed,Object? done = null,Object? total = freezed,Object? book = freezed,Object? addedId = freezed,Object? alreadyAdded = null,Object? abandoned = null,Object? error = freezed,}) {
  return _then(BookAddingData(
fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,book: freezed == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as PreparedBook?,addedId: freezed == addedId ? _self.addedId : addedId // ignore: cast_nullable_to_non_nullable
as int?,alreadyAdded: null == alreadyAdded ? _self.alreadyAdded : alreadyAdded // ignore: cast_nullable_to_non_nullable
as bool,abandoned: null == abandoned ? _self.abandoned : abandoned // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error ,
  ));
}

}


/// Adds pattern-matching-related methods to [BookAddingData].
extension BookAddingDataPatterns on BookAddingData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookAddingData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookAddingData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookAddingData value)  $default,){
final _that = this;
switch (_that) {
case _BookAddingData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookAddingData value)?  $default,){
final _that = this;
switch (_that) {
case _BookAddingData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? fileName,  int done,  int? total,  PreparedBook? book,  int? addedId,  bool alreadyAdded,  bool abandoned,  Object? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookAddingData() when $default != null:
return $default(_that.fileName,_that.done,_that.total,_that.book,_that.addedId,_that.alreadyAdded,_that.abandoned,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? fileName,  int done,  int? total,  PreparedBook? book,  int? addedId,  bool alreadyAdded,  bool abandoned,  Object? error)  $default,) {final _that = this;
switch (_that) {
case _BookAddingData():
return $default(_that.fileName,_that.done,_that.total,_that.book,_that.addedId,_that.alreadyAdded,_that.abandoned,_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? fileName,  int done,  int? total,  PreparedBook? book,  int? addedId,  bool alreadyAdded,  bool abandoned,  Object? error)?  $default,) {final _that = this;
switch (_that) {
case _BookAddingData() when $default != null:
return $default(_that.fileName,_that.done,_that.total,_that.book,_that.addedId,_that.alreadyAdded,_that.abandoned,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _BookAddingData extends BookAddingData {
  const _BookAddingData({this.fileName, this.done = 0, this.total, this.book, this.addedId, this.alreadyAdded = false, this.abandoned = false, this.error}): super._();
  

/// The name of the chosen file.
@override final  String? fileName;
/// Pages of a PDF read so far.
@override@JsonKey() final  int done;
/// The pages of a PDF; `null` when there is no telling how much is left.
@override final  int? total;
/// The book, once read.
@override final  PreparedBook? book;
/// The book in the library: the one saved, or the one that was there.
@override final  int? addedId;
/// Whether the chosen file was in the library already.
@override@JsonKey() final  bool alreadyAdded;
/// Whether the copy of the chosen file ended with nothing: there is nothing to show.
@override@JsonKey() final  bool abandoned;
/// Why the file could not be read or saved.
@override final  Object? error;

/// Create a copy of BookAddingData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookAddingDataCopyWith<_BookAddingData> get copyWith => __$BookAddingDataCopyWithImpl<_BookAddingData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookAddingData&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.done, done) || other.done == done)&&(identical(other.total, total) || other.total == total)&&(identical(other.book, book) || other.book == book)&&(identical(other.addedId, addedId) || other.addedId == addedId)&&(identical(other.alreadyAdded, alreadyAdded) || other.alreadyAdded == alreadyAdded)&&(identical(other.abandoned, abandoned) || other.abandoned == abandoned)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,fileName,done,total,book,addedId,alreadyAdded,abandoned,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'BookAddingData(fileName: $fileName, done: $done, total: $total, book: $book, addedId: $addedId, alreadyAdded: $alreadyAdded, abandoned: $abandoned, error: $error)';
}


}

/// @nodoc
abstract mixin class _$BookAddingDataCopyWith<$Res> implements $BookAddingDataCopyWith<$Res> {
  factory _$BookAddingDataCopyWith(_BookAddingData value, $Res Function(_BookAddingData) _then) = __$BookAddingDataCopyWithImpl;
@override @useResult
$Res call({
 String? fileName, int done, int? total, PreparedBook? book, int? addedId, bool alreadyAdded, bool abandoned, Object? error
});




}
/// @nodoc
class __$BookAddingDataCopyWithImpl<$Res>
    implements _$BookAddingDataCopyWith<$Res> {
  __$BookAddingDataCopyWithImpl(this._self, this._then);

  final _BookAddingData _self;
  final $Res Function(_BookAddingData) _then;

/// Create a copy of BookAddingData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? fileName = freezed,Object? done = null,Object? total = freezed,Object? book = freezed,Object? addedId = freezed,Object? alreadyAdded = null,Object? abandoned = null,Object? error = freezed,}) {
  return _then(_BookAddingData(
fileName: freezed == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String?,done: null == done ? _self.done : done // ignore: cast_nullable_to_non_nullable
as int,total: freezed == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int?,book: freezed == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as PreparedBook?,addedId: freezed == addedId ? _self.addedId : addedId // ignore: cast_nullable_to_non_nullable
as int?,alreadyAdded: null == alreadyAdded ? _self.alreadyAdded : alreadyAdded // ignore: cast_nullable_to_non_nullable
as bool,abandoned: null == abandoned ? _self.abandoned : abandoned // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error ,
  ));
}


}

/// @nodoc
mixin _$BookAddingState {

 BookAddingData get data;
/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookAddingStateCopyWith<BookAddingState> get copyWith => _$BookAddingStateCopyWithImpl<BookAddingState>(this as BookAddingState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookAddingState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookAddingState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as BookAddingState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as BookAddingState;
  return 'BookAddingState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $BookAddingStateCopyWith<$Res>  {
  factory $BookAddingStateCopyWith(BookAddingState value, $Res Function(BookAddingState) _then) = _$BookAddingStateCopyWithImpl;
@useResult
$Res call({
 BookAddingData data
});


$BookAddingDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookAddingStateCopyWithImpl<$Res>
    implements $BookAddingStateCopyWith<$Res> {
  _$BookAddingStateCopyWithImpl(this._self, this._then);

  final BookAddingState _self;
  final $Res Function(BookAddingState) _then;

/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(_self.copyWith(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookAddingData,
  ));
}
/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookAddingDataCopyWith<$Res> get data {
  
  return $BookAddingDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [BookAddingState].
extension BookAddingStatePatterns on BookAddingState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BookAdding$IdleState value)?  idle,TResult Function( BookAdding$ProcessingState value)?  processing,TResult Function( BookAdding$SuccessfulState value)?  successful,TResult Function( BookAdding$ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BookAdding$IdleState() when idle != null:
return idle(_that);case BookAdding$ProcessingState() when processing != null:
return processing(_that);case BookAdding$SuccessfulState() when successful != null:
return successful(_that);case BookAdding$ErrorState() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BookAdding$IdleState value)  idle,required TResult Function( BookAdding$ProcessingState value)  processing,required TResult Function( BookAdding$SuccessfulState value)  successful,required TResult Function( BookAdding$ErrorState value)  error,}){
final _that = this;
switch (_that) {
case BookAdding$IdleState():
return idle(_that);case BookAdding$ProcessingState():
return processing(_that);case BookAdding$SuccessfulState():
return successful(_that);case BookAdding$ErrorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BookAdding$IdleState value)?  idle,TResult? Function( BookAdding$ProcessingState value)?  processing,TResult? Function( BookAdding$SuccessfulState value)?  successful,TResult? Function( BookAdding$ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case BookAdding$IdleState() when idle != null:
return idle(_that);case BookAdding$ProcessingState() when processing != null:
return processing(_that);case BookAdding$SuccessfulState() when successful != null:
return successful(_that);case BookAdding$ErrorState() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( BookAddingData data)?  idle,TResult Function( BookAddingData data)?  processing,TResult Function( BookAddingData data)?  successful,TResult Function( BookAddingData data,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BookAdding$IdleState() when idle != null:
return idle(_that.data);case BookAdding$ProcessingState() when processing != null:
return processing(_that.data);case BookAdding$SuccessfulState() when successful != null:
return successful(_that.data);case BookAdding$ErrorState() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( BookAddingData data)  idle,required TResult Function( BookAddingData data)  processing,required TResult Function( BookAddingData data)  successful,required TResult Function( BookAddingData data,  Object error)  error,}) {final _that = this;
switch (_that) {
case BookAdding$IdleState():
return idle(_that.data);case BookAdding$ProcessingState():
return processing(_that.data);case BookAdding$SuccessfulState():
return successful(_that.data);case BookAdding$ErrorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( BookAddingData data)?  idle,TResult? Function( BookAddingData data)?  processing,TResult? Function( BookAddingData data)?  successful,TResult? Function( BookAddingData data,  Object error)?  error,}) {final _that = this;
switch (_that) {
case BookAdding$IdleState() when idle != null:
return idle(_that.data);case BookAdding$ProcessingState() when processing != null:
return processing(_that.data);case BookAdding$SuccessfulState() when successful != null:
return successful(_that.data);case BookAdding$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class BookAdding$IdleState implements BookAddingState {
  const BookAdding$IdleState({required this.data});
  

@override final  BookAddingData data;

/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookAdding$IdleStateCopyWith<BookAdding$IdleState> get copyWith => _$BookAdding$IdleStateCopyWithImpl<BookAdding$IdleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookAdding$IdleState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'BookAddingState.idle(data: $data)';
}


}

/// @nodoc
abstract mixin class $BookAdding$IdleStateCopyWith<$Res> implements $BookAddingStateCopyWith<$Res> {
  factory $BookAdding$IdleStateCopyWith(BookAdding$IdleState value, $Res Function(BookAdding$IdleState) _then) = _$BookAdding$IdleStateCopyWithImpl;
@override @useResult
$Res call({
 BookAddingData data
});


@override $BookAddingDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookAdding$IdleStateCopyWithImpl<$Res>
    implements $BookAdding$IdleStateCopyWith<$Res> {
  _$BookAdding$IdleStateCopyWithImpl(this._self, this._then);

  final BookAdding$IdleState _self;
  final $Res Function(BookAdding$IdleState) _then;

/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(BookAdding$IdleState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookAddingData,
  ));
}

/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookAddingDataCopyWith<$Res> get data {
  
  return $BookAddingDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class BookAdding$ProcessingState implements BookAddingState {
  const BookAdding$ProcessingState({required this.data});
  

@override final  BookAddingData data;

/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookAdding$ProcessingStateCopyWith<BookAdding$ProcessingState> get copyWith => _$BookAdding$ProcessingStateCopyWithImpl<BookAdding$ProcessingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookAdding$ProcessingState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'BookAddingState.processing(data: $data)';
}


}

/// @nodoc
abstract mixin class $BookAdding$ProcessingStateCopyWith<$Res> implements $BookAddingStateCopyWith<$Res> {
  factory $BookAdding$ProcessingStateCopyWith(BookAdding$ProcessingState value, $Res Function(BookAdding$ProcessingState) _then) = _$BookAdding$ProcessingStateCopyWithImpl;
@override @useResult
$Res call({
 BookAddingData data
});


@override $BookAddingDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookAdding$ProcessingStateCopyWithImpl<$Res>
    implements $BookAdding$ProcessingStateCopyWith<$Res> {
  _$BookAdding$ProcessingStateCopyWithImpl(this._self, this._then);

  final BookAdding$ProcessingState _self;
  final $Res Function(BookAdding$ProcessingState) _then;

/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(BookAdding$ProcessingState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookAddingData,
  ));
}

/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookAddingDataCopyWith<$Res> get data {
  
  return $BookAddingDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class BookAdding$SuccessfulState implements BookAddingState {
  const BookAdding$SuccessfulState({required this.data});
  

@override final  BookAddingData data;

/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookAdding$SuccessfulStateCopyWith<BookAdding$SuccessfulState> get copyWith => _$BookAdding$SuccessfulStateCopyWithImpl<BookAdding$SuccessfulState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookAdding$SuccessfulState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'BookAddingState.successful(data: $data)';
}


}

/// @nodoc
abstract mixin class $BookAdding$SuccessfulStateCopyWith<$Res> implements $BookAddingStateCopyWith<$Res> {
  factory $BookAdding$SuccessfulStateCopyWith(BookAdding$SuccessfulState value, $Res Function(BookAdding$SuccessfulState) _then) = _$BookAdding$SuccessfulStateCopyWithImpl;
@override @useResult
$Res call({
 BookAddingData data
});


@override $BookAddingDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookAdding$SuccessfulStateCopyWithImpl<$Res>
    implements $BookAdding$SuccessfulStateCopyWith<$Res> {
  _$BookAdding$SuccessfulStateCopyWithImpl(this._self, this._then);

  final BookAdding$SuccessfulState _self;
  final $Res Function(BookAdding$SuccessfulState) _then;

/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(BookAdding$SuccessfulState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookAddingData,
  ));
}

/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookAddingDataCopyWith<$Res> get data {
  
  return $BookAddingDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class BookAdding$ErrorState implements BookAddingState {
  const BookAdding$ErrorState({required this.data, required this.error});
  

@override final  BookAddingData data;
 final  Object error;

/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookAdding$ErrorStateCopyWith<BookAdding$ErrorState> get copyWith => _$BookAdding$ErrorStateCopyWithImpl<BookAdding$ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookAdding$ErrorState&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'BookAddingState.error(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class $BookAdding$ErrorStateCopyWith<$Res> implements $BookAddingStateCopyWith<$Res> {
  factory $BookAdding$ErrorStateCopyWith(BookAdding$ErrorState value, $Res Function(BookAdding$ErrorState) _then) = _$BookAdding$ErrorStateCopyWithImpl;
@override @useResult
$Res call({
 BookAddingData data, Object error
});


@override $BookAddingDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookAdding$ErrorStateCopyWithImpl<$Res>
    implements $BookAdding$ErrorStateCopyWith<$Res> {
  _$BookAdding$ErrorStateCopyWithImpl(this._self, this._then);

  final BookAdding$ErrorState _self;
  final $Res Function(BookAdding$ErrorState) _then;

/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? error = null,}) {
  return _then(BookAdding$ErrorState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookAddingData,error: null == error ? _self.error : error ,
  ));
}

/// Create a copy of BookAddingState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookAddingDataCopyWith<$Res> get data {
  
  return $BookAddingDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
