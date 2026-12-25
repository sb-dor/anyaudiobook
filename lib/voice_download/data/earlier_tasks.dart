import 'package:background_downloader/background_downloader.dart' as bd;

/// The tasks iOS still has from an earlier run of the app, and which of them are dead.
///
/// The package has a record of each, but a record may have nothing behind it, if the app was killed
/// right then. Such a task never says anything. Neither does one that waits for a network, and that
/// one may be half here. So one silent task is replaced first, as a trial: once its piece has
/// arrived there is a network, and those that are still silent then are dead.
final class EarlierTasks {
  /// Those that no download has taken over yet.
  final List<bd.Task> _listed = <bd.Task>[];

  /// The ids of tasks that ended before a download could take them over.
  final Set<String> _over = <String>{};

  /// The names of the files of the tasks taken over that have not said anything since, by their ids.
  final Map<String, String> _silent = <String, String>{};

  /// The name of the file that was asked for anew as a trial.
  String? _trial;
  bool _trialArrived = false;

  void list(Iterable<bd.Task> tasks) => _listed.addAll(tasks);

  /// Nothing is left of the earlier run.
  void clear() {
    _listed.clear();
    _over.clear();
    _silent.clear();
    _trial = null;
    _trialArrived = false;
  }

  /// Takes over what does the same as the [wanted] tasks of the file [name], pieces of which have
  /// that name and a number. Gives the tasks taken over, and the ids of the others of this file.
  (List<bd.Task> taken, List<String> useless) takeOver(String name, Iterable<bd.Task> wanted) {
    final open = <String, bd.Task>{for (final task in wanted) task.filename: task};
    final taken = <bd.Task>[];
    final useless = <String>[];
    for (final task in _listed.where((task) => task.filename.startsWith('$name.')).toList()) {
      _listed.remove(task);
      final same = open.remove(task.filename);
      if (task.url == same?.url &&
          task.headers['Range'] == same?.headers['Range'] &&
          !_over.contains(task.taskId)) {
        taken.add(task);
        _silent[task.taskId] = task.filename;
      } else {
        useless.add(task.taskId);
      }
    }
    return (taken, useless);
  }

  /// Gives the ids of the tasks that no download has taken over, once.
  List<String> takeRest() {
    final rest = <String>[for (final task in _listed) task.taskId];
    _listed.clear();
    return rest;
  }

  /// The task [id] has ended, and no download has it.
  void ended(String id) => _over.add(id);

  /// The task [id] has said something.
  void heard(String id) => _silent.remove(id);

  /// The file [name] has arrived.
  void arrived(String name) {
    if (name == _trial) _trialArrived = true;
  }

  /// Gives the ids of the tasks to replace after a silence, of those that are still [wanted].
  List<String> takeDead(Iterable<String> wanted) {
    final ids = wanted.toSet();
    _silent.removeWhere((id, _) => !ids.contains(id));
    if (_silent.isEmpty || _trial != null && !_trialArrived) return const <String>[];
    final dead = _trialArrived ? _silent.keys.toList() : <String>[_silent.keys.first];
    _trial ??= _silent[dead.first];
    dead.forEach(_silent.remove);
    return dead;
  }
}
