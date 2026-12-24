import 'package:anyaudiobook/settings/data/settings_repository.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings_bloc.freezed.dart';

/// Events of [SettingsBloc].
@freezed
sealed class SettingsEvent with _$SettingsEvent {
  /// The user chose day, night, or as the system.
  const factory SettingsEvent.themeChanged(ThemeChoice theme) = _Settings$ThemeChangedEvent;

  /// The user chose the size of book text, an index into [AppSettings.readingSizes].
  const factory SettingsEvent.readingSizeChanged(int readingSize) =
      _Settings$ReadingSizeChangedEvent;

  /// The user chose how fast the voice reads, one of [AppSettings.speeds].
  const factory SettingsEvent.speedChanged(double speed) = _Settings$SpeedChangedEvent;

  /// The user chose the voice for books that have none of their own.
  const factory SettingsEvent.defaultVoiceChanged(int voice) = _Settings$DefaultVoiceChangedEvent;

  /// The user has been through the choice of a voice at the first launch.
  const factory SettingsEvent.voiceChosen() = _Settings$VoiceChosenEvent;
}

/// States of [SettingsBloc]: every one carries the settings in use.
@freezed
sealed class SettingsState with _$SettingsState {
  const SettingsState._();

  /// Nothing is running.
  const factory SettingsState.idle({required AppSettings data}) = Settings$IdleState;

  /// Settings are being stored; [data] is still what the app uses.
  const factory SettingsState.processing({required AppSettings data}) = Settings$ProcessingState;

  /// Stored; [data] is the new settings.
  const factory SettingsState.successful({required AppSettings data}) = Settings$SuccessfulState;

  /// Storing failed; [data] is unchanged.
  const factory SettingsState.error({required AppSettings data, required Object error}) =
      Settings$ErrorState;
}

/// The settings of the whole app, one bloc for as long as it runs.
final class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  /// Creates the bloc; [initialState] carries the settings loaded at startup.
  SettingsBloc({required this._repository, SettingsState? initialState})
    : super(initialState ?? const SettingsState.idle(data: AppSettings.defaults())) {
    on<SettingsEvent>(
      (event, emit) => switch (event) {
        final _Settings$ThemeChangedEvent event => _settings$ThemeChangedEvent(event, emit),
        final _Settings$ReadingSizeChangedEvent event => _settings$ReadingSizeChangedEvent(
          event,
          emit,
        ),
        final _Settings$SpeedChangedEvent event => _settings$SpeedChangedEvent(event, emit),
        final _Settings$DefaultVoiceChangedEvent event => _settings$DefaultVoiceChangedEvent(
          event,
          emit,
        ),
        final _Settings$VoiceChosenEvent event => _settings$VoiceChosenEvent(event, emit),
      },
    );
  }

  final ISettingsRepository _repository;

  /// Changes the theme.
  Future<void> _settings$ThemeChangedEvent(
    _Settings$ThemeChangedEvent event,
    Emitter<SettingsState> emit,
  ) => _store(state.data.copyWith(theme: event.theme), emit);

  /// Changes the size of book text.
  Future<void> _settings$ReadingSizeChangedEvent(
    _Settings$ReadingSizeChangedEvent event,
    Emitter<SettingsState> emit,
  ) => _store(state.data.copyWith(readingSize: event.readingSize), emit);

  /// Changes the speed of the voice.
  Future<void> _settings$SpeedChangedEvent(
    _Settings$SpeedChangedEvent event,
    Emitter<SettingsState> emit,
  ) => _store(state.data.copyWith(speed: event.speed), emit);

  /// Changes the default voice.
  Future<void> _settings$DefaultVoiceChangedEvent(
    _Settings$DefaultVoiceChangedEvent event,
    Emitter<SettingsState> emit,
  ) => _store(state.data.copyWith(defaultVoice: event.voice), emit);

  /// Records that the voice was chosen.
  Future<void> _settings$VoiceChosenEvent(
    _Settings$VoiceChosenEvent event,
    Emitter<SettingsState> emit,
  ) => _store(state.data.copyWith(voiceChosen: true), emit);

  /// Stores [settings] and puts them in use.
  Future<void> _store(AppSettings settings, Emitter<SettingsState> emit) async {
    try {
      emit(SettingsState.processing(data: state.data));
      await _repository.save(settings);
      emit(SettingsState.successful(data: settings));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(SettingsState.error(data: state.data, error: error));
    } finally {
      emit(SettingsState.idle(data: state.data));
    }
  }
}
