import 'package:database/database.dart';

/// Deletes notes.
abstract interface class INoteDeletionRepository {
  /// Deletes the note [id]. Does nothing when it is gone already.
  Future<void> delete(int id);
}

/// [INoteDeletionRepository] over the app's database.
final class NoteDeletionRepositoryImpl implements INoteDeletionRepository {
  const NoteDeletionRepositoryImpl({required this._database});

  final AppDatabase _database;

  @override
  Future<void> delete(int id) =>
      (_database.delete(_database.notes)..where((note) => note.id.equals(id))).go();
}
