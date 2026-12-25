// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'listening_bloc.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ListeningEvent {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ListeningEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListeningEvent()';
}


}

/// @nodoc
class $ListeningEventCopyWith<$Res>  {
$ListeningEventCopyWith(ListeningEvent _, $Res Function(ListeningEvent) __);
}


/// Adds pattern-matching-related methods to [ListeningEvent].
extension ListeningEventPatterns on ListeningEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( _Listening$OpenEvent value)?  open,TResult Function( _Listening$PlayEvent value)?  play,TResult Function( _Listening$PauseEvent value)?  pause,TResult Function( _Listening$WaitForWritingEvent value)?  waitForWriting,TResult Function( _Listening$WrittenEvent value)?  written,TResult Function( _Listening$NextSentenceEvent value)?  nextSentence,TResult Function( _Listening$PreviousSentenceEvent value)?  previousSentence,TResult Function( _Listening$NextParagraphEvent value)?  nextParagraph,TResult Function( _Listening$PreviousParagraphEvent value)?  previousParagraph,TResult Function( _Listening$JumpToEvent value)?  jumpTo,TResult Function( _Listening$SpeedChangedEvent value)?  speedChanged,TResult Function( _Listening$VoiceChangedEvent value)?  voiceChanged,TResult Function( _Listening$DefaultVoiceChangedEvent value)?  defaultVoiceChanged,TResult Function( _Listening$DetailsChangedEvent value)?  detailsChanged,TResult Function( _Listening$VoicesChangedEvent value)?  voicesChanged,TResult Function( _Listening$SleepTimerSetEvent value)?  sleepTimerSet,TResult Function( _Listening$CloseEvent value)?  close,TResult Function( _Listening$NarratedEvent value)?  narrated,TResult Function( _Listening$LengthHeardEvent value)?  lengthHeard,TResult Function( _Listening$ButtonPressedEvent value)?  buttonPressed,TResult Function( _Listening$InterruptedEvent value)?  interrupted,TResult Function( _Listening$SleepDueEvent value)?  sleepDue,required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Listening$OpenEvent() when open != null:
return open(_that);case _Listening$PlayEvent() when play != null:
return play(_that);case _Listening$PauseEvent() when pause != null:
return pause(_that);case _Listening$WaitForWritingEvent() when waitForWriting != null:
return waitForWriting(_that);case _Listening$WrittenEvent() when written != null:
return written(_that);case _Listening$NextSentenceEvent() when nextSentence != null:
return nextSentence(_that);case _Listening$PreviousSentenceEvent() when previousSentence != null:
return previousSentence(_that);case _Listening$NextParagraphEvent() when nextParagraph != null:
return nextParagraph(_that);case _Listening$PreviousParagraphEvent() when previousParagraph != null:
return previousParagraph(_that);case _Listening$JumpToEvent() when jumpTo != null:
return jumpTo(_that);case _Listening$SpeedChangedEvent() when speedChanged != null:
return speedChanged(_that);case _Listening$VoiceChangedEvent() when voiceChanged != null:
return voiceChanged(_that);case _Listening$DefaultVoiceChangedEvent() when defaultVoiceChanged != null:
return defaultVoiceChanged(_that);case _Listening$DetailsChangedEvent() when detailsChanged != null:
return detailsChanged(_that);case _Listening$VoicesChangedEvent() when voicesChanged != null:
return voicesChanged(_that);case _Listening$SleepTimerSetEvent() when sleepTimerSet != null:
return sleepTimerSet(_that);case _Listening$CloseEvent() when close != null:
return close(_that);case _Listening$NarratedEvent() when narrated != null:
return narrated(_that);case _Listening$LengthHeardEvent() when lengthHeard != null:
return lengthHeard(_that);case _Listening$ButtonPressedEvent() when buttonPressed != null:
return buttonPressed(_that);case _Listening$InterruptedEvent() when interrupted != null:
return interrupted(_that);case _Listening$SleepDueEvent() when sleepDue != null:
return sleepDue(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( _Listening$OpenEvent value)  open,required TResult Function( _Listening$PlayEvent value)  play,required TResult Function( _Listening$PauseEvent value)  pause,required TResult Function( _Listening$WaitForWritingEvent value)  waitForWriting,required TResult Function( _Listening$WrittenEvent value)  written,required TResult Function( _Listening$NextSentenceEvent value)  nextSentence,required TResult Function( _Listening$PreviousSentenceEvent value)  previousSentence,required TResult Function( _Listening$NextParagraphEvent value)  nextParagraph,required TResult Function( _Listening$PreviousParagraphEvent value)  previousParagraph,required TResult Function( _Listening$JumpToEvent value)  jumpTo,required TResult Function( _Listening$SpeedChangedEvent value)  speedChanged,required TResult Function( _Listening$VoiceChangedEvent value)  voiceChanged,required TResult Function( _Listening$DefaultVoiceChangedEvent value)  defaultVoiceChanged,required TResult Function( _Listening$DetailsChangedEvent value)  detailsChanged,required TResult Function( _Listening$VoicesChangedEvent value)  voicesChanged,required TResult Function( _Listening$SleepTimerSetEvent value)  sleepTimerSet,required TResult Function( _Listening$CloseEvent value)  close,required TResult Function( _Listening$NarratedEvent value)  narrated,required TResult Function( _Listening$LengthHeardEvent value)  lengthHeard,required TResult Function( _Listening$ButtonPressedEvent value)  buttonPressed,required TResult Function( _Listening$InterruptedEvent value)  interrupted,required TResult Function( _Listening$SleepDueEvent value)  sleepDue,}){
final _that = this;
switch (_that) {
case _Listening$OpenEvent():
return open(_that);case _Listening$PlayEvent():
return play(_that);case _Listening$PauseEvent():
return pause(_that);case _Listening$WaitForWritingEvent():
return waitForWriting(_that);case _Listening$WrittenEvent():
return written(_that);case _Listening$NextSentenceEvent():
return nextSentence(_that);case _Listening$PreviousSentenceEvent():
return previousSentence(_that);case _Listening$NextParagraphEvent():
return nextParagraph(_that);case _Listening$PreviousParagraphEvent():
return previousParagraph(_that);case _Listening$JumpToEvent():
return jumpTo(_that);case _Listening$SpeedChangedEvent():
return speedChanged(_that);case _Listening$VoiceChangedEvent():
return voiceChanged(_that);case _Listening$DefaultVoiceChangedEvent():
return defaultVoiceChanged(_that);case _Listening$DetailsChangedEvent():
return detailsChanged(_that);case _Listening$VoicesChangedEvent():
return voicesChanged(_that);case _Listening$SleepTimerSetEvent():
return sleepTimerSet(_that);case _Listening$CloseEvent():
return close(_that);case _Listening$NarratedEvent():
return narrated(_that);case _Listening$LengthHeardEvent():
return lengthHeard(_that);case _Listening$ButtonPressedEvent():
return buttonPressed(_that);case _Listening$InterruptedEvent():
return interrupted(_that);case _Listening$SleepDueEvent():
return sleepDue(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( _Listening$OpenEvent value)?  open,TResult? Function( _Listening$PlayEvent value)?  play,TResult? Function( _Listening$PauseEvent value)?  pause,TResult? Function( _Listening$WaitForWritingEvent value)?  waitForWriting,TResult? Function( _Listening$WrittenEvent value)?  written,TResult? Function( _Listening$NextSentenceEvent value)?  nextSentence,TResult? Function( _Listening$PreviousSentenceEvent value)?  previousSentence,TResult? Function( _Listening$NextParagraphEvent value)?  nextParagraph,TResult? Function( _Listening$PreviousParagraphEvent value)?  previousParagraph,TResult? Function( _Listening$JumpToEvent value)?  jumpTo,TResult? Function( _Listening$SpeedChangedEvent value)?  speedChanged,TResult? Function( _Listening$VoiceChangedEvent value)?  voiceChanged,TResult? Function( _Listening$DefaultVoiceChangedEvent value)?  defaultVoiceChanged,TResult? Function( _Listening$DetailsChangedEvent value)?  detailsChanged,TResult? Function( _Listening$VoicesChangedEvent value)?  voicesChanged,TResult? Function( _Listening$SleepTimerSetEvent value)?  sleepTimerSet,TResult? Function( _Listening$CloseEvent value)?  close,TResult? Function( _Listening$NarratedEvent value)?  narrated,TResult? Function( _Listening$LengthHeardEvent value)?  lengthHeard,TResult? Function( _Listening$ButtonPressedEvent value)?  buttonPressed,TResult? Function( _Listening$InterruptedEvent value)?  interrupted,TResult? Function( _Listening$SleepDueEvent value)?  sleepDue,}){
final _that = this;
switch (_that) {
case _Listening$OpenEvent() when open != null:
return open(_that);case _Listening$PlayEvent() when play != null:
return play(_that);case _Listening$PauseEvent() when pause != null:
return pause(_that);case _Listening$WaitForWritingEvent() when waitForWriting != null:
return waitForWriting(_that);case _Listening$WrittenEvent() when written != null:
return written(_that);case _Listening$NextSentenceEvent() when nextSentence != null:
return nextSentence(_that);case _Listening$PreviousSentenceEvent() when previousSentence != null:
return previousSentence(_that);case _Listening$NextParagraphEvent() when nextParagraph != null:
return nextParagraph(_that);case _Listening$PreviousParagraphEvent() when previousParagraph != null:
return previousParagraph(_that);case _Listening$JumpToEvent() when jumpTo != null:
return jumpTo(_that);case _Listening$SpeedChangedEvent() when speedChanged != null:
return speedChanged(_that);case _Listening$VoiceChangedEvent() when voiceChanged != null:
return voiceChanged(_that);case _Listening$DefaultVoiceChangedEvent() when defaultVoiceChanged != null:
return defaultVoiceChanged(_that);case _Listening$DetailsChangedEvent() when detailsChanged != null:
return detailsChanged(_that);case _Listening$VoicesChangedEvent() when voicesChanged != null:
return voicesChanged(_that);case _Listening$SleepTimerSetEvent() when sleepTimerSet != null:
return sleepTimerSet(_that);case _Listening$CloseEvent() when close != null:
return close(_that);case _Listening$NarratedEvent() when narrated != null:
return narrated(_that);case _Listening$LengthHeardEvent() when lengthHeard != null:
return lengthHeard(_that);case _Listening$ButtonPressedEvent() when buttonPressed != null:
return buttonPressed(_that);case _Listening$InterruptedEvent() when interrupted != null:
return interrupted(_that);case _Listening$SleepDueEvent() when sleepDue != null:
return sleepDue(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int bookId,  int? sentence,  bool play)?  open,TResult Function()?  play,TResult Function()?  pause,TResult Function()?  waitForWriting,TResult Function()?  written,TResult Function()?  nextSentence,TResult Function()?  previousSentence,TResult Function()?  nextParagraph,TResult Function()?  previousParagraph,TResult Function( int sentence)?  jumpTo,TResult Function( double speed)?  speedChanged,TResult Function( int voice)?  voiceChanged,TResult Function( int voice)?  defaultVoiceChanged,TResult Function( int bookId,  String title,  String language,  int voice,  bool usesDefaultVoice)?  detailsChanged,TResult Function( String? directory)?  voicesChanged,TResult Function( SleepTimer? timer)?  sleepTimerSet,TResult Function( int? bookId)?  close,TResult Function()?  narrated,TResult Function( int sentence,  Duration length)?  lengthHeard,TResult Function( MediaButton button)?  buttonPressed,TResult Function( SoundInterruption interruption)?  interrupted,TResult Function()?  sleepDue,required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Listening$OpenEvent() when open != null:
return open(_that.bookId,_that.sentence,_that.play);case _Listening$PlayEvent() when play != null:
return play();case _Listening$PauseEvent() when pause != null:
return pause();case _Listening$WaitForWritingEvent() when waitForWriting != null:
return waitForWriting();case _Listening$WrittenEvent() when written != null:
return written();case _Listening$NextSentenceEvent() when nextSentence != null:
return nextSentence();case _Listening$PreviousSentenceEvent() when previousSentence != null:
return previousSentence();case _Listening$NextParagraphEvent() when nextParagraph != null:
return nextParagraph();case _Listening$PreviousParagraphEvent() when previousParagraph != null:
return previousParagraph();case _Listening$JumpToEvent() when jumpTo != null:
return jumpTo(_that.sentence);case _Listening$SpeedChangedEvent() when speedChanged != null:
return speedChanged(_that.speed);case _Listening$VoiceChangedEvent() when voiceChanged != null:
return voiceChanged(_that.voice);case _Listening$DefaultVoiceChangedEvent() when defaultVoiceChanged != null:
return defaultVoiceChanged(_that.voice);case _Listening$DetailsChangedEvent() when detailsChanged != null:
return detailsChanged(_that.bookId,_that.title,_that.language,_that.voice,_that.usesDefaultVoice);case _Listening$VoicesChangedEvent() when voicesChanged != null:
return voicesChanged(_that.directory);case _Listening$SleepTimerSetEvent() when sleepTimerSet != null:
return sleepTimerSet(_that.timer);case _Listening$CloseEvent() when close != null:
return close(_that.bookId);case _Listening$NarratedEvent() when narrated != null:
return narrated();case _Listening$LengthHeardEvent() when lengthHeard != null:
return lengthHeard(_that.sentence,_that.length);case _Listening$ButtonPressedEvent() when buttonPressed != null:
return buttonPressed(_that.button);case _Listening$InterruptedEvent() when interrupted != null:
return interrupted(_that.interruption);case _Listening$SleepDueEvent() when sleepDue != null:
return sleepDue();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int bookId,  int? sentence,  bool play)  open,required TResult Function()  play,required TResult Function()  pause,required TResult Function()  waitForWriting,required TResult Function()  written,required TResult Function()  nextSentence,required TResult Function()  previousSentence,required TResult Function()  nextParagraph,required TResult Function()  previousParagraph,required TResult Function( int sentence)  jumpTo,required TResult Function( double speed)  speedChanged,required TResult Function( int voice)  voiceChanged,required TResult Function( int voice)  defaultVoiceChanged,required TResult Function( int bookId,  String title,  String language,  int voice,  bool usesDefaultVoice)  detailsChanged,required TResult Function( String? directory)  voicesChanged,required TResult Function( SleepTimer? timer)  sleepTimerSet,required TResult Function( int? bookId)  close,required TResult Function()  narrated,required TResult Function( int sentence,  Duration length)  lengthHeard,required TResult Function( MediaButton button)  buttonPressed,required TResult Function( SoundInterruption interruption)  interrupted,required TResult Function()  sleepDue,}) {final _that = this;
switch (_that) {
case _Listening$OpenEvent():
return open(_that.bookId,_that.sentence,_that.play);case _Listening$PlayEvent():
return play();case _Listening$PauseEvent():
return pause();case _Listening$WaitForWritingEvent():
return waitForWriting();case _Listening$WrittenEvent():
return written();case _Listening$NextSentenceEvent():
return nextSentence();case _Listening$PreviousSentenceEvent():
return previousSentence();case _Listening$NextParagraphEvent():
return nextParagraph();case _Listening$PreviousParagraphEvent():
return previousParagraph();case _Listening$JumpToEvent():
return jumpTo(_that.sentence);case _Listening$SpeedChangedEvent():
return speedChanged(_that.speed);case _Listening$VoiceChangedEvent():
return voiceChanged(_that.voice);case _Listening$DefaultVoiceChangedEvent():
return defaultVoiceChanged(_that.voice);case _Listening$DetailsChangedEvent():
return detailsChanged(_that.bookId,_that.title,_that.language,_that.voice,_that.usesDefaultVoice);case _Listening$VoicesChangedEvent():
return voicesChanged(_that.directory);case _Listening$SleepTimerSetEvent():
return sleepTimerSet(_that.timer);case _Listening$CloseEvent():
return close(_that.bookId);case _Listening$NarratedEvent():
return narrated();case _Listening$LengthHeardEvent():
return lengthHeard(_that.sentence,_that.length);case _Listening$ButtonPressedEvent():
return buttonPressed(_that.button);case _Listening$InterruptedEvent():
return interrupted(_that.interruption);case _Listening$SleepDueEvent():
return sleepDue();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int bookId,  int? sentence,  bool play)?  open,TResult? Function()?  play,TResult? Function()?  pause,TResult? Function()?  waitForWriting,TResult? Function()?  written,TResult? Function()?  nextSentence,TResult? Function()?  previousSentence,TResult? Function()?  nextParagraph,TResult? Function()?  previousParagraph,TResult? Function( int sentence)?  jumpTo,TResult? Function( double speed)?  speedChanged,TResult? Function( int voice)?  voiceChanged,TResult? Function( int voice)?  defaultVoiceChanged,TResult? Function( int bookId,  String title,  String language,  int voice,  bool usesDefaultVoice)?  detailsChanged,TResult? Function( String? directory)?  voicesChanged,TResult? Function( SleepTimer? timer)?  sleepTimerSet,TResult? Function( int? bookId)?  close,TResult? Function()?  narrated,TResult? Function( int sentence,  Duration length)?  lengthHeard,TResult? Function( MediaButton button)?  buttonPressed,TResult? Function( SoundInterruption interruption)?  interrupted,TResult? Function()?  sleepDue,}) {final _that = this;
switch (_that) {
case _Listening$OpenEvent() when open != null:
return open(_that.bookId,_that.sentence,_that.play);case _Listening$PlayEvent() when play != null:
return play();case _Listening$PauseEvent() when pause != null:
return pause();case _Listening$WaitForWritingEvent() when waitForWriting != null:
return waitForWriting();case _Listening$WrittenEvent() when written != null:
return written();case _Listening$NextSentenceEvent() when nextSentence != null:
return nextSentence();case _Listening$PreviousSentenceEvent() when previousSentence != null:
return previousSentence();case _Listening$NextParagraphEvent() when nextParagraph != null:
return nextParagraph();case _Listening$PreviousParagraphEvent() when previousParagraph != null:
return previousParagraph();case _Listening$JumpToEvent() when jumpTo != null:
return jumpTo(_that.sentence);case _Listening$SpeedChangedEvent() when speedChanged != null:
return speedChanged(_that.speed);case _Listening$VoiceChangedEvent() when voiceChanged != null:
return voiceChanged(_that.voice);case _Listening$DefaultVoiceChangedEvent() when defaultVoiceChanged != null:
return defaultVoiceChanged(_that.voice);case _Listening$DetailsChangedEvent() when detailsChanged != null:
return detailsChanged(_that.bookId,_that.title,_that.language,_that.voice,_that.usesDefaultVoice);case _Listening$VoicesChangedEvent() when voicesChanged != null:
return voicesChanged(_that.directory);case _Listening$SleepTimerSetEvent() when sleepTimerSet != null:
return sleepTimerSet(_that.timer);case _Listening$CloseEvent() when close != null:
return close(_that.bookId);case _Listening$NarratedEvent() when narrated != null:
return narrated();case _Listening$LengthHeardEvent() when lengthHeard != null:
return lengthHeard(_that.sentence,_that.length);case _Listening$ButtonPressedEvent() when buttonPressed != null:
return buttonPressed(_that.button);case _Listening$InterruptedEvent() when interrupted != null:
return interrupted(_that.interruption);case _Listening$SleepDueEvent() when sleepDue != null:
return sleepDue();case _:
  return null;

}
}

}

