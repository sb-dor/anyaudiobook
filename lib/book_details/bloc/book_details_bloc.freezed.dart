// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'book_details_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BookDetailsEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDetailsEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BookDetailsEvent()';
}


}

/// @nodoc
class $BookDetailsEventCopyWith<$Res>  {
$BookDetailsEventCopyWith(BookDetailsEvent _, $Res Function(BookDetailsEvent) __);
}


/// Adds pattern-matching-related methods to [BookDetailsEvent].
extension BookDetailsEventPatterns on BookDetailsEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _BookDetails$LoadEvent value)?  load,TResult Function( _BookDetails$SaveEvent value)?  save,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookDetails$LoadEvent() when load != null:
return load(_that);case _BookDetails$SaveEvent() when save != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _BookDetails$LoadEvent value)  load,required TResult Function( _BookDetails$SaveEvent value)  save,}){
final _that = this;
switch (_that) {
case _BookDetails$LoadEvent():
return load(_that);case _BookDetails$SaveEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _BookDetails$LoadEvent value)?  load,TResult? Function( _BookDetails$SaveEvent value)?  save,}){
final _that = this;
switch (_that) {
case _BookDetails$LoadEvent() when load != null:
return load(_that);case _BookDetails$SaveEvent() when save != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function( String title,  String? author,  String language,  int? voice)?  save,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookDetails$LoadEvent() when load != null:
return load();case _BookDetails$SaveEvent() when save != null:
return save(_that.title,_that.author,_that.language,_that.voice);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function( String title,  String? author,  String language,  int? voice)  save,}) {final _that = this;
switch (_that) {
case _BookDetails$LoadEvent():
return load();case _BookDetails$SaveEvent():
return save(_that.title,_that.author,_that.language,_that.voice);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function( String title,  String? author,  String language,  int? voice)?  save,}) {final _that = this;
switch (_that) {
case _BookDetails$LoadEvent() when load != null:
return load();case _BookDetails$SaveEvent() when save != null:
return save(_that.title,_that.author,_that.language,_that.voice);case _:
  return null;

}
}

}

/// @nodoc


class _BookDetails$LoadEvent implements BookDetailsEvent {
  const _BookDetails$LoadEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookDetails$LoadEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BookDetailsEvent.load()';
}


}




/// @nodoc


class _BookDetails$SaveEvent implements BookDetailsEvent {
  const _BookDetails$SaveEvent({required this.title, required this.author, required this.language, required this.voice});
  

 final  String title;
 final  String? author;
 final  String language;
 final  int? voice;

/// Create a copy of BookDetailsEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookDetails$SaveEventCopyWith<_BookDetails$SaveEvent> get copyWith => __$BookDetails$SaveEventCopyWithImpl<_BookDetails$SaveEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookDetails$SaveEvent&&(identical(other.title, title) || other.title == title)&&(identical(other.author, author) || other.author == author)&&(identical(other.language, language) || other.language == language)&&(identical(other.voice, voice) || other.voice == voice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,title,author,language,voice);
}

@override
String toString() {
    return 'BookDetailsEvent.save(title: $title, author: $author, language: $language, voice: $voice)';
}


}

