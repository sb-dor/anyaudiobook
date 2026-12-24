import 'package:anyaudiobook/settings/data/settings_repository.dart';
import 'package:anyaudiobook/settings/models/app_settings.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'settings_bloc.freezed.dart';

/// Events of [SettingsBloc].
@freezed
sealed class SettingsEvent with _$SettingsEvent {
  /// Stores [settings] and puts them in use.
  const factory SettingsEvent.save(AppSettings settings) = _Settings$SaveEvent;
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
        final _Settings$SaveEvent event => _settings$SaveEvent(event, emit),
      },
    );
  }

  final ISettingsRepository _repository;

  /// Stores the settings of the event.
  Future<void> _settings$SaveEvent(_Settings$SaveEvent event, Emitter<SettingsState> emit) async {
    try {
      emit(SettingsState.processing(data: state.data));
      await _repository.save(event.settings);
      emit(SettingsState.successful(data: event.settings));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(SettingsState.error(data: state.data, error: error));
    } finally {
      emit(SettingsState.idle(data: state.data));
    }
  }
}