/// @nodoc


class _Listening$OpenEvent implements ListeningEvent {
  const _Listening$OpenEvent(this.bookId, {this.sentence, this.play = false});
  

 final  int bookId;
 final  int? sentence;
@JsonKey() final  bool play;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Listening$OpenEventCopyWith<_Listening$OpenEvent> get copyWith => __$Listening$OpenEventCopyWithImpl<_Listening$OpenEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$OpenEvent&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.sentence, sentence) || other.sentence == sentence)&&(identical(other.play, play) || other.play == play));
}


@override
int get hashCode {
    return Object.hash(runtimeType,bookId,sentence,play);
}

@override
String toString() {
    return 'ListeningEvent.open(bookId: $bookId, sentence: $sentence, play: $play)';
}


}

/// @nodoc
abstract mixin class _$Listening$OpenEventCopyWith<$Res> implements $ListeningEventCopyWith<$Res> {
  factory _$Listening$OpenEventCopyWith(_Listening$OpenEvent value, $Res Function(_Listening$OpenEvent) _then) = __$Listening$OpenEventCopyWithImpl;
@useResult
$Res call({
 int bookId, int? sentence, bool play
});




}
/// @nodoc
class __$Listening$OpenEventCopyWithImpl<$Res>
    implements _$Listening$OpenEventCopyWith<$Res> {
  __$Listening$OpenEventCopyWithImpl(this._self, this._then);

  final _Listening$OpenEvent _self;
  final $Res Function(_Listening$OpenEvent) _then;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? bookId = null,Object? sentence = freezed,Object? play = null,}) {
  return _then(_Listening$OpenEvent(
null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as int,sentence: freezed == sentence ? _self.sentence : sentence // ignore: cast_nullable_to_non_nullable
as int?,play: null == play ? _self.play : play // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _Listening$PlayEvent implements ListeningEvent {
  const _Listening$PlayEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$PlayEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListeningEvent.play()';
}


}




/// @nodoc


class _Listening$PauseEvent implements ListeningEvent {
  const _Listening$PauseEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$PauseEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListeningEvent.pause()';
}


}