/// @nodoc
abstract mixin class _$BookDetails$SaveEventCopyWith<$Res> implements $BookDetailsEventCopyWith<$Res> {
  factory _$BookDetails$SaveEventCopyWith(_BookDetails$SaveEvent value, $Res Function(_BookDetails$SaveEvent) _then) = __$BookDetails$SaveEventCopyWithImpl;
@useResult
$Res call({
 String title, String? author, String language, int? voice
});




}
/// @nodoc
class __$BookDetails$SaveEventCopyWithImpl<$Res>
    implements _$BookDetails$SaveEventCopyWith<$Res> {
  __$BookDetails$SaveEventCopyWithImpl(this._self, this._then);

  final _BookDetails$SaveEvent _self;
  final $Res Function(_BookDetails$SaveEvent) _then;

/// Create a copy of BookDetailsEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? title = null,Object? author = freezed,Object? language = null,Object? voice = freezed,}) {
  return _then(_BookDetails$SaveEvent(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,author: freezed == author ? _self.author : author // ignore: cast_nullable_to_non_nullable
as String?,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,voice: freezed == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
mixin _$BookDetailsData {

/// `null` until read.
 BookDetails? get book;/// Why the last load or save failed; without a [book] it is the load that did.
 Object? get error;/// The book is no longer in the library.
 bool get gone;/// The changes are stored.
 bool get saved;
/// Create a copy of BookDetailsData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookDetailsDataCopyWith<BookDetailsData> get copyWith => _$BookDetailsDataCopyWithImpl<BookDetailsData>(this as BookDetailsData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookDetailsData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDetailsData&&(identical(other.book, _this.book) || other.book == _this.book)&&const DeepCollectionEquality().equals(other.error, _this.error)&&(identical(other.gone, _this.gone) || other.gone == _this.gone)&&(identical(other.saved, _this.saved) || other.saved == _this.saved));
}


@override
int get hashCode {
  final _this = this as BookDetailsData;
  return Object.hash(runtimeType,_this.book,const DeepCollectionEquality().hash(_this.error),_this.gone,_this.saved);
}

@override
String toString() {
  final _this = this as BookDetailsData;
  return 'BookDetailsData(book: ${_this.book}, error: ${_this.error}, gone: ${_this.gone}, saved: ${_this.saved})';
}


}

/// @nodoc
abstract mixin class $BookDetailsDataCopyWith<$Res>  {
  factory $BookDetailsDataCopyWith(BookDetailsData value, $Res Function(BookDetailsData) _then) = _$BookDetailsDataCopyWithImpl;
@useResult
$Res call({
 BookDetails? book, Object? error, bool gone, bool saved
});




}
/// @nodoc
class _$BookDetailsDataCopyWithImpl<$Res>
    implements $BookDetailsDataCopyWith<$Res> {
  _$BookDetailsDataCopyWithImpl(this._self, this._then);

  final BookDetailsData _self;
  final $Res Function(BookDetailsData) _then;

/// Create a copy of BookDetailsData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? book = freezed,Object? error = freezed,Object? gone = null,Object? saved = null,}) {
  return _then(BookDetailsData(
book: freezed == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as BookDetails?,error: freezed == error ? _self.error : error ,gone: null == gone ? _self.gone : gone // ignore: cast_nullable_to_non_nullable
as bool,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BookDetailsData].
extension BookDetailsDataPatterns on BookDetailsData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookDetailsData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookDetailsData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookDetailsData value)  $default,){
final _that = this;
switch (_that) {
case _BookDetailsData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookDetailsData value)?  $default,){
final _that = this;
switch (_that) {
case _BookDetailsData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BookDetails? book,  Object? error,  bool gone,  bool saved)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookDetailsData() when $default != null:
return $default(_that.book,_that.error,_that.gone,_that.saved);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BookDetails? book,  Object? error,  bool gone,  bool saved)  $default,) {final _that = this;
switch (_that) {
case _BookDetailsData():
return $default(_that.book,_that.error,_that.gone,_that.saved);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BookDetails? book,  Object? error,  bool gone,  bool saved)?  $default,) {final _that = this;
switch (_that) {
case _BookDetailsData() when $default != null:
return $default(_that.book,_that.error,_that.gone,_that.saved);case _:
  return null;

}
}

}

/// @nodoc


class _BookDetailsData implements BookDetailsData {
  const _BookDetailsData({required this.book, required this.error, required this.gone, required this.saved});
  

/// `null` until read.
@override final  BookDetails? book;
/// Why the last load or save failed; without a [book] it is the load that did.
@override final  Object? error;
/// The book is no longer in the library.
@override final  bool gone;
/// The changes are stored.
@override final  bool saved;

/// Create a copy of BookDetailsData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookDetailsDataCopyWith<_BookDetailsData> get copyWith => __$BookDetailsDataCopyWithImpl<_BookDetailsData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookDetailsData&&(identical(other.book, book) || other.book == book)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.gone, gone) || other.gone == gone)&&(identical(other.saved, saved) || other.saved == saved));
}


@override
int get hashCode {
    return Object.hash(runtimeType,book,const DeepCollectionEquality().hash(error),gone,saved);
}

@override
String toString() {
    return 'BookDetailsData(book: $book, error: $error, gone: $gone, saved: $saved)';
}


}

