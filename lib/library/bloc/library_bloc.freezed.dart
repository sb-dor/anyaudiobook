// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'library_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LibraryEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LibraryEvent()';
}


}

/// @nodoc
class $LibraryEventCopyWith<$Res>  {
$LibraryEventCopyWith(LibraryEvent _, $Res Function(LibraryEvent) __);
}


/// Adds pattern-matching-related methods to [LibraryEvent].
extension LibraryEventPatterns on LibraryEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Library$LoadEvent value)?  load,TResult Function( _Library$BooksReadEvent value)?  booksRead,TResult Function( _Library$FailedEvent value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Library$LoadEvent() when load != null:
return load(_that);case _Library$BooksReadEvent() when booksRead != null:
return booksRead(_that);case _Library$FailedEvent() when failed != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Library$LoadEvent value)  load,required TResult Function( _Library$BooksReadEvent value)  booksRead,required TResult Function( _Library$FailedEvent value)  failed,}){
final _that = this;
switch (_that) {
case _Library$LoadEvent():
return load(_that);case _Library$BooksReadEvent():
return booksRead(_that);case _Library$FailedEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Library$LoadEvent value)?  load,TResult? Function( _Library$BooksReadEvent value)?  booksRead,TResult? Function( _Library$FailedEvent value)?  failed,}){
final _that = this;
switch (_that) {
case _Library$LoadEvent() when load != null:
return load(_that);case _Library$BooksReadEvent() when booksRead != null:
return booksRead(_that);case _Library$FailedEvent() when failed != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function( List<LibraryBook> books)?  booksRead,TResult Function( Object error,  StackTrace stackTrace)?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Library$LoadEvent() when load != null:
return load();case _Library$BooksReadEvent() when booksRead != null:
return booksRead(_that.books);case _Library$FailedEvent() when failed != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function( List<LibraryBook> books)  booksRead,required TResult Function( Object error,  StackTrace stackTrace)  failed,}) {final _that = this;
switch (_that) {
case _Library$LoadEvent():
return load();case _Library$BooksReadEvent():
return booksRead(_that.books);case _Library$FailedEvent():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function( List<LibraryBook> books)?  booksRead,TResult? Function( Object error,  StackTrace stackTrace)?  failed,}) {final _that = this;
switch (_that) {
case _Library$LoadEvent() when load != null:
return load();case _Library$BooksReadEvent() when booksRead != null:
return booksRead(_that.books);case _Library$FailedEvent() when failed != null:
return failed(_that.error,_that.stackTrace);case _:
  return null;

}
}

}

/// @nodoc


class _Library$LoadEvent implements LibraryEvent {
  const _Library$LoadEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Library$LoadEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'LibraryEvent.load()';
}


}




/// @nodoc


class _Library$BooksReadEvent implements LibraryEvent {
  const _Library$BooksReadEvent( List<LibraryBook> books): _books = books;
  

 final  List<LibraryBook> _books;
 List<LibraryBook> get books {
  if (_books is EqualUnmodifiableListView) return _books;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_books);
}


/// Create a copy of LibraryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Library$BooksReadEventCopyWith<_Library$BooksReadEvent> get copyWith => __$Library$BooksReadEventCopyWithImpl<_Library$BooksReadEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Library$BooksReadEvent&&const DeepCollectionEquality().equals(other.books, _books));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_books));
}

@override
String toString() {
    return 'LibraryEvent.booksRead(books: $books)';
}


}

/// @nodoc
abstract mixin class _$Library$BooksReadEventCopyWith<$Res> implements $LibraryEventCopyWith<$Res> {
  factory _$Library$BooksReadEventCopyWith(_Library$BooksReadEvent value, $Res Function(_Library$BooksReadEvent) _then) = __$Library$BooksReadEventCopyWithImpl;
@useResult
$Res call({
 List<LibraryBook> books
});




}
/// @nodoc
class __$Library$BooksReadEventCopyWithImpl<$Res>
    implements _$Library$BooksReadEventCopyWith<$Res> {
  __$Library$BooksReadEventCopyWithImpl(this._self, this._then);

  final _Library$BooksReadEvent _self;
  final $Res Function(_Library$BooksReadEvent) _then;

/// Create a copy of LibraryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? books = null,}) {
  return _then(_Library$BooksReadEvent(
null == books ? _self._books : books // ignore: cast_nullable_to_non_nullable
as List<LibraryBook>,
  ));
}


}

/// @nodoc


class _Library$FailedEvent implements LibraryEvent {
  const _Library$FailedEvent(this.error, this.stackTrace);
  