/// @nodoc


class _Listening$WaitForWritingEvent implements ListeningEvent {
  const _Listening$WaitForWritingEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$WaitForWritingEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListeningEvent.waitForWriting()';
}


}




/// @nodoc


class _Listening$WrittenEvent implements ListeningEvent {
  const _Listening$WrittenEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$WrittenEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListeningEvent.written()';
}


}




/// @nodoc


class _Listening$NextSentenceEvent implements ListeningEvent {
  const _Listening$NextSentenceEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$NextSentenceEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListeningEvent.nextSentence()';
}


}




/// @nodoc


class _Listening$PreviousSentenceEvent implements ListeningEvent {
  const _Listening$PreviousSentenceEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$PreviousSentenceEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListeningEvent.previousSentence()';
}


}




/// @nodoc


class _Listening$NextParagraphEvent implements ListeningEvent {
  const _Listening$NextParagraphEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$NextParagraphEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListeningEvent.nextParagraph()';
}


}




/// @nodoc


class _Listening$PreviousParagraphEvent implements ListeningEvent {
  const _Listening$PreviousParagraphEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$PreviousParagraphEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListeningEvent.previousParagraph()';
}


}




/// @nodoc


class _Listening$JumpToEvent implements ListeningEvent {
  const _Listening$JumpToEvent(this.sentence);
  

 final  int sentence;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Listening$JumpToEventCopyWith<_Listening$JumpToEvent> get copyWith => __$Listening$JumpToEventCopyWithImpl<_Listening$JumpToEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$JumpToEvent&&(identical(other.sentence, sentence) || other.sentence == sentence));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sentence);
}

@override
String toString() {
    return 'ListeningEvent.jumpTo(sentence: $sentence)';
}


}

