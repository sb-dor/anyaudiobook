import 'dart:async';

import 'package:anyaudiobook/voice_download/data/voice_download_repository.dart';
import 'package:anyaudiobook/voice_download/models/voice_download_problem.dart';
import 'package:anyaudiobook/voice_download/models/voice_files.dart';
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'voice_download_bloc.freezed.dart';

/// Events of [VoiceDownloadBloc].
@freezed
sealed class VoiceDownloadEvent with _$VoiceDownloadEvent {
  /// The app has started: finds out what is on the device, and goes on with a download that was
  /// under way.
  const factory VoiceDownloadEvent.check() = _VoiceDownload$CheckEvent;

  /// Downloads the voices, or what is missing of them.
  const factory VoiceDownloadEvent.start() = _VoiceDownload$StartEvent;

  /// Holds the download.
  const factory VoiceDownloadEvent.pause() = _VoiceDownload$PauseEvent;

  /// Goes on with a paused download.
  const factory VoiceDownloadEvent.resume() = _VoiceDownload$ResumeEvent;

  /// Deletes the voices, or what has arrived of them.
  const factory VoiceDownloadEvent.remove() = _VoiceDownload$RemoveEvent;

  /// The download numbered [download] has [done] bytes.
  const factory VoiceDownloadEvent.progressed(int download, int done) =
      _VoiceDownload$ProgressedEvent;

  /// The download numbered [download] has every file.
  const factory VoiceDownloadEvent.finished(int download) = _VoiceDownload$FinishedEvent;

  /// The download numbered [download] failed.
  const factory VoiceDownloadEvent.failed(int download, Object error, StackTrace stackTrace) =
      _VoiceDownload$FailedEvent;
}

/// What there is of the voices on this device.
@freezed
sealed class VoicesOnDevice with _$VoicesOnDevice {
  /// Nothing, and nothing is on its way.
  const factory VoicesOnDevice.missing() = VoicesMissing;

  /// On their way: [done] of [total] bytes.
  const factory VoicesOnDevice.downloading({required int done, required int total}) =
      VoicesDownloading;

  /// Held by the user at [done] of [total] bytes.
  const factory VoicesOnDevice.paused({required int done, required int total}) = VoicesPaused;

  /// All there and checked, in [directory].
  const factory VoicesOnDevice.ready({required String directory}) = VoicesReady;

  /// They did not arrive; a new start goes on from the files that did.
  const factory VoicesOnDevice.failed({required VoiceDownloadProblem problem}) = VoicesFailed;
}

/// States of [VoiceDownloadBloc].
@freezed
sealed class VoiceDownloadState with _$VoiceDownloadState {
  /// Nothing is running; a paused download is.
  const factory VoiceDownloadState.idle({required VoicesOnDevice data}) = VoiceDownload$IdleState;

  /// The voices are being looked for, downloaded or removed.
  const factory VoiceDownloadState.processing({required VoicesOnDevice data}) =
      VoiceDownload$ProcessingState;

  /// The voices have arrived, or are removed.
  const factory VoiceDownloadState.successful({required VoicesOnDevice data}) =
      VoiceDownload$SuccessfulState;

  /// Something failed.
  const factory VoiceDownloadState.error({required VoicesOnDevice data, required Object error}) =
      VoiceDownload$ErrorState;
}

