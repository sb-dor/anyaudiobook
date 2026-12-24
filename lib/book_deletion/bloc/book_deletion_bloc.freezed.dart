// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'book_deletion_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BookDeletionEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDeletionEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BookDeletionEvent()';
}


}

/// @nodoc
class $BookDeletionEventCopyWith<$Res>  {
$BookDeletionEventCopyWith(BookDeletionEvent _, $Res Function(BookDeletionEvent) __);
}


/// Adds pattern-matching-related methods to [BookDeletionEvent].
extension BookDeletionEventPatterns on BookDeletionEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _BookDeletion$LoadEvent value)?  load,TResult Function( _BookDeletion$DeleteEvent value)?  delete,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookDeletion$LoadEvent() when load != null:
return load(_that);case _BookDeletion$DeleteEvent() when delete != null:
return delete(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _BookDeletion$LoadEvent value)  load,required TResult Function( _BookDeletion$DeleteEvent value)  delete,}){
final _that = this;
switch (_that) {
case _BookDeletion$LoadEvent():
return load(_that);case _BookDeletion$DeleteEvent():
return delete(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _BookDeletion$LoadEvent value)?  load,TResult? Function( _BookDeletion$DeleteEvent value)?  delete,}){
final _that = this;
switch (_that) {
case _BookDeletion$LoadEvent() when load != null:
return load(_that);case _BookDeletion$DeleteEvent() when delete != null:
return delete(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  load,TResult Function()?  delete,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookDeletion$LoadEvent() when load != null:
return load();case _BookDeletion$DeleteEvent() when delete != null:
return delete();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  load,required TResult Function()  delete,}) {final _that = this;
switch (_that) {
case _BookDeletion$LoadEvent():
return load();case _BookDeletion$DeleteEvent():
return delete();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  load,TResult? Function()?  delete,}) {final _that = this;
switch (_that) {
case _BookDeletion$LoadEvent() when load != null:
return load();case _BookDeletion$DeleteEvent() when delete != null:
return delete();case _:
  return null;

}
}

}

/// @nodoc


class _BookDeletion$LoadEvent implements BookDeletionEvent {
  const _BookDeletion$LoadEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookDeletion$LoadEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BookDeletionEvent.load()';
}


}




/// @nodoc


class _BookDeletion$DeleteEvent implements BookDeletionEvent {
  const _BookDeletion$DeleteEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookDeletion$DeleteEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BookDeletionEvent.delete()';
}


}




/// @nodoc
mixin _$BookDeletionData {

/// `null` until counted.
 BookLosses? get losses;/// Why the last count or deletion failed; with [losses] it is the deletion that did.
 Object? get error;/// The book is deleted.
 bool get deleted;
/// Create a copy of BookDeletionData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookDeletionDataCopyWith<BookDeletionData> get copyWith => _$BookDeletionDataCopyWithImpl<BookDeletionData>(this as BookDeletionData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookDeletionData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDeletionData&&(identical(other.losses, _this.losses) || other.losses == _this.losses)&&const DeepCollectionEquality().equals(other.error, _this.error)&&(identical(other.deleted, _this.deleted) || other.deleted == _this.deleted));
}


@override
int get hashCode {
  final _this = this as BookDeletionData;
  return Object.hash(runtimeType,_this.losses,const DeepCollectionEquality().hash(_this.error),_this.deleted);
}

@override
String toString() {
  final _this = this as BookDeletionData;
  return 'BookDeletionData(losses: ${_this.losses}, error: ${_this.error}, deleted: ${_this.deleted})';
}


}