/// @nodoc
abstract mixin class _$Listening$JumpToEventCopyWith<$Res> implements $ListeningEventCopyWith<$Res> {
  factory _$Listening$JumpToEventCopyWith(_Listening$JumpToEvent value, $Res Function(_Listening$JumpToEvent) _then) = __$Listening$JumpToEventCopyWithImpl;
@useResult
$Res call({
 int sentence
});




}
/// @nodoc
class __$Listening$JumpToEventCopyWithImpl<$Res>
    implements _$Listening$JumpToEventCopyWith<$Res> {
  __$Listening$JumpToEventCopyWithImpl(this._self, this._then);

  final _Listening$JumpToEvent _self;
  final $Res Function(_Listening$JumpToEvent) _then;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sentence = null,}) {
  return _then(_Listening$JumpToEvent(
null == sentence ? _self.sentence : sentence // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _Listening$SpeedChangedEvent implements ListeningEvent {
  const _Listening$SpeedChangedEvent(this.speed);
  

 final  double speed;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Listening$SpeedChangedEventCopyWith<_Listening$SpeedChangedEvent> get copyWith => __$Listening$SpeedChangedEventCopyWithImpl<_Listening$SpeedChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$SpeedChangedEvent&&(identical(other.speed, speed) || other.speed == speed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,speed);
}

@override
String toString() {
    return 'ListeningEvent.speedChanged(speed: $speed)';
}


}

/// @nodoc
abstract mixin class _$Listening$SpeedChangedEventCopyWith<$Res> implements $ListeningEventCopyWith<$Res> {
  factory _$Listening$SpeedChangedEventCopyWith(_Listening$SpeedChangedEvent value, $Res Function(_Listening$SpeedChangedEvent) _then) = __$Listening$SpeedChangedEventCopyWithImpl;
@useResult
$Res call({
 double speed
});




}
/// @nodoc
class __$Listening$SpeedChangedEventCopyWithImpl<$Res>
    implements _$Listening$SpeedChangedEventCopyWith<$Res> {
  __$Listening$SpeedChangedEventCopyWithImpl(this._self, this._then);

  final _Listening$SpeedChangedEvent _self;
  final $Res Function(_Listening$SpeedChangedEvent) _then;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? speed = null,}) {
  return _then(_Listening$SpeedChangedEvent(
null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

/// @nodoc


class _Listening$VoiceChangedEvent implements ListeningEvent {
  const _Listening$VoiceChangedEvent(this.voice);
  

 final  int voice;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Listening$VoiceChangedEventCopyWith<_Listening$VoiceChangedEvent> get copyWith => __$Listening$VoiceChangedEventCopyWithImpl<_Listening$VoiceChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$VoiceChangedEvent&&(identical(other.voice, voice) || other.voice == voice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,voice);
}

@override
String toString() {
    return 'ListeningEvent.voiceChanged(voice: $voice)';
}


}

/// @nodoc
abstract mixin class _$Listening$VoiceChangedEventCopyWith<$Res> implements $ListeningEventCopyWith<$Res> {
  factory _$Listening$VoiceChangedEventCopyWith(_Listening$VoiceChangedEvent value, $Res Function(_Listening$VoiceChangedEvent) _then) = __$Listening$VoiceChangedEventCopyWithImpl;
@useResult
$Res call({
 int voice
});




}
/// @nodoc
class __$Listening$VoiceChangedEventCopyWithImpl<$Res>
    implements _$Listening$VoiceChangedEventCopyWith<$Res> {
  __$Listening$VoiceChangedEventCopyWithImpl(this._self, this._then);

  final _Listening$VoiceChangedEvent _self;
  final $Res Function(_Listening$VoiceChangedEvent) _then;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? voice = null,}) {
  return _then(_Listening$VoiceChangedEvent(
null == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _Listening$DefaultVoiceChangedEvent implements ListeningEvent {
  const _Listening$DefaultVoiceChangedEvent(this.voice);
  

 final  int voice;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Listening$DefaultVoiceChangedEventCopyWith<_Listening$DefaultVoiceChangedEvent> get copyWith => __$Listening$DefaultVoiceChangedEventCopyWithImpl<_Listening$DefaultVoiceChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$DefaultVoiceChangedEvent&&(identical(other.voice, voice) || other.voice == voice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,voice);
}

@override
String toString() {
    return 'ListeningEvent.defaultVoiceChanged(voice: $voice)';
}


}

/// @nodoc
abstract mixin class _$Listening$DefaultVoiceChangedEventCopyWith<$Res> implements $ListeningEventCopyWith<$Res> {
  factory _$Listening$DefaultVoiceChangedEventCopyWith(_Listening$DefaultVoiceChangedEvent value, $Res Function(_Listening$DefaultVoiceChangedEvent) _then) = __$Listening$DefaultVoiceChangedEventCopyWithImpl;
@useResult
$Res call({
 int voice
});




}
/// @nodoc
class __$Listening$DefaultVoiceChangedEventCopyWithImpl<$Res>
    implements _$Listening$DefaultVoiceChangedEventCopyWith<$Res> {
  __$Listening$DefaultVoiceChangedEventCopyWithImpl(this._self, this._then);

  final _Listening$DefaultVoiceChangedEvent _self;
  final $Res Function(_Listening$DefaultVoiceChangedEvent) _then;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? voice = null,}) {
  return _then(_Listening$DefaultVoiceChangedEvent(
null == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class _Listening$DetailsChangedEvent implements ListeningEvent {
  const _Listening$DetailsChangedEvent(this.bookId, {required this.title, required this.language, required this.voice, required this.usesDefaultVoice});
  

 final  int bookId;
 final  String title;
 final  String language;
 final  int voice;
 final  bool usesDefaultVoice;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Listening$DetailsChangedEventCopyWith<_Listening$DetailsChangedEvent> get copyWith => __$Listening$DetailsChangedEventCopyWithImpl<_Listening$DetailsChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$DetailsChangedEvent&&(identical(other.bookId, bookId) || other.bookId == bookId)&&(identical(other.title, title) || other.title == title)&&(identical(other.language, language) || other.language == language)&&(identical(other.voice, voice) || other.voice == voice)&&(identical(other.usesDefaultVoice, usesDefaultVoice) || other.usesDefaultVoice == usesDefaultVoice));
}


@override
int get hashCode {
    return Object.hash(runtimeType,bookId,title,language,voice,usesDefaultVoice);
}

@override
String toString() {
    return 'ListeningEvent.detailsChanged(bookId: $bookId, title: $title, language: $language, voice: $voice, usesDefaultVoice: $usesDefaultVoice)';
}


}

/// @nodoc
abstract mixin class _$Listening$DetailsChangedEventCopyWith<$Res> implements $ListeningEventCopyWith<$Res> {
  factory _$Listening$DetailsChangedEventCopyWith(_Listening$DetailsChangedEvent value, $Res Function(_Listening$DetailsChangedEvent) _then) = __$Listening$DetailsChangedEventCopyWithImpl;
@useResult
$Res call({
 int bookId, String title, String language, int voice, bool usesDefaultVoice
});




}
/// @nodoc
class __$Listening$DetailsChangedEventCopyWithImpl<$Res>
    implements _$Listening$DetailsChangedEventCopyWith<$Res> {
  __$Listening$DetailsChangedEventCopyWithImpl(this._self, this._then);

  final _Listening$DetailsChangedEvent _self;
  final $Res Function(_Listening$DetailsChangedEvent) _then;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? bookId = null,Object? title = null,Object? language = null,Object? voice = null,Object? usesDefaultVoice = null,}) {
  return _then(_Listening$DetailsChangedEvent(
null == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,voice: null == voice ? _self.voice : voice // ignore: cast_nullable_to_non_nullable
as int,usesDefaultVoice: null == usesDefaultVoice ? _self.usesDefaultVoice : usesDefaultVoice // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc


class _Listening$VoicesChangedEvent implements ListeningEvent {
  const _Listening$VoicesChangedEvent(this.directory);
  

 final  String? directory;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Listening$VoicesChangedEventCopyWith<_Listening$VoicesChangedEvent> get copyWith => __$Listening$VoicesChangedEventCopyWithImpl<_Listening$VoicesChangedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$VoicesChangedEvent&&(identical(other.directory, directory) || other.directory == directory));
}


@override
int get hashCode {
    return Object.hash(runtimeType,directory);
}

@override
String toString() {
    return 'ListeningEvent.voicesChanged(directory: $directory)';
}


}

/// @nodoc
abstract mixin class _$Listening$VoicesChangedEventCopyWith<$Res> implements $ListeningEventCopyWith<$Res> {
  factory _$Listening$VoicesChangedEventCopyWith(_Listening$VoicesChangedEvent value, $Res Function(_Listening$VoicesChangedEvent) _then) = __$Listening$VoicesChangedEventCopyWithImpl;
@useResult
$Res call({
 String? directory
});




}
/// @nodoc
class __$Listening$VoicesChangedEventCopyWithImpl<$Res>
    implements _$Listening$VoicesChangedEventCopyWith<$Res> {
  __$Listening$VoicesChangedEventCopyWithImpl(this._self, this._then);

  final _Listening$VoicesChangedEvent _self;
  final $Res Function(_Listening$VoicesChangedEvent) _then;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? directory = freezed,}) {
  return _then(_Listening$VoicesChangedEvent(
freezed == directory ? _self.directory : directory // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class _Listening$SleepTimerSetEvent implements ListeningEvent {
  const _Listening$SleepTimerSetEvent(this.timer);
  

 final  SleepTimer? timer;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Listening$SleepTimerSetEventCopyWith<_Listening$SleepTimerSetEvent> get copyWith => __$Listening$SleepTimerSetEventCopyWithImpl<_Listening$SleepTimerSetEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$SleepTimerSetEvent&&(identical(other.timer, timer) || other.timer == timer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,timer);
}

@override
String toString() {
    return 'ListeningEvent.sleepTimerSet(timer: $timer)';
}


}

/// @nodoc
abstract mixin class _$Listening$SleepTimerSetEventCopyWith<$Res> implements $ListeningEventCopyWith<$Res> {
  factory _$Listening$SleepTimerSetEventCopyWith(_Listening$SleepTimerSetEvent value, $Res Function(_Listening$SleepTimerSetEvent) _then) = __$Listening$SleepTimerSetEventCopyWithImpl;
@useResult
$Res call({
 SleepTimer? timer
});




}
/// @nodoc
class __$Listening$SleepTimerSetEventCopyWithImpl<$Res>
    implements _$Listening$SleepTimerSetEventCopyWith<$Res> {
  __$Listening$SleepTimerSetEventCopyWithImpl(this._self, this._then);

  final _Listening$SleepTimerSetEvent _self;
  final $Res Function(_Listening$SleepTimerSetEvent) _then;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? timer = freezed,}) {
  return _then(_Listening$SleepTimerSetEvent(
freezed == timer ? _self.timer : timer // ignore: cast_nullable_to_non_nullable
as SleepTimer?,
  ));
}


}

/// @nodoc


class _Listening$CloseEvent implements ListeningEvent {
  const _Listening$CloseEvent({this.bookId});
  

 final  int? bookId;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Listening$CloseEventCopyWith<_Listening$CloseEvent> get copyWith => __$Listening$CloseEventCopyWithImpl<_Listening$CloseEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$CloseEvent&&(identical(other.bookId, bookId) || other.bookId == bookId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,bookId);
}

@override
String toString() {
    return 'ListeningEvent.close(bookId: $bookId)';
}


}