/// @nodoc
abstract mixin class _$BookDetailsDataCopyWith<$Res> implements $BookDetailsDataCopyWith<$Res> {
  factory _$BookDetailsDataCopyWith(_BookDetailsData value, $Res Function(_BookDetailsData) _then) = __$BookDetailsDataCopyWithImpl;
@override @useResult
$Res call({
 BookDetails? book, Object? error, bool gone, bool saved
});




}
/// @nodoc
class __$BookDetailsDataCopyWithImpl<$Res>
    implements _$BookDetailsDataCopyWith<$Res> {
  __$BookDetailsDataCopyWithImpl(this._self, this._then);

  final _BookDetailsData _self;
  final $Res Function(_BookDetailsData) _then;

/// Create a copy of BookDetailsData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? book = freezed,Object? error = freezed,Object? gone = null,Object? saved = null,}) {
  return _then(_BookDetailsData(
book: freezed == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as BookDetails?,error: freezed == error ? _self.error : error ,gone: null == gone ? _self.gone : gone // ignore: cast_nullable_to_non_nullable
as bool,saved: null == saved ? _self.saved : saved // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$BookDetailsState {

 BookDetailsData get data;
/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookDetailsStateCopyWith<BookDetailsState> get copyWith => _$BookDetailsStateCopyWithImpl<BookDetailsState>(this as BookDetailsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookDetailsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDetailsState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as BookDetailsState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as BookDetailsState;
  return 'BookDetailsState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $BookDetailsStateCopyWith<$Res>  {
  factory $BookDetailsStateCopyWith(BookDetailsState value, $Res Function(BookDetailsState) _then) = _$BookDetailsStateCopyWithImpl;
@useResult
$Res call({
 BookDetailsData data
});


$BookDetailsDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookDetailsStateCopyWithImpl<$Res>
    implements $BookDetailsStateCopyWith<$Res> {
  _$BookDetailsStateCopyWithImpl(this._self, this._then);

  final BookDetailsState _self;
  final $Res Function(BookDetailsState) _then;

/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(_self.copyWith(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookDetailsData,
  ));
}
/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookDetailsDataCopyWith<$Res> get data {
  
  return $BookDetailsDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [BookDetailsState].
extension BookDetailsStatePatterns on BookDetailsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BookDetails$IdleState value)?  idle,TResult Function( BookDetails$ProcessingState value)?  processing,TResult Function( BookDetails$SuccessfulState value)?  successful,TResult Function( BookDetails$ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BookDetails$IdleState() when idle != null:
return idle(_that);case BookDetails$ProcessingState() when processing != null:
return processing(_that);case BookDetails$SuccessfulState() when successful != null:
return successful(_that);case BookDetails$ErrorState() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BookDetails$IdleState value)  idle,required TResult Function( BookDetails$ProcessingState value)  processing,required TResult Function( BookDetails$SuccessfulState value)  successful,required TResult Function( BookDetails$ErrorState value)  error,}){
final _that = this;
switch (_that) {
case BookDetails$IdleState():
return idle(_that);case BookDetails$ProcessingState():
return processing(_that);case BookDetails$SuccessfulState():
return successful(_that);case BookDetails$ErrorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BookDetails$IdleState value)?  idle,TResult? Function( BookDetails$ProcessingState value)?  processing,TResult? Function( BookDetails$SuccessfulState value)?  successful,TResult? Function( BookDetails$ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case BookDetails$IdleState() when idle != null:
return idle(_that);case BookDetails$ProcessingState() when processing != null:
return processing(_that);case BookDetails$SuccessfulState() when successful != null:
return successful(_that);case BookDetails$ErrorState() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( BookDetailsData data)?  idle,TResult Function( BookDetailsData data)?  processing,TResult Function( BookDetailsData data)?  successful,TResult Function( BookDetailsData data,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BookDetails$IdleState() when idle != null:
return idle(_that.data);case BookDetails$ProcessingState() when processing != null:
return processing(_that.data);case BookDetails$SuccessfulState() when successful != null:
return successful(_that.data);case BookDetails$ErrorState() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( BookDetailsData data)  idle,required TResult Function( BookDetailsData data)  processing,required TResult Function( BookDetailsData data)  successful,required TResult Function( BookDetailsData data,  Object error)  error,}) {final _that = this;
switch (_that) {
case BookDetails$IdleState():
return idle(_that.data);case BookDetails$ProcessingState():
return processing(_that.data);case BookDetails$SuccessfulState():
return successful(_that.data);case BookDetails$ErrorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( BookDetailsData data)?  idle,TResult? Function( BookDetailsData data)?  processing,TResult? Function( BookDetailsData data)?  successful,TResult? Function( BookDetailsData data,  Object error)?  error,}) {final _that = this;
switch (_that) {
case BookDetails$IdleState() when idle != null:
return idle(_that.data);case BookDetails$ProcessingState() when processing != null:
return processing(_that.data);case BookDetails$SuccessfulState() when successful != null:
return successful(_that.data);case BookDetails$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class BookDetails$IdleState implements BookDetailsState {
  const BookDetails$IdleState({required this.data});
  

@override final  BookDetailsData data;

/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookDetails$IdleStateCopyWith<BookDetails$IdleState> get copyWith => _$BookDetails$IdleStateCopyWithImpl<BookDetails$IdleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDetails$IdleState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'BookDetailsState.idle(data: $data)';
}


}

/// @nodoc
abstract mixin class $BookDetails$IdleStateCopyWith<$Res> implements $BookDetailsStateCopyWith<$Res> {
  factory $BookDetails$IdleStateCopyWith(BookDetails$IdleState value, $Res Function(BookDetails$IdleState) _then) = _$BookDetails$IdleStateCopyWithImpl;
@override @useResult
$Res call({
 BookDetailsData data
});


@override $BookDetailsDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookDetails$IdleStateCopyWithImpl<$Res>
    implements $BookDetails$IdleStateCopyWith<$Res> {
  _$BookDetails$IdleStateCopyWithImpl(this._self, this._then);

  final BookDetails$IdleState _self;
  final $Res Function(BookDetails$IdleState) _then;

/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(BookDetails$IdleState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookDetailsData,
  ));
}

/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookDetailsDataCopyWith<$Res> get data {
  
  return $BookDetailsDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class BookDetails$ProcessingState implements BookDetailsState {
  const BookDetails$ProcessingState({required this.data});
  

@override final  BookDetailsData data;

/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookDetails$ProcessingStateCopyWith<BookDetails$ProcessingState> get copyWith => _$BookDetails$ProcessingStateCopyWithImpl<BookDetails$ProcessingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDetails$ProcessingState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'BookDetailsState.processing(data: $data)';
}


}

/// @nodoc
abstract mixin class $BookDetails$ProcessingStateCopyWith<$Res> implements $BookDetailsStateCopyWith<$Res> {
  factory $BookDetails$ProcessingStateCopyWith(BookDetails$ProcessingState value, $Res Function(BookDetails$ProcessingState) _then) = _$BookDetails$ProcessingStateCopyWithImpl;
@override @useResult
$Res call({
 BookDetailsData data
});


@override $BookDetailsDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookDetails$ProcessingStateCopyWithImpl<$Res>
    implements $BookDetails$ProcessingStateCopyWith<$Res> {
  _$BookDetails$ProcessingStateCopyWithImpl(this._self, this._then);

  final BookDetails$ProcessingState _self;
  final $Res Function(BookDetails$ProcessingState) _then;

/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(BookDetails$ProcessingState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookDetailsData,
  ));
}

/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookDetailsDataCopyWith<$Res> get data {
  
  return $BookDetailsDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class BookDetails$SuccessfulState implements BookDetailsState {
  const BookDetails$SuccessfulState({required this.data});
  

@override final  BookDetailsData data;

/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookDetails$SuccessfulStateCopyWith<BookDetails$SuccessfulState> get copyWith => _$BookDetails$SuccessfulStateCopyWithImpl<BookDetails$SuccessfulState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDetails$SuccessfulState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'BookDetailsState.successful(data: $data)';
}


}

/// @nodoc
abstract mixin class $BookDetails$SuccessfulStateCopyWith<$Res> implements $BookDetailsStateCopyWith<$Res> {
  factory $BookDetails$SuccessfulStateCopyWith(BookDetails$SuccessfulState value, $Res Function(BookDetails$SuccessfulState) _then) = _$BookDetails$SuccessfulStateCopyWithImpl;
@override @useResult
$Res call({
 BookDetailsData data
});


@override $BookDetailsDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookDetails$SuccessfulStateCopyWithImpl<$Res>
    implements $BookDetails$SuccessfulStateCopyWith<$Res> {
  _$BookDetails$SuccessfulStateCopyWithImpl(this._self, this._then);

  final BookDetails$SuccessfulState _self;
  final $Res Function(BookDetails$SuccessfulState) _then;

/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(BookDetails$SuccessfulState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookDetailsData,
  ));
}

/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookDetailsDataCopyWith<$Res> get data {
  
  return $BookDetailsDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class BookDetails$ErrorState implements BookDetailsState {
  const BookDetails$ErrorState({required this.data, required this.error});
  

@override final  BookDetailsData data;
 final  Object error;

/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookDetails$ErrorStateCopyWith<BookDetails$ErrorState> get copyWith => _$BookDetails$ErrorStateCopyWithImpl<BookDetails$ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDetails$ErrorState&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'BookDetailsState.error(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class $BookDetails$ErrorStateCopyWith<$Res> implements $BookDetailsStateCopyWith<$Res> {
  factory $BookDetails$ErrorStateCopyWith(BookDetails$ErrorState value, $Res Function(BookDetails$ErrorState) _then) = _$BookDetails$ErrorStateCopyWithImpl;
@override @useResult
$Res call({
 BookDetailsData data, Object error
});


@override $BookDetailsDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookDetails$ErrorStateCopyWithImpl<$Res>
    implements $BookDetails$ErrorStateCopyWith<$Res> {
  _$BookDetails$ErrorStateCopyWithImpl(this._self, this._then);

  final BookDetails$ErrorState _self;
  final $Res Function(BookDetails$ErrorState) _then;

/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? error = null,}) {
  return _then(BookDetails$ErrorState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookDetailsData,error: null == error ? _self.error : error ,
  ));
}

/// Create a copy of BookDetailsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookDetailsDataCopyWith<$Res> get data {
  
  return $BookDetailsDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
