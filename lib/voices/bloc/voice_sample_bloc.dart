import 'dart:async';

import 'package:anyaudiobook/voices/data/sample_player.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'voice_sample_bloc.freezed.dart';

/// Events of [VoiceSampleBloc].
@freezed
sealed class VoiceSampleEvent with _$VoiceSampleEvent {
  /// Plays the sample of [voice], in place of the one that is playing.
  const factory VoiceSampleEvent.play(int voice) = _VoiceSample$PlayEvent;

  /// Stops the sample that is playing.
  const factory VoiceSampleEvent.stop() = _VoiceSample$StopEvent;

  /// The samples are to be heard in Russian, or in English.
  const factory VoiceSampleEvent.languageChanged({required bool russian}) =
      _VoiceSample$LanguageChangedEvent;

  /// The sample numbered [sample] is over.
  const factory VoiceSampleEvent.ended(int sample) = _VoiceSample$EndedEvent;

  /// The sample numbered [sample] could not be played.
  const factory VoiceSampleEvent.failed(int sample, Object error, StackTrace stackTrace) =
      _VoiceSample$FailedEvent;
}

/// Which sample plays, and the language of the samples.
@freezed
abstract class VoiceSamples with _$VoiceSamples {
  const factory VoiceSamples({
    /// The voice that is heard, `null` in silence.
    required int? playing,

    /// Whether the samples are in Russian; otherwise they are in English.
    required bool russian,
  }) = _VoiceSamples;
}

/// States of [VoiceSampleBloc].
@freezed
sealed class VoiceSampleState with _$VoiceSampleState {
  /// Silence.
  const factory VoiceSampleState.idle({required VoiceSamples data}) = VoiceSample$IdleState;

  /// A sample is playing.
  const factory VoiceSampleState.processing({required VoiceSamples data}) =
      VoiceSample$ProcessingState;

  /// A sample has played to its end.
  const factory VoiceSampleState.successful({required VoiceSamples data}) =
      VoiceSample$SuccessfulState;

  /// A sample could not be played.
  const factory VoiceSampleState.error({required VoiceSamples data, required Object error}) =
      VoiceSample$ErrorState;
}

/// The samples of the voices, for as long as a list of voices is shown.
///
/// The queue of the app runs one event at a time, so no handler waits for a sample to end: its end
/// comes back as an event, and a tap gets its turn before it.
final class VoiceSampleBloc extends Bloc<VoiceSampleEvent, VoiceSampleState> {
  VoiceSampleBloc({required this._player, required bool russian})
    : super(VoiceSampleState.idle(data: VoiceSamples(playing: null, russian: russian))) {
    on<VoiceSampleEvent>(
      (event, emit) => switch (event) {
        final _VoiceSample$PlayEvent event => _voiceSample$PlayEvent(event, emit),
        final _VoiceSample$StopEvent event => _voiceSample$StopEvent(event, emit),
        final _VoiceSample$LanguageChangedEvent event => _voiceSample$LanguageChangedEvent(
          event,
          emit,
        ),
        final _VoiceSample$EndedEvent event => _voiceSample$EndedEvent(event, emit),
        final _VoiceSample$FailedEvent event => _voiceSample$FailedEvent(event, emit),
      },
    );
  }

  final ISamplePlayer _player;

  /// The number of the sample whose end counts: that of a replaced one may still be queued.
  int _number = 0;

  /// Plays a sample.
  Future<void> _voiceSample$PlayEvent(
    _VoiceSample$PlayEvent event,
    Emitter<VoiceSampleState> emit,
  ) async => _play(state.data.copyWith(playing: event.voice), emit);

  /// Stops the sample.
  Future<void> _voiceSample$StopEvent(
    _VoiceSample$StopEvent event,
    Emitter<VoiceSampleState> emit,
  ) async {
    if (state.data.playing == null) return;
    _number++;
    final data = state.data.copyWith(playing: null);
    try {
      emit(VoiceSampleState.idle(data: data));
      await _player.stop();
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(VoiceSampleState.error(data: data, error: error));
      emit(VoiceSampleState.idle(data: data));
    }
  }

  /// Changes the language, also of the sample that is playing.
  Future<void> _voiceSample$LanguageChangedEvent(
    _VoiceSample$LanguageChangedEvent event,
    Emitter<VoiceSampleState> emit,
  ) async {
    final data = state.data.copyWith(russian: event.russian);
    if (data.playing == null) {
      emit(VoiceSampleState.idle(data: data));
    } else {
      _play(data, emit);
    }
  }

  /// Marks the sample as over.
  Future<void> _voiceSample$EndedEvent(
    _VoiceSample$EndedEvent event,
    Emitter<VoiceSampleState> emit,
  ) async {
    if (event.sample != _number) return;
    final data = state.data.copyWith(playing: null);
    emit(VoiceSampleState.successful(data: data));
    emit(VoiceSampleState.idle(data: data));
  }

  /// Tells that the sample could not be played.
  Future<void> _voiceSample$FailedEvent(
    _VoiceSample$FailedEvent event,
    Emitter<VoiceSampleState> emit,
  ) async {
    if (event.sample != _number) return;
    addError(event.error, event.stackTrace);
    final data = state.data.copyWith(playing: null);
    emit(VoiceSampleState.error(data: data, error: event.error));
    emit(VoiceSampleState.idle(data: data));
  }

  /// Starts the sample [data] names; what becomes of it comes back as an event.
  void _play(VoiceSamples data, Emitter<VoiceSampleState> emit) {
    final number = ++_number;
    emit(VoiceSampleState.processing(data: data));
    _player
        .play(data.playing!, russian: data.russian)
        .then(
          (_) => _tell(VoiceSampleEvent.ended(number)),
          onError: (Object error, StackTrace stackTrace) =>
              _tell(VoiceSampleEvent.failed(number, error, stackTrace)),
        )
        .ignore();
  }

  /// A sample ends by the closing of the bloc too.
  void _tell(VoiceSampleEvent event) {
    if (!isClosed) add(event);
  }

  /// Waits for the player to stop, on purpose against "no I/O in close" (docs/rules/bloc.md): the
  /// player belongs to the app, and would go on without its list.
  @override
  Future<void> close() async {
    try {
      // Another list of voices may have a sample playing by now.
      if (state.data.playing != null) await _player.stop();
    } finally {
      await super.close();
    }
  }
}
