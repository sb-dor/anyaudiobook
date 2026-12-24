/// Tells the system that the app is at work, so that it is not slowed down behind other windows.
abstract interface class IWorkActivity {
  Future<void> begin();

  Future<void> end();
}
