import 'package:anthos_app/data/repositories/library/library_storage.dart';

/// A storage of the library without database: its reading ends when the test says so, and its
/// writes are forgotten.
class FakeLibraryStorage implements LibraryStorage {
  FakeLibraryStorage(this._storedLibrary);

  final Future<StoredLibrary> _storedLibrary;

  @override
  Future<StoredLibrary> load() => _storedLibrary;

  @override
  Future<void> save(LibraryChanges changes) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) {
    throw UnimplementedError('${invocation.memberName}');
  }
}