/// @nodoc
abstract mixin class $BookDeletionDataCopyWith<$Res>  {
  factory $BookDeletionDataCopyWith(BookDeletionData value, $Res Function(BookDeletionData) _then) = _$BookDeletionDataCopyWithImpl;
@useResult
$Res call({
 BookLosses? losses, Object? error, bool deleted
});




}
/// @nodoc
class _$BookDeletionDataCopyWithImpl<$Res>
    implements $BookDeletionDataCopyWith<$Res> {
  _$BookDeletionDataCopyWithImpl(this._self, this._then);

  final BookDeletionData _self;
  final $Res Function(BookDeletionData) _then;

/// Create a copy of BookDeletionData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? losses = freezed,Object? error = freezed,Object? deleted = null,}) {
  return _then(BookDeletionData(
losses: freezed == losses ? _self.losses : losses // ignore: cast_nullable_to_non_nullable
as BookLosses?,error: freezed == error ? _self.error : error ,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BookDeletionData].
extension BookDeletionDataPatterns on BookDeletionData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookDeletionData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookDeletionData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookDeletionData value)  $default,){
final _that = this;
switch (_that) {
case _BookDeletionData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookDeletionData value)?  $default,){
final _that = this;
switch (_that) {
case _BookDeletionData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( BookLosses? losses,  Object? error,  bool deleted)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookDeletionData() when $default != null:
return $default(_that.losses,_that.error,_that.deleted);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( BookLosses? losses,  Object? error,  bool deleted)  $default,) {final _that = this;
switch (_that) {
case _BookDeletionData():
return $default(_that.losses,_that.error,_that.deleted);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( BookLosses? losses,  Object? error,  bool deleted)?  $default,) {final _that = this;
switch (_that) {
case _BookDeletionData() when $default != null:
return $default(_that.losses,_that.error,_that.deleted);case _:
  return null;

}
}

}

/// @nodoc


class _BookDeletionData implements BookDeletionData {
  const _BookDeletionData({required this.losses, required this.error, required this.deleted});
  

/// `null` until counted.
@override final  BookLosses? losses;
/// Why the last count or deletion failed; with [losses] it is the deletion that did.
@override final  Object? error;
/// The book is deleted.
@override final  bool deleted;

/// Create a copy of BookDeletionData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookDeletionDataCopyWith<_BookDeletionData> get copyWith => __$BookDeletionDataCopyWithImpl<_BookDeletionData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookDeletionData&&(identical(other.losses, losses) || other.losses == losses)&&const DeepCollectionEquality().equals(other.error, error)&&(identical(other.deleted, deleted) || other.deleted == deleted));
}


@override
int get hashCode {
    return Object.hash(runtimeType,losses,const DeepCollectionEquality().hash(error),deleted);
}

@override
String toString() {
    return 'BookDeletionData(losses: $losses, error: $error, deleted: $deleted)';
}


}