/// The voices of the whole app, one bloc for as long as it runs.
///
/// The queue of the app runs one event at a time, so no handler waits for the download: what it
/// tells comes back as events, and a tap gets its turn between them.
final class VoiceDownloadBloc extends Bloc<VoiceDownloadEvent, VoiceDownloadState> {
  VoiceDownloadBloc({required this._repository})
    : super(const VoiceDownloadState.idle(data: VoicesOnDevice.missing())) {
    on<VoiceDownloadEvent>(
      (event, emit) => switch (event) {
        final _VoiceDownload$CheckEvent event => _voiceDownload$CheckEvent(event, emit),
        final _VoiceDownload$StartEvent event => _voiceDownload$StartEvent(event, emit),
        final _VoiceDownload$PauseEvent event => _voiceDownload$PauseEvent(event, emit),
        final _VoiceDownload$ResumeEvent event => _voiceDownload$ResumeEvent(event, emit),
        final _VoiceDownload$RemoveEvent event => _voiceDownload$RemoveEvent(event, emit),
        final _VoiceDownload$ProgressedEvent event => _voiceDownload$ProgressedEvent(event, emit),
        final _VoiceDownload$FinishedEvent event => _voiceDownload$FinishedEvent(event, emit),
        final _VoiceDownload$FailedEvent event => _voiceDownload$FailedEvent(event, emit),
      },
    );
  }

  final IVoiceDownloadRepository _repository;

  // Cancelled in _stopListening.
  // ignore: cancel_subscriptions
  StreamSubscription<int>? _download;

  /// The number of the download whose events count: those of a stopped one may still be queued.
  int _number = 0;

  /// Set at the start of [close], which waits for the handler that runs: `isClosed` is true only
  /// after that.
  bool _closing = false;

  /// Finds out what is there.
  Future<void> _voiceDownload$CheckEvent(
    _VoiceDownload$CheckEvent event,
    Emitter<VoiceDownloadState> emit,
  ) async {
    if (_download != null) return;
    try {
      emit(VoiceDownloadState.processing(data: state.data));
      final directory = await _repository.readyDirectory();
      if (_closing) return;
      if (directory != null) {
        emit(VoiceDownloadState.idle(data: VoicesOnDevice.ready(directory: directory)));
        return;
      }
      final unfinished = await _repository.unfinished();
      if (_closing) return;
      switch (unfinished) {
        case null:
          emit(VoiceDownloadState.idle(data: state.data));
        case UnfinishedDownload(:final done, paused: true):
          emit(
            VoiceDownloadState.idle(
              data: VoicesOnDevice.paused(done: done, total: voiceBytes),
            ),
          );
        case UnfinishedDownload(:final done, paused: false):
          _listen(done, emit);
      }
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(VoiceDownloadState.error(data: state.data, error: error));
      emit(VoiceDownloadState.idle(data: state.data));
    }
  }

  /// Starts the download; nothing happens while one runs or once the voices are there.
  Future<void> _voiceDownload$StartEvent(
    _VoiceDownload$StartEvent event,
    Emitter<VoiceDownloadState> emit,
  ) async {
    switch (state.data) {
      case VoicesDownloading() || VoicesReady():
        return;
      case VoicesPaused():
        return _resume(emit);
      case VoicesMissing() || VoicesFailed():
        _listen(0, emit);
    }
  }

  /// Holds the download.
  Future<void> _voiceDownload$PauseEvent(
    _VoiceDownload$PauseEvent event,
    Emitter<VoiceDownloadState> emit,
  ) async {
    final data = state.data;
    if (data is! VoicesDownloading) return;
    try {
      emit(
        VoiceDownloadState.idle(
          data: VoicesOnDevice.paused(done: data.done, total: data.total),
        ),
      );
      await _repository.pause();
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(VoiceDownloadState.error(data: data, error: error));
      emit(VoiceDownloadState.processing(data: data));
    }
  }

  /// Goes on with a paused download.
  Future<void> _voiceDownload$ResumeEvent(
    _VoiceDownload$ResumeEvent event,
    Emitter<VoiceDownloadState> emit,
  ) => _resume(emit);

  Future<void> _resume(Emitter<VoiceDownloadState> emit) async {
    final data = state.data;
    if (data is! VoicesPaused) return;
    // Paused in an earlier run of the app: nobody listens to it yet.
    if (_download == null) return _listen(data.done, emit);
    try {
      emit(
        VoiceDownloadState.processing(
          data: VoicesOnDevice.downloading(done: data.done, total: data.total),
        ),
      );
      await _repository.resume();
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(VoiceDownloadState.error(data: data, error: error));
      emit(VoiceDownloadState.idle(data: data));
    }
  }