 final  Object error;
 final  StackTrace stackTrace;

/// Create a copy of LibraryEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Library$FailedEventCopyWith<_Library$FailedEvent> get copyWith => __$Library$FailedEventCopyWithImpl<_Library$FailedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Library$FailedEvent&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.stackTrace, stackTrace) || other.stackTrace == stackTrace));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(error),stackTrace);
}

@override
String toString() {
    return 'LibraryEvent.failed(error: $error, stackTrace: $stackTrace)';
}


}

/// @nodoc
abstract mixin class _$Library$FailedEventCopyWith<$Res> implements $LibraryEventCopyWith<$Res> {
  factory _$Library$FailedEventCopyWith(_Library$FailedEvent value, $Res Function(_Library$FailedEvent) _then) = __$Library$FailedEventCopyWithImpl;
@useResult
$Res call({
 Object error, StackTrace stackTrace
});




}
/// @nodoc
class __$Library$FailedEventCopyWithImpl<$Res>
    implements _$Library$FailedEventCopyWith<$Res> {
  __$Library$FailedEventCopyWithImpl(this._self, this._then);

  final _Library$FailedEvent _self;
  final $Res Function(_Library$FailedEvent) _then;

/// Create a copy of LibraryEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? error = null,Object? stackTrace = null,}) {
  return _then(_Library$FailedEvent(
null == error ? _self.error : error ,null == stackTrace ? _self.stackTrace : stackTrace // ignore: cast_nullable_to_non_nullable
as StackTrace,
  ));
}


}

/// @nodoc
mixin _$LibraryData {

/// `null` until the first answer.
 List<LibraryBook>? get books;/// Why the books could not be read.
 Object? get error;
/// Create a copy of LibraryData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LibraryDataCopyWith<LibraryData> get copyWith => _$LibraryDataCopyWithImpl<LibraryData>(this as LibraryData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LibraryData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryData&&const DeepCollectionEquality().equals(other.books, _this.books)&&const DeepCollectionEquality().equals(other.error, _this.error));
}


@override
int get hashCode {
  final _this = this as LibraryData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.books),const DeepCollectionEquality().hash(_this.error));
}

@override
String toString() {
  final _this = this as LibraryData;
  return 'LibraryData(books: ${_this.books}, error: ${_this.error})';
}


}

/// @nodoc
abstract mixin class $LibraryDataCopyWith<$Res>  {
  factory $LibraryDataCopyWith(LibraryData value, $Res Function(LibraryData) _then) = _$LibraryDataCopyWithImpl;
@useResult
$Res call({
 List<LibraryBook>? books, Object? error
});




}
/// @nodoc
class _$LibraryDataCopyWithImpl<$Res>
    implements $LibraryDataCopyWith<$Res> {
  _$LibraryDataCopyWithImpl(this._self, this._then);

  final LibraryData _self;
  final $Res Function(LibraryData) _then;

/// Create a copy of LibraryData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? books = freezed,Object? error = freezed,}) {
  return _then(LibraryData(
books: freezed == books ? _self.books : books // ignore: cast_nullable_to_non_nullable
as List<LibraryBook>?,error: freezed == error ? _self.error : error ,
  ));
}

}