/// @nodoc
abstract mixin class _$BookDeletionDataCopyWith<$Res> implements $BookDeletionDataCopyWith<$Res> {
  factory _$BookDeletionDataCopyWith(_BookDeletionData value, $Res Function(_BookDeletionData) _then) = __$BookDeletionDataCopyWithImpl;
@override @useResult
$Res call({
 BookLosses? losses, Object? error, bool deleted
});




}
/// @nodoc
class __$BookDeletionDataCopyWithImpl<$Res>
    implements _$BookDeletionDataCopyWith<$Res> {
  __$BookDeletionDataCopyWithImpl(this._self, this._then);

  final _BookDeletionData _self;
  final $Res Function(_BookDeletionData) _then;

/// Create a copy of BookDeletionData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? losses = freezed,Object? error = freezed,Object? deleted = null,}) {
  return _then(_BookDeletionData(
losses: freezed == losses ? _self.losses : losses // ignore: cast_nullable_to_non_nullable
as BookLosses?,error: freezed == error ? _self.error : error ,deleted: null == deleted ? _self.deleted : deleted // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$BookDeletionState {

 BookDeletionData get data;
/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookDeletionStateCopyWith<BookDeletionState> get copyWith => _$BookDeletionStateCopyWithImpl<BookDeletionState>(this as BookDeletionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BookDeletionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDeletionState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as BookDeletionState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as BookDeletionState;
  return 'BookDeletionState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $BookDeletionStateCopyWith<$Res>  {
  factory $BookDeletionStateCopyWith(BookDeletionState value, $Res Function(BookDeletionState) _then) = _$BookDeletionStateCopyWithImpl;
@useResult
$Res call({
 BookDeletionData data
});


$BookDeletionDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookDeletionStateCopyWithImpl<$Res>
    implements $BookDeletionStateCopyWith<$Res> {
  _$BookDeletionStateCopyWithImpl(this._self, this._then);

  final BookDeletionState _self;
  final $Res Function(BookDeletionState) _then;

/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(_self.copyWith(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookDeletionData,
  ));
}
/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookDeletionDataCopyWith<$Res> get data {
  
  return $BookDeletionDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [BookDeletionState].
extension BookDeletionStatePatterns on BookDeletionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BookDeletion$IdleState value)?  idle,TResult Function( BookDeletion$ProcessingState value)?  processing,TResult Function( BookDeletion$SuccessfulState value)?  successful,TResult Function( BookDeletion$ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BookDeletion$IdleState() when idle != null:
return idle(_that);case BookDeletion$ProcessingState() when processing != null:
return processing(_that);case BookDeletion$SuccessfulState() when successful != null:
return successful(_that);case BookDeletion$ErrorState() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BookDeletion$IdleState value)  idle,required TResult Function( BookDeletion$ProcessingState value)  processing,required TResult Function( BookDeletion$SuccessfulState value)  successful,required TResult Function( BookDeletion$ErrorState value)  error,}){
final _that = this;
switch (_that) {
case BookDeletion$IdleState():
return idle(_that);case BookDeletion$ProcessingState():
return processing(_that);case BookDeletion$SuccessfulState():
return successful(_that);case BookDeletion$ErrorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BookDeletion$IdleState value)?  idle,TResult? Function( BookDeletion$ProcessingState value)?  processing,TResult? Function( BookDeletion$SuccessfulState value)?  successful,TResult? Function( BookDeletion$ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case BookDeletion$IdleState() when idle != null:
return idle(_that);case BookDeletion$ProcessingState() when processing != null:
return processing(_that);case BookDeletion$SuccessfulState() when successful != null:
return successful(_that);case BookDeletion$ErrorState() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( BookDeletionData data)?  idle,TResult Function( BookDeletionData data)?  processing,TResult Function( BookDeletionData data)?  successful,TResult Function( BookDeletionData data,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BookDeletion$IdleState() when idle != null:
return idle(_that.data);case BookDeletion$ProcessingState() when processing != null:
return processing(_that.data);case BookDeletion$SuccessfulState() when successful != null:
return successful(_that.data);case BookDeletion$ErrorState() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( BookDeletionData data)  idle,required TResult Function( BookDeletionData data)  processing,required TResult Function( BookDeletionData data)  successful,required TResult Function( BookDeletionData data,  Object error)  error,}) {final _that = this;
switch (_that) {
case BookDeletion$IdleState():
return idle(_that.data);case BookDeletion$ProcessingState():
return processing(_that.data);case BookDeletion$SuccessfulState():
return successful(_that.data);case BookDeletion$ErrorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( BookDeletionData data)?  idle,TResult? Function( BookDeletionData data)?  processing,TResult? Function( BookDeletionData data)?  successful,TResult? Function( BookDeletionData data,  Object error)?  error,}) {final _that = this;
switch (_that) {
case BookDeletion$IdleState() when idle != null:
return idle(_that.data);case BookDeletion$ProcessingState() when processing != null:
return processing(_that.data);case BookDeletion$SuccessfulState() when successful != null:
return successful(_that.data);case BookDeletion$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class BookDeletion$IdleState implements BookDeletionState {
  const BookDeletion$IdleState({required this.data});
  

@override final  BookDeletionData data;

/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookDeletion$IdleStateCopyWith<BookDeletion$IdleState> get copyWith => _$BookDeletion$IdleStateCopyWithImpl<BookDeletion$IdleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDeletion$IdleState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'BookDeletionState.idle(data: $data)';
}


}

/// @nodoc
abstract mixin class $BookDeletion$IdleStateCopyWith<$Res> implements $BookDeletionStateCopyWith<$Res> {
  factory $BookDeletion$IdleStateCopyWith(BookDeletion$IdleState value, $Res Function(BookDeletion$IdleState) _then) = _$BookDeletion$IdleStateCopyWithImpl;
@override @useResult
$Res call({
 BookDeletionData data
});


@override $BookDeletionDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookDeletion$IdleStateCopyWithImpl<$Res>
    implements $BookDeletion$IdleStateCopyWith<$Res> {
  _$BookDeletion$IdleStateCopyWithImpl(this._self, this._then);

  final BookDeletion$IdleState _self;
  final $Res Function(BookDeletion$IdleState) _then;

/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(BookDeletion$IdleState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookDeletionData,
  ));
}

/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookDeletionDataCopyWith<$Res> get data {
  
  return $BookDeletionDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class BookDeletion$ProcessingState implements BookDeletionState {
  const BookDeletion$ProcessingState({required this.data});
  

@override final  BookDeletionData data;

/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookDeletion$ProcessingStateCopyWith<BookDeletion$ProcessingState> get copyWith => _$BookDeletion$ProcessingStateCopyWithImpl<BookDeletion$ProcessingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDeletion$ProcessingState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'BookDeletionState.processing(data: $data)';
}


}

/// @nodoc
abstract mixin class $BookDeletion$ProcessingStateCopyWith<$Res> implements $BookDeletionStateCopyWith<$Res> {
  factory $BookDeletion$ProcessingStateCopyWith(BookDeletion$ProcessingState value, $Res Function(BookDeletion$ProcessingState) _then) = _$BookDeletion$ProcessingStateCopyWithImpl;
@override @useResult
$Res call({
 BookDeletionData data
});


@override $BookDeletionDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookDeletion$ProcessingStateCopyWithImpl<$Res>
    implements $BookDeletion$ProcessingStateCopyWith<$Res> {
  _$BookDeletion$ProcessingStateCopyWithImpl(this._self, this._then);

  final BookDeletion$ProcessingState _self;
  final $Res Function(BookDeletion$ProcessingState) _then;

/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(BookDeletion$ProcessingState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookDeletionData,
  ));
}

/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookDeletionDataCopyWith<$Res> get data {
  
  return $BookDeletionDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class BookDeletion$SuccessfulState implements BookDeletionState {
  const BookDeletion$SuccessfulState({required this.data});
  

@override final  BookDeletionData data;

/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookDeletion$SuccessfulStateCopyWith<BookDeletion$SuccessfulState> get copyWith => _$BookDeletion$SuccessfulStateCopyWithImpl<BookDeletion$SuccessfulState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDeletion$SuccessfulState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'BookDeletionState.successful(data: $data)';
}


}

/// @nodoc
abstract mixin class $BookDeletion$SuccessfulStateCopyWith<$Res> implements $BookDeletionStateCopyWith<$Res> {
  factory $BookDeletion$SuccessfulStateCopyWith(BookDeletion$SuccessfulState value, $Res Function(BookDeletion$SuccessfulState) _then) = _$BookDeletion$SuccessfulStateCopyWithImpl;
@override @useResult
$Res call({
 BookDeletionData data
});


@override $BookDeletionDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookDeletion$SuccessfulStateCopyWithImpl<$Res>
    implements $BookDeletion$SuccessfulStateCopyWith<$Res> {
  _$BookDeletion$SuccessfulStateCopyWithImpl(this._self, this._then);

  final BookDeletion$SuccessfulState _self;
  final $Res Function(BookDeletion$SuccessfulState) _then;

/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(BookDeletion$SuccessfulState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookDeletionData,
  ));
}

/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookDeletionDataCopyWith<$Res> get data {
  
  return $BookDeletionDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class BookDeletion$ErrorState implements BookDeletionState {
  const BookDeletion$ErrorState({required this.data, required this.error});
  

@override final  BookDeletionData data;
 final  Object error;

/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookDeletion$ErrorStateCopyWith<BookDeletion$ErrorState> get copyWith => _$BookDeletion$ErrorStateCopyWithImpl<BookDeletion$ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BookDeletion$ErrorState&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'BookDeletionState.error(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class $BookDeletion$ErrorStateCopyWith<$Res> implements $BookDeletionStateCopyWith<$Res> {
  factory $BookDeletion$ErrorStateCopyWith(BookDeletion$ErrorState value, $Res Function(BookDeletion$ErrorState) _then) = _$BookDeletion$ErrorStateCopyWithImpl;
@override @useResult
$Res call({
 BookDeletionData data, Object error
});


@override $BookDeletionDataCopyWith<$Res> get data;

}
/// @nodoc
class _$BookDeletion$ErrorStateCopyWithImpl<$Res>
    implements $BookDeletion$ErrorStateCopyWith<$Res> {
  _$BookDeletion$ErrorStateCopyWithImpl(this._self, this._then);

  final BookDeletion$ErrorState _self;
  final $Res Function(BookDeletion$ErrorState) _then;

/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? error = null,}) {
  return _then(BookDeletion$ErrorState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as BookDeletionData,error: null == error ? _self.error : error ,
  ));
}

/// Create a copy of BookDeletionState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookDeletionDataCopyWith<$Res> get data {
  
  return $BookDeletionDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