/// @nodoc
abstract mixin class _$Listening$CloseEventCopyWith<$Res> implements $ListeningEventCopyWith<$Res> {
  factory _$Listening$CloseEventCopyWith(_Listening$CloseEvent value, $Res Function(_Listening$CloseEvent) _then) = __$Listening$CloseEventCopyWithImpl;
@useResult
$Res call({
 int? bookId
});




}
/// @nodoc
class __$Listening$CloseEventCopyWithImpl<$Res>
    implements _$Listening$CloseEventCopyWith<$Res> {
  __$Listening$CloseEventCopyWithImpl(this._self, this._then);

  final _Listening$CloseEvent _self;
  final $Res Function(_Listening$CloseEvent) _then;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? bookId = freezed,}) {
  return _then(_Listening$CloseEvent(
bookId: freezed == bookId ? _self.bookId : bookId // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc


class _Listening$NarratedEvent implements ListeningEvent {
  const _Listening$NarratedEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$NarratedEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListeningEvent.narrated()';
}


}




/// @nodoc


class _Listening$LengthHeardEvent implements ListeningEvent {
  const _Listening$LengthHeardEvent(this.sentence, this.length);
  

 final  int sentence;
 final  Duration length;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Listening$LengthHeardEventCopyWith<_Listening$LengthHeardEvent> get copyWith => __$Listening$LengthHeardEventCopyWithImpl<_Listening$LengthHeardEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$LengthHeardEvent&&(identical(other.sentence, sentence) || other.sentence == sentence)&&(identical(other.length, length) || other.length == length));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sentence,length);
}

@override
String toString() {
    return 'ListeningEvent.lengthHeard(sentence: $sentence, length: $length)';
}


}

/// @nodoc
abstract mixin class _$Listening$LengthHeardEventCopyWith<$Res> implements $ListeningEventCopyWith<$Res> {
  factory _$Listening$LengthHeardEventCopyWith(_Listening$LengthHeardEvent value, $Res Function(_Listening$LengthHeardEvent) _then) = __$Listening$LengthHeardEventCopyWithImpl;
@useResult
$Res call({
 int sentence, Duration length
});




}
/// @nodoc
class __$Listening$LengthHeardEventCopyWithImpl<$Res>
    implements _$Listening$LengthHeardEventCopyWith<$Res> {
  __$Listening$LengthHeardEventCopyWithImpl(this._self, this._then);

  final _Listening$LengthHeardEvent _self;
  final $Res Function(_Listening$LengthHeardEvent) _then;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? sentence = null,Object? length = null,}) {
  return _then(_Listening$LengthHeardEvent(
null == sentence ? _self.sentence : sentence // ignore: cast_nullable_to_non_nullable
as int,null == length ? _self.length : length // ignore: cast_nullable_to_non_nullable
as Duration,
  ));
}


}

/// @nodoc


class _Listening$ButtonPressedEvent implements ListeningEvent {
  const _Listening$ButtonPressedEvent(this.button);
  

 final  MediaButton button;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Listening$ButtonPressedEventCopyWith<_Listening$ButtonPressedEvent> get copyWith => __$Listening$ButtonPressedEventCopyWithImpl<_Listening$ButtonPressedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$ButtonPressedEvent&&(identical(other.button, button) || other.button == button));
}


@override
int get hashCode {
    return Object.hash(runtimeType,button);
}

@override
String toString() {
    return 'ListeningEvent.buttonPressed(button: $button)';
}


}

/// @nodoc
abstract mixin class _$Listening$ButtonPressedEventCopyWith<$Res> implements $ListeningEventCopyWith<$Res> {
  factory _$Listening$ButtonPressedEventCopyWith(_Listening$ButtonPressedEvent value, $Res Function(_Listening$ButtonPressedEvent) _then) = __$Listening$ButtonPressedEventCopyWithImpl;
@useResult
$Res call({
 MediaButton button
});




}
/// @nodoc
class __$Listening$ButtonPressedEventCopyWithImpl<$Res>
    implements _$Listening$ButtonPressedEventCopyWith<$Res> {
  __$Listening$ButtonPressedEventCopyWithImpl(this._self, this._then);

  final _Listening$ButtonPressedEvent _self;
  final $Res Function(_Listening$ButtonPressedEvent) _then;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? button = null,}) {
  return _then(_Listening$ButtonPressedEvent(
null == button ? _self.button : button // ignore: cast_nullable_to_non_nullable
as MediaButton,
  ));
}


}

/// @nodoc


class _Listening$InterruptedEvent implements ListeningEvent {
  const _Listening$InterruptedEvent(this.interruption);
  

 final  SoundInterruption interruption;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$Listening$InterruptedEventCopyWith<_Listening$InterruptedEvent> get copyWith => __$Listening$InterruptedEventCopyWithImpl<_Listening$InterruptedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$InterruptedEvent&&(identical(other.interruption, interruption) || other.interruption == interruption));
}


@override
int get hashCode {
    return Object.hash(runtimeType,interruption);
}

@override
String toString() {
    return 'ListeningEvent.interrupted(interruption: $interruption)';
}


}

/// @nodoc
abstract mixin class _$Listening$InterruptedEventCopyWith<$Res> implements $ListeningEventCopyWith<$Res> {
  factory _$Listening$InterruptedEventCopyWith(_Listening$InterruptedEvent value, $Res Function(_Listening$InterruptedEvent) _then) = __$Listening$InterruptedEventCopyWithImpl;
@useResult
$Res call({
 SoundInterruption interruption
});




}
/// @nodoc
class __$Listening$InterruptedEventCopyWithImpl<$Res>
    implements _$Listening$InterruptedEventCopyWith<$Res> {
  __$Listening$InterruptedEventCopyWithImpl(this._self, this._then);

  final _Listening$InterruptedEvent _self;
  final $Res Function(_Listening$InterruptedEvent) _then;

/// Create a copy of ListeningEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? interruption = null,}) {
  return _then(_Listening$InterruptedEvent(
null == interruption ? _self.interruption : interruption // ignore: cast_nullable_to_non_nullable
as SoundInterruption,
  ));
}


}