/// Adds pattern-matching-related methods to [LibraryData].
extension LibraryDataPatterns on LibraryData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LibraryData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LibraryData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LibraryData value)  $default,){
final _that = this;
switch (_that) {
case _LibraryData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LibraryData value)?  $default,){
final _that = this;
switch (_that) {
case _LibraryData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<LibraryBook>? books,  Object? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LibraryData() when $default != null:
return $default(_that.books,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<LibraryBook>? books,  Object? error)  $default,) {final _that = this;
switch (_that) {
case _LibraryData():
return $default(_that.books,_that.error);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<LibraryBook>? books,  Object? error)?  $default,) {final _that = this;
switch (_that) {
case _LibraryData() when $default != null:
return $default(_that.books,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _LibraryData extends LibraryData {
  const _LibraryData({required  List<LibraryBook>? books, required this.error}): _books = books,super._();
  

/// `null` until the first answer.
 final  List<LibraryBook>? _books;
/// `null` until the first answer.
@override List<LibraryBook>? get books {
  final value = _books;
  if (value == null) return null;
  if (_books is EqualUnmodifiableListView) return _books;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(value);
}

/// Why the books could not be read.
@override final  Object? error;

/// Create a copy of LibraryData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LibraryDataCopyWith<_LibraryData> get copyWith => __$LibraryDataCopyWithImpl<_LibraryData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LibraryData&&const DeepCollectionEquality().equals(other.books, _books)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_books),const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'LibraryData(books: $books, error: $error)';
}


}

/// @nodoc
abstract mixin class _$LibraryDataCopyWith<$Res> implements $LibraryDataCopyWith<$Res> {
  factory _$LibraryDataCopyWith(_LibraryData value, $Res Function(_LibraryData) _then) = __$LibraryDataCopyWithImpl;
@override @useResult
$Res call({
 List<LibraryBook>? books, Object? error
});




}
/// @nodoc
class __$LibraryDataCopyWithImpl<$Res>
    implements _$LibraryDataCopyWith<$Res> {
  __$LibraryDataCopyWithImpl(this._self, this._then);

  final _LibraryData _self;
  final $Res Function(_LibraryData) _then;

/// Create a copy of LibraryData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? books = freezed,Object? error = freezed,}) {
  return _then(_LibraryData(
books: freezed == books ? _self._books : books // ignore: cast_nullable_to_non_nullable
as List<LibraryBook>?,error: freezed == error ? _self.error : error ,
  ));
}


}

/// @nodoc
mixin _$LibraryState {

 LibraryData get data;
/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LibraryStateCopyWith<LibraryState> get copyWith => _$LibraryStateCopyWithImpl<LibraryState>(this as LibraryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LibraryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LibraryState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as LibraryState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as LibraryState;
  return 'LibraryState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $LibraryStateCopyWith<$Res>  {
  factory $LibraryStateCopyWith(LibraryState value, $Res Function(LibraryState) _then) = _$LibraryStateCopyWithImpl;
@useResult
$Res call({
 LibraryData data
});


$LibraryDataCopyWith<$Res> get data;

}
/// @nodoc
class _$LibraryStateCopyWithImpl<$Res>
    implements $LibraryStateCopyWith<$Res> {
  _$LibraryStateCopyWithImpl(this._self, this._then);

  final LibraryState _self;
  final $Res Function(LibraryState) _then;

/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(_self.copyWith(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as LibraryData,
  ));
}
/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LibraryDataCopyWith<$Res> get data {
  
  return $LibraryDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [LibraryState].
extension LibraryStatePatterns on LibraryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Library$IdleState value)?  idle,TResult Function( Library$ProcessingState value)?  processing,TResult Function( Library$SuccessfulState value)?  successful,TResult Function( Library$ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Library$IdleState() when idle != null:
return idle(_that);case Library$ProcessingState() when processing != null:
return processing(_that);case Library$SuccessfulState() when successful != null:
return successful(_that);case Library$ErrorState() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Library$IdleState value)  idle,required TResult Function( Library$ProcessingState value)  processing,required TResult Function( Library$SuccessfulState value)  successful,required TResult Function( Library$ErrorState value)  error,}){
final _that = this;
switch (_that) {
case Library$IdleState():
return idle(_that);case Library$ProcessingState():
return processing(_that);case Library$SuccessfulState():
return successful(_that);case Library$ErrorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Library$IdleState value)?  idle,TResult? Function( Library$ProcessingState value)?  processing,TResult? Function( Library$SuccessfulState value)?  successful,TResult? Function( Library$ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case Library$IdleState() when idle != null:
return idle(_that);case Library$ProcessingState() when processing != null:
return processing(_that);case Library$SuccessfulState() when successful != null:
return successful(_that);case Library$ErrorState() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( LibraryData data)?  idle,TResult Function( LibraryData data)?  processing,TResult Function( LibraryData data)?  successful,TResult Function( LibraryData data,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Library$IdleState() when idle != null:
return idle(_that.data);case Library$ProcessingState() when processing != null:
return processing(_that.data);case Library$SuccessfulState() when successful != null:
return successful(_that.data);case Library$ErrorState() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( LibraryData data)  idle,required TResult Function( LibraryData data)  processing,required TResult Function( LibraryData data)  successful,required TResult Function( LibraryData data,  Object error)  error,}) {final _that = this;
switch (_that) {
case Library$IdleState():
return idle(_that.data);case Library$ProcessingState():
return processing(_that.data);case Library$SuccessfulState():
return successful(_that.data);case Library$ErrorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( LibraryData data)?  idle,TResult? Function( LibraryData data)?  processing,TResult? Function( LibraryData data)?  successful,TResult? Function( LibraryData data,  Object error)?  error,}) {final _that = this;
switch (_that) {
case Library$IdleState() when idle != null:
return idle(_that.data);case Library$ProcessingState() when processing != null:
return processing(_that.data);case Library$SuccessfulState() when successful != null:
return successful(_that.data);case Library$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class Library$IdleState implements LibraryState {
  const Library$IdleState({required this.data});
  

@override final  LibraryData data;

/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Library$IdleStateCopyWith<Library$IdleState> get copyWith => _$Library$IdleStateCopyWithImpl<Library$IdleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Library$IdleState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'LibraryState.idle(data: $data)';
}


}

/// @nodoc
abstract mixin class $Library$IdleStateCopyWith<$Res> implements $LibraryStateCopyWith<$Res> {
  factory $Library$IdleStateCopyWith(Library$IdleState value, $Res Function(Library$IdleState) _then) = _$Library$IdleStateCopyWithImpl;
@override @useResult
$Res call({
 LibraryData data
});


@override $LibraryDataCopyWith<$Res> get data;

}
/// @nodoc
class _$Library$IdleStateCopyWithImpl<$Res>
    implements $Library$IdleStateCopyWith<$Res> {
  _$Library$IdleStateCopyWithImpl(this._self, this._then);

  final Library$IdleState _self;
  final $Res Function(Library$IdleState) _then;

/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(Library$IdleState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as LibraryData,
  ));
}

/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LibraryDataCopyWith<$Res> get data {
  
  return $LibraryDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class Library$ProcessingState implements LibraryState {
  const Library$ProcessingState({required this.data});
  

@override final  LibraryData data;

/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Library$ProcessingStateCopyWith<Library$ProcessingState> get copyWith => _$Library$ProcessingStateCopyWithImpl<Library$ProcessingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Library$ProcessingState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'LibraryState.processing(data: $data)';
}


}

/// @nodoc
abstract mixin class $Library$ProcessingStateCopyWith<$Res> implements $LibraryStateCopyWith<$Res> {
  factory $Library$ProcessingStateCopyWith(Library$ProcessingState value, $Res Function(Library$ProcessingState) _then) = _$Library$ProcessingStateCopyWithImpl;
@override @useResult
$Res call({
 LibraryData data
});


@override $LibraryDataCopyWith<$Res> get data;

}
/// @nodoc
class _$Library$ProcessingStateCopyWithImpl<$Res>
    implements $Library$ProcessingStateCopyWith<$Res> {
  _$Library$ProcessingStateCopyWithImpl(this._self, this._then);

  final Library$ProcessingState _self;
  final $Res Function(Library$ProcessingState) _then;

/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(Library$ProcessingState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as LibraryData,
  ));
}

/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LibraryDataCopyWith<$Res> get data {
  
  return $LibraryDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class Library$SuccessfulState implements LibraryState {
  const Library$SuccessfulState({required this.data});
  

@override final  LibraryData data;

/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Library$SuccessfulStateCopyWith<Library$SuccessfulState> get copyWith => _$Library$SuccessfulStateCopyWithImpl<Library$SuccessfulState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Library$SuccessfulState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'LibraryState.successful(data: $data)';
}


}

/// @nodoc
abstract mixin class $Library$SuccessfulStateCopyWith<$Res> implements $LibraryStateCopyWith<$Res> {
  factory $Library$SuccessfulStateCopyWith(Library$SuccessfulState value, $Res Function(Library$SuccessfulState) _then) = _$Library$SuccessfulStateCopyWithImpl;
@override @useResult
$Res call({
 LibraryData data
});


@override $LibraryDataCopyWith<$Res> get data;

}
/// @nodoc
class _$Library$SuccessfulStateCopyWithImpl<$Res>
    implements $Library$SuccessfulStateCopyWith<$Res> {
  _$Library$SuccessfulStateCopyWithImpl(this._self, this._then);

  final Library$SuccessfulState _self;
  final $Res Function(Library$SuccessfulState) _then;

/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(Library$SuccessfulState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as LibraryData,
  ));
}