  /// Deletes the voices and stops their download.
  Future<void> _voiceDownload$RemoveEvent(
    _VoiceDownload$RemoveEvent event,
    Emitter<VoiceDownloadState> emit,
  ) async {
    final data = switch (state.data) {
      // Its download is over, whether or not the files can be deleted.
      VoicesDownloading() || VoicesPaused() => const VoicesOnDevice.missing(),
      final data => data,
    };
    try {
      await _stopListening();
      emit(VoiceDownloadState.processing(data: data));
      await _repository.remove();
      emit(const VoiceDownloadState.successful(data: VoicesOnDevice.missing()));
    } on Object catch (error, stackTrace) {
      addError(error, stackTrace);
      emit(VoiceDownloadState.error(data: data, error: error));
    } finally {
      emit(VoiceDownloadState.idle(data: state.data));
    }
  }

  /// Takes the count, also of what still arrives after a pause.
  Future<void> _voiceDownload$ProgressedEvent(
    _VoiceDownload$ProgressedEvent event,
    Emitter<VoiceDownloadState> emit,
  ) async {
    if (event.download != _number) return;
    switch (state.data) {
      case final VoicesDownloading data:
        emit(VoiceDownloadState.processing(data: data.copyWith(done: event.done)));
      case final VoicesPaused data:
        emit(VoiceDownloadState.idle(data: data.copyWith(done: event.done)));
      case VoicesMissing() || VoicesReady() || VoicesFailed():
        return;
    }
  }

  /// The voices are there.
  Future<void> _voiceDownload$FinishedEvent(
    _VoiceDownload$FinishedEvent event,
    Emitter<VoiceDownloadState> emit,
  ) async {
    if (event.download != _number) return;
    try {
      await _stopListening();
      final directory = await _repository.readyDirectory();
      if (directory == null) throw StateError('A finished download left files missing');
      emit(VoiceDownloadState.successful(data: VoicesOnDevice.ready(directory: directory)));
      emit(VoiceDownloadState.idle(data: state.data));
    } on Object catch (error, stackTrace) {
      _fail(error, stackTrace, emit);
    }
  }

  /// The download is over without the voices.
  Future<void> _voiceDownload$FailedEvent(
    _VoiceDownload$FailedEvent event,
    Emitter<VoiceDownloadState> emit,
  ) async {
    if (event.download != _number) return;
    await _stopListening();
    _fail(event.error, event.stackTrace, emit);
  }

  void _fail(Object error, StackTrace stackTrace, Emitter<VoiceDownloadState> emit) {
    addError(error, stackTrace);
    final data = VoicesOnDevice.failed(
      problem: switch (error) {
        VoiceDownloadException(:final problem) => problem,
        // Not the user's connection: a refusal of the server, a file that cannot be written.
        _ => VoiceDownloadProblem.other,
      },
    );
    emit(VoiceDownloadState.error(data: data, error: error));
    emit(VoiceDownloadState.idle(data: data));
  }

  /// Runs the download, which had [done] bytes when it was last heard of.
  void _listen(int done, Emitter<VoiceDownloadState> emit) {
    // A tap may have waited behind the handler that ran.
    if (_closing) return;
    final number = ++_number;
    emit(
      VoiceDownloadState.processing(
        data: VoicesOnDevice.downloading(done: done, total: voiceBytes),
      ),
    );
    _download = _repository.download().listen(
      (done) => add(VoiceDownloadEvent.progressed(number, done)),
      onError: (Object error, StackTrace stackTrace) =>
          add(VoiceDownloadEvent.failed(number, error, stackTrace)),
      onDone: () => add(VoiceDownloadEvent.finished(number)),
    );
  }

  /// Stops listening; the download itself goes on.
  Future<void> _stopListening() async {
    _number++;
    final download = _download;
    _download = null;
    await download?.cancel();
  }

  @override
  Future<void> close() async {
    _closing = true;
    await _stopListening();
    return super.close();
  }
}