/// @nodoc


class _Listening$SleepDueEvent implements ListeningEvent {
  const _Listening$SleepDueEvent();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Listening$SleepDueEvent);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'ListeningEvent.sleepDue()';
}


}




/// @nodoc
mixin _$ListeningData {

/// `null` when none is open.
 ListeningBook? get book;/// The sentence that is read, or will be.
 int get sentence; NarrationStatus get status;/// One for all books.
 double get speed;/// As it was chosen; `null` when it is off, and after it has stopped the voice.
 SleepTimer? get sleepTimer;/// How fast this voice reads at speed 1: an estimate that gets better with every sentence.
 double get lettersPerSecond;/// Whether the voices are on the device: without them nothing plays.
 bool get hasVoices;/// Whether a call has paused the voice, which goes on after it.
 bool get goesOnAfterCall;/// Whether the voice has paused for the listener to write, and goes on after that. Anything else
/// that plays or pauses ends this: it is what the listener wished last.
 bool get goesOnAfterWriting;/// Whether the narrator has been told to pause after this sentence.
 bool get pausesAfterSentence;/// Whether the book has played since it was opened, or waits for the end of a call to, and so is
/// on the lock screen.
 bool get onLockScreen;/// How often the listener has jumped while the voice was wanted. It begins later after a jump
/// than when it only waits for a sentence to be ready.
 int get jumps;
/// Create a copy of ListeningData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListeningDataCopyWith<ListeningData> get copyWith => _$ListeningDataCopyWithImpl<ListeningData>(this as ListeningData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ListeningData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListeningData&&(identical(other.book, _this.book) || other.book == _this.book)&&(identical(other.sentence, _this.sentence) || other.sentence == _this.sentence)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.speed, _this.speed) || other.speed == _this.speed)&&(identical(other.sleepTimer, _this.sleepTimer) || other.sleepTimer == _this.sleepTimer)&&(identical(other.lettersPerSecond, _this.lettersPerSecond) || other.lettersPerSecond == _this.lettersPerSecond)&&(identical(other.hasVoices, _this.hasVoices) || other.hasVoices == _this.hasVoices)&&(identical(other.goesOnAfterCall, _this.goesOnAfterCall) || other.goesOnAfterCall == _this.goesOnAfterCall)&&(identical(other.goesOnAfterWriting, _this.goesOnAfterWriting) || other.goesOnAfterWriting == _this.goesOnAfterWriting)&&(identical(other.pausesAfterSentence, _this.pausesAfterSentence) || other.pausesAfterSentence == _this.pausesAfterSentence)&&(identical(other.onLockScreen, _this.onLockScreen) || other.onLockScreen == _this.onLockScreen)&&(identical(other.jumps, _this.jumps) || other.jumps == _this.jumps));
}


@override
int get hashCode {
  final _this = this as ListeningData;
  return Object.hash(runtimeType,_this.book,_this.sentence,_this.status,_this.speed,_this.sleepTimer,_this.lettersPerSecond,_this.hasVoices,_this.goesOnAfterCall,_this.goesOnAfterWriting,_this.pausesAfterSentence,_this.onLockScreen,_this.jumps);
}

@override
String toString() {
  final _this = this as ListeningData;
  return 'ListeningData(book: ${_this.book}, sentence: ${_this.sentence}, status: ${_this.status}, speed: ${_this.speed}, sleepTimer: ${_this.sleepTimer}, lettersPerSecond: ${_this.lettersPerSecond}, hasVoices: ${_this.hasVoices}, goesOnAfterCall: ${_this.goesOnAfterCall}, goesOnAfterWriting: ${_this.goesOnAfterWriting}, pausesAfterSentence: ${_this.pausesAfterSentence}, onLockScreen: ${_this.onLockScreen}, jumps: ${_this.jumps})';
}


}

/// @nodoc
abstract mixin class $ListeningDataCopyWith<$Res>  {
  factory $ListeningDataCopyWith(ListeningData value, $Res Function(ListeningData) _then) = _$ListeningDataCopyWithImpl;
@useResult
$Res call({
 ListeningBook? book, int sentence, NarrationStatus status, double speed, SleepTimer? sleepTimer, double lettersPerSecond, bool hasVoices, bool goesOnAfterCall, bool goesOnAfterWriting, bool pausesAfterSentence, bool onLockScreen, int jumps
});




}
/// @nodoc
class _$ListeningDataCopyWithImpl<$Res>
    implements $ListeningDataCopyWith<$Res> {
  _$ListeningDataCopyWithImpl(this._self, this._then);

  final ListeningData _self;
  final $Res Function(ListeningData) _then;

/// Create a copy of ListeningData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? book = freezed,Object? sentence = null,Object? status = null,Object? speed = null,Object? sleepTimer = freezed,Object? lettersPerSecond = null,Object? hasVoices = null,Object? goesOnAfterCall = null,Object? goesOnAfterWriting = null,Object? pausesAfterSentence = null,Object? onLockScreen = null,Object? jumps = null,}) {
  return _then(ListeningData(
book: freezed == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as ListeningBook?,sentence: null == sentence ? _self.sentence : sentence // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NarrationStatus,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,sleepTimer: freezed == sleepTimer ? _self.sleepTimer : sleepTimer // ignore: cast_nullable_to_non_nullable
as SleepTimer?,lettersPerSecond: null == lettersPerSecond ? _self.lettersPerSecond : lettersPerSecond // ignore: cast_nullable_to_non_nullable
as double,hasVoices: null == hasVoices ? _self.hasVoices : hasVoices // ignore: cast_nullable_to_non_nullable
as bool,goesOnAfterCall: null == goesOnAfterCall ? _self.goesOnAfterCall : goesOnAfterCall // ignore: cast_nullable_to_non_nullable
as bool,goesOnAfterWriting: null == goesOnAfterWriting ? _self.goesOnAfterWriting : goesOnAfterWriting // ignore: cast_nullable_to_non_nullable
as bool,pausesAfterSentence: null == pausesAfterSentence ? _self.pausesAfterSentence : pausesAfterSentence // ignore: cast_nullable_to_non_nullable
as bool,onLockScreen: null == onLockScreen ? _self.onLockScreen : onLockScreen // ignore: cast_nullable_to_non_nullable
as bool,jumps: null == jumps ? _self.jumps : jumps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ListeningData].
extension ListeningDataPatterns on ListeningData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ListeningData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ListeningData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ListeningData value)  $default,){
final _that = this;
switch (_that) {
case _ListeningData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ListeningData value)?  $default,){
final _that = this;
switch (_that) {
case _ListeningData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ListeningBook? book,  int sentence,  NarrationStatus status,  double speed,  SleepTimer? sleepTimer,  double lettersPerSecond,  bool hasVoices,  bool goesOnAfterCall,  bool goesOnAfterWriting,  bool pausesAfterSentence,  bool onLockScreen,  int jumps)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ListeningData() when $default != null:
return $default(_that.book,_that.sentence,_that.status,_that.speed,_that.sleepTimer,_that.lettersPerSecond,_that.hasVoices,_that.goesOnAfterCall,_that.goesOnAfterWriting,_that.pausesAfterSentence,_that.onLockScreen,_that.jumps);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ListeningBook? book,  int sentence,  NarrationStatus status,  double speed,  SleepTimer? sleepTimer,  double lettersPerSecond,  bool hasVoices,  bool goesOnAfterCall,  bool goesOnAfterWriting,  bool pausesAfterSentence,  bool onLockScreen,  int jumps)  $default,) {final _that = this;
switch (_that) {
case _ListeningData():
return $default(_that.book,_that.sentence,_that.status,_that.speed,_that.sleepTimer,_that.lettersPerSecond,_that.hasVoices,_that.goesOnAfterCall,_that.goesOnAfterWriting,_that.pausesAfterSentence,_that.onLockScreen,_that.jumps);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ListeningBook? book,  int sentence,  NarrationStatus status,  double speed,  SleepTimer? sleepTimer,  double lettersPerSecond,  bool hasVoices,  bool goesOnAfterCall,  bool goesOnAfterWriting,  bool pausesAfterSentence,  bool onLockScreen,  int jumps)?  $default,) {final _that = this;
switch (_that) {
case _ListeningData() when $default != null:
return $default(_that.book,_that.sentence,_that.status,_that.speed,_that.sleepTimer,_that.lettersPerSecond,_that.hasVoices,_that.goesOnAfterCall,_that.goesOnAfterWriting,_that.pausesAfterSentence,_that.onLockScreen,_that.jumps);case _:
  return null;

}
}

}