/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LibraryDataCopyWith<$Res> get data {
  
  return $LibraryDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class Library$ErrorState implements LibraryState {
  const Library$ErrorState({required this.data, required this.error});
  

@override final  LibraryData data;
 final  Object error;

/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Library$ErrorStateCopyWith<Library$ErrorState> get copyWith => _$Library$ErrorStateCopyWithImpl<Library$ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Library$ErrorState&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'LibraryState.error(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class $Library$ErrorStateCopyWith<$Res> implements $LibraryStateCopyWith<$Res> {
  factory $Library$ErrorStateCopyWith(Library$ErrorState value, $Res Function(Library$ErrorState) _then) = _$Library$ErrorStateCopyWithImpl;
@override @useResult
$Res call({
 LibraryData data, Object error
});


@override $LibraryDataCopyWith<$Res> get data;

}
/// @nodoc
class _$Library$ErrorStateCopyWithImpl<$Res>
    implements $Library$ErrorStateCopyWith<$Res> {
  _$Library$ErrorStateCopyWithImpl(this._self, this._then);

  final Library$ErrorState _self;
  final $Res Function(Library$ErrorState) _then;

/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? error = null,}) {
  return _then(Library$ErrorState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as LibraryData,error: null == error ? _self.error : error ,
  ));
}

/// Create a copy of LibraryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LibraryDataCopyWith<$Res> get data {
  
  return $LibraryDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