/// @nodoc


class _ListeningData extends ListeningData {
  const _ListeningData({required this.book, required this.sentence, required this.status, required this.speed, required this.sleepTimer, required this.lettersPerSecond, required this.hasVoices, required this.goesOnAfterCall, required this.goesOnAfterWriting, required this.pausesAfterSentence, required this.onLockScreen, required this.jumps}): super._();
  

/// `null` when none is open.
@override final  ListeningBook? book;
/// The sentence that is read, or will be.
@override final  int sentence;
@override final  NarrationStatus status;
/// One for all books.
@override final  double speed;
/// As it was chosen; `null` when it is off, and after it has stopped the voice.
@override final  SleepTimer? sleepTimer;
/// How fast this voice reads at speed 1: an estimate that gets better with every sentence.
@override final  double lettersPerSecond;
/// Whether the voices are on the device: without them nothing plays.
@override final  bool hasVoices;
/// Whether a call has paused the voice, which goes on after it.
@override final  bool goesOnAfterCall;
/// Whether the voice has paused for the listener to write, and goes on after that. Anything else
/// that plays or pauses ends this: it is what the listener wished last.
@override final  bool goesOnAfterWriting;
/// Whether the narrator has been told to pause after this sentence.
@override final  bool pausesAfterSentence;
/// Whether the book has played since it was opened, or waits for the end of a call to, and so is
/// on the lock screen.
@override final  bool onLockScreen;
/// How often the listener has jumped while the voice was wanted. It begins later after a jump
/// than when it only waits for a sentence to be ready.
@override final  int jumps;

/// Create a copy of ListeningData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ListeningDataCopyWith<_ListeningData> get copyWith => __$ListeningDataCopyWithImpl<_ListeningData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ListeningData&&(identical(other.book, book) || other.book == book)&&(identical(other.sentence, sentence) || other.sentence == sentence)&&(identical(other.status, status) || other.status == status)&&(identical(other.speed, speed) || other.speed == speed)&&(identical(other.sleepTimer, sleepTimer) || other.sleepTimer == sleepTimer)&&(identical(other.lettersPerSecond, lettersPerSecond) || other.lettersPerSecond == lettersPerSecond)&&(identical(other.hasVoices, hasVoices) || other.hasVoices == hasVoices)&&(identical(other.goesOnAfterCall, goesOnAfterCall) || other.goesOnAfterCall == goesOnAfterCall)&&(identical(other.goesOnAfterWriting, goesOnAfterWriting) || other.goesOnAfterWriting == goesOnAfterWriting)&&(identical(other.pausesAfterSentence, pausesAfterSentence) || other.pausesAfterSentence == pausesAfterSentence)&&(identical(other.onLockScreen, onLockScreen) || other.onLockScreen == onLockScreen)&&(identical(other.jumps, jumps) || other.jumps == jumps));
}


@override
int get hashCode {
    return Object.hash(runtimeType,book,sentence,status,speed,sleepTimer,lettersPerSecond,hasVoices,goesOnAfterCall,goesOnAfterWriting,pausesAfterSentence,onLockScreen,jumps);
}

@override
String toString() {
    return 'ListeningData(book: $book, sentence: $sentence, status: $status, speed: $speed, sleepTimer: $sleepTimer, lettersPerSecond: $lettersPerSecond, hasVoices: $hasVoices, goesOnAfterCall: $goesOnAfterCall, goesOnAfterWriting: $goesOnAfterWriting, pausesAfterSentence: $pausesAfterSentence, onLockScreen: $onLockScreen, jumps: $jumps)';
}


}

/// @nodoc
abstract mixin class _$ListeningDataCopyWith<$Res> implements $ListeningDataCopyWith<$Res> {
  factory _$ListeningDataCopyWith(_ListeningData value, $Res Function(_ListeningData) _then) = __$ListeningDataCopyWithImpl;
@override @useResult
$Res call({
 ListeningBook? book, int sentence, NarrationStatus status, double speed, SleepTimer? sleepTimer, double lettersPerSecond, bool hasVoices, bool goesOnAfterCall, bool goesOnAfterWriting, bool pausesAfterSentence, bool onLockScreen, int jumps
});




}
/// @nodoc
class __$ListeningDataCopyWithImpl<$Res>
    implements _$ListeningDataCopyWith<$Res> {
  __$ListeningDataCopyWithImpl(this._self, this._then);

  final _ListeningData _self;
  final $Res Function(_ListeningData) _then;

/// Create a copy of ListeningData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? book = freezed,Object? sentence = null,Object? status = null,Object? speed = null,Object? sleepTimer = freezed,Object? lettersPerSecond = null,Object? hasVoices = null,Object? goesOnAfterCall = null,Object? goesOnAfterWriting = null,Object? pausesAfterSentence = null,Object? onLockScreen = null,Object? jumps = null,}) {
  return _then(_ListeningData(
book: freezed == book ? _self.book : book // ignore: cast_nullable_to_non_nullable
as ListeningBook?,sentence: null == sentence ? _self.sentence : sentence // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as NarrationStatus,speed: null == speed ? _self.speed : speed // ignore: cast_nullable_to_non_nullable
as double,sleepTimer: freezed == sleepTimer ? _self.sleepTimer : sleepTimer // ignore: cast_nullable_to_non_nullable
as SleepTimer?,lettersPerSecond: null == lettersPerSecond ? _self.lettersPerSecond : lettersPerSecond // ignore: cast_nullable_to_non_nullable
as double,hasVoices: null == hasVoices ? _self.hasVoices : hasVoices // ignore: cast_nullable_to_non_nullable
as bool,goesOnAfterCall: null == goesOnAfterCall ? _self.goesOnAfterCall : goesOnAfterCall // ignore: cast_nullable_to_non_nullable
as bool,goesOnAfterWriting: null == goesOnAfterWriting ? _self.goesOnAfterWriting : goesOnAfterWriting // ignore: cast_nullable_to_non_nullable
as bool,pausesAfterSentence: null == pausesAfterSentence ? _self.pausesAfterSentence : pausesAfterSentence // ignore: cast_nullable_to_non_nullable
as bool,onLockScreen: null == onLockScreen ? _self.onLockScreen : onLockScreen // ignore: cast_nullable_to_non_nullable
as bool,jumps: null == jumps ? _self.jumps : jumps // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$ListeningState {

 ListeningData get data;
/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ListeningStateCopyWith<ListeningState> get copyWith => _$ListeningStateCopyWithImpl<ListeningState>(this as ListeningState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ListeningState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ListeningState&&(identical(other.data, _this.data) || other.data == _this.data));
}


@override
int get hashCode {
  final _this = this as ListeningState;
  return Object.hash(runtimeType,_this.data);
}

@override
String toString() {
  final _this = this as ListeningState;
  return 'ListeningState(data: ${_this.data})';
}


}

/// @nodoc
abstract mixin class $ListeningStateCopyWith<$Res>  {
  factory $ListeningStateCopyWith(ListeningState value, $Res Function(ListeningState) _then) = _$ListeningStateCopyWithImpl;
@useResult
$Res call({
 ListeningData data
});


$ListeningDataCopyWith<$Res> get data;

}
/// @nodoc
class _$ListeningStateCopyWithImpl<$Res>
    implements $ListeningStateCopyWith<$Res> {
  _$ListeningStateCopyWithImpl(this._self, this._then);

  final ListeningState _self;
  final $Res Function(ListeningState) _then;

/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,}) {
  return _then(_self.copyWith(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ListeningData,
  ));
}
/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListeningDataCopyWith<$Res> get data {
  
  return $ListeningDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [ListeningState].
extension ListeningStatePatterns on ListeningState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( Listening$IdleState value)?  idle,TResult Function( Listening$ProcessingState value)?  processing,TResult Function( Listening$SuccessfulState value)?  successful,TResult Function( Listening$ErrorState value)?  error,required TResult orElse(),}){
final _that = this;
switch (_that) {
case Listening$IdleState() when idle != null:
return idle(_that);case Listening$ProcessingState() when processing != null:
return processing(_that);case Listening$SuccessfulState() when successful != null:
return successful(_that);case Listening$ErrorState() when error != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( Listening$IdleState value)  idle,required TResult Function( Listening$ProcessingState value)  processing,required TResult Function( Listening$SuccessfulState value)  successful,required TResult Function( Listening$ErrorState value)  error,}){
final _that = this;
switch (_that) {
case Listening$IdleState():
return idle(_that);case Listening$ProcessingState():
return processing(_that);case Listening$SuccessfulState():
return successful(_that);case Listening$ErrorState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( Listening$IdleState value)?  idle,TResult? Function( Listening$ProcessingState value)?  processing,TResult? Function( Listening$SuccessfulState value)?  successful,TResult? Function( Listening$ErrorState value)?  error,}){
final _that = this;
switch (_that) {
case Listening$IdleState() when idle != null:
return idle(_that);case Listening$ProcessingState() when processing != null:
return processing(_that);case Listening$SuccessfulState() when successful != null:
return successful(_that);case Listening$ErrorState() when error != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( ListeningData data)?  idle,TResult Function( ListeningData data)?  processing,TResult Function( ListeningData data)?  successful,TResult Function( ListeningData data,  Object error)?  error,required TResult orElse(),}) {final _that = this;
switch (_that) {
case Listening$IdleState() when idle != null:
return idle(_that.data);case Listening$ProcessingState() when processing != null:
return processing(_that.data);case Listening$SuccessfulState() when successful != null:
return successful(_that.data);case Listening$ErrorState() when error != null:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( ListeningData data)  idle,required TResult Function( ListeningData data)  processing,required TResult Function( ListeningData data)  successful,required TResult Function( ListeningData data,  Object error)  error,}) {final _that = this;
switch (_that) {
case Listening$IdleState():
return idle(_that.data);case Listening$ProcessingState():
return processing(_that.data);case Listening$SuccessfulState():
return successful(_that.data);case Listening$ErrorState():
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( ListeningData data)?  idle,TResult? Function( ListeningData data)?  processing,TResult? Function( ListeningData data)?  successful,TResult? Function( ListeningData data,  Object error)?  error,}) {final _that = this;
switch (_that) {
case Listening$IdleState() when idle != null:
return idle(_that.data);case Listening$ProcessingState() when processing != null:
return processing(_that.data);case Listening$SuccessfulState() when successful != null:
return successful(_that.data);case Listening$ErrorState() when error != null:
return error(_that.data,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class Listening$IdleState implements ListeningState {
  const Listening$IdleState({required this.data});
  

@override final  ListeningData data;

/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Listening$IdleStateCopyWith<Listening$IdleState> get copyWith => _$Listening$IdleStateCopyWithImpl<Listening$IdleState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Listening$IdleState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'ListeningState.idle(data: $data)';
}


}

/// @nodoc
abstract mixin class $Listening$IdleStateCopyWith<$Res> implements $ListeningStateCopyWith<$Res> {
  factory $Listening$IdleStateCopyWith(Listening$IdleState value, $Res Function(Listening$IdleState) _then) = _$Listening$IdleStateCopyWithImpl;
@override @useResult
$Res call({
 ListeningData data
});


@override $ListeningDataCopyWith<$Res> get data;

}
/// @nodoc
class _$Listening$IdleStateCopyWithImpl<$Res>
    implements $Listening$IdleStateCopyWith<$Res> {
  _$Listening$IdleStateCopyWithImpl(this._self, this._then);

  final Listening$IdleState _self;
  final $Res Function(Listening$IdleState) _then;

/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(Listening$IdleState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ListeningData,
  ));
}

/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListeningDataCopyWith<$Res> get data {
  
  return $ListeningDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class Listening$ProcessingState implements ListeningState {
  const Listening$ProcessingState({required this.data});
  

@override final  ListeningData data;

/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Listening$ProcessingStateCopyWith<Listening$ProcessingState> get copyWith => _$Listening$ProcessingStateCopyWithImpl<Listening$ProcessingState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Listening$ProcessingState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'ListeningState.processing(data: $data)';
}


}

/// @nodoc
abstract mixin class $Listening$ProcessingStateCopyWith<$Res> implements $ListeningStateCopyWith<$Res> {
  factory $Listening$ProcessingStateCopyWith(Listening$ProcessingState value, $Res Function(Listening$ProcessingState) _then) = _$Listening$ProcessingStateCopyWithImpl;
@override @useResult
$Res call({
 ListeningData data
});


@override $ListeningDataCopyWith<$Res> get data;

}
/// @nodoc
class _$Listening$ProcessingStateCopyWithImpl<$Res>
    implements $Listening$ProcessingStateCopyWith<$Res> {
  _$Listening$ProcessingStateCopyWithImpl(this._self, this._then);

  final Listening$ProcessingState _self;
  final $Res Function(Listening$ProcessingState) _then;

/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(Listening$ProcessingState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ListeningData,
  ));
}

/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListeningDataCopyWith<$Res> get data {
  
  return $ListeningDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class Listening$SuccessfulState implements ListeningState {
  const Listening$SuccessfulState({required this.data});
  

@override final  ListeningData data;

/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Listening$SuccessfulStateCopyWith<Listening$SuccessfulState> get copyWith => _$Listening$SuccessfulStateCopyWithImpl<Listening$SuccessfulState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Listening$SuccessfulState&&(identical(other.data, data) || other.data == data));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data);
}

@override
String toString() {
    return 'ListeningState.successful(data: $data)';
}


}

/// @nodoc
abstract mixin class $Listening$SuccessfulStateCopyWith<$Res> implements $ListeningStateCopyWith<$Res> {
  factory $Listening$SuccessfulStateCopyWith(Listening$SuccessfulState value, $Res Function(Listening$SuccessfulState) _then) = _$Listening$SuccessfulStateCopyWithImpl;
@override @useResult
$Res call({
 ListeningData data
});


@override $ListeningDataCopyWith<$Res> get data;

}
/// @nodoc
class _$Listening$SuccessfulStateCopyWithImpl<$Res>
    implements $Listening$SuccessfulStateCopyWith<$Res> {
  _$Listening$SuccessfulStateCopyWithImpl(this._self, this._then);

  final Listening$SuccessfulState _self;
  final $Res Function(Listening$SuccessfulState) _then;

/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,}) {
  return _then(Listening$SuccessfulState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ListeningData,
  ));
}

/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListeningDataCopyWith<$Res> get data {
  
  return $ListeningDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

/// @nodoc


class Listening$ErrorState implements ListeningState {
  const Listening$ErrorState({required this.data, required this.error});
  

@override final  ListeningData data;
 final  Object error;

/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$Listening$ErrorStateCopyWith<Listening$ErrorState> get copyWith => _$Listening$ErrorStateCopyWithImpl<Listening$ErrorState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is Listening$ErrorState&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode {
    return Object.hash(runtimeType,data,const DeepCollectionEquality().hash(error));
}

@override
String toString() {
    return 'ListeningState.error(data: $data, error: $error)';
}


}

/// @nodoc
abstract mixin class $Listening$ErrorStateCopyWith<$Res> implements $ListeningStateCopyWith<$Res> {
  factory $Listening$ErrorStateCopyWith(Listening$ErrorState value, $Res Function(Listening$ErrorState) _then) = _$Listening$ErrorStateCopyWithImpl;
@override @useResult
$Res call({
 ListeningData data, Object error
});


@override $ListeningDataCopyWith<$Res> get data;

}
/// @nodoc
class _$Listening$ErrorStateCopyWithImpl<$Res>
    implements $Listening$ErrorStateCopyWith<$Res> {
  _$Listening$ErrorStateCopyWithImpl(this._self, this._then);

  final Listening$ErrorState _self;
  final $Res Function(Listening$ErrorState) _then;

/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? error = null,}) {
  return _then(Listening$ErrorState(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as ListeningData,error: null == error ? _self.error : error ,
  ));
}

/// Create a copy of ListeningState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ListeningDataCopyWith<$Res> get data {
  
  return $ListeningDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
