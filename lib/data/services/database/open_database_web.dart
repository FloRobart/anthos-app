import 'package:sembast_web/sembast_web.dart';

/// Opens the database of the library, in the IndexedDB of the browser: the library of the server
/// is there at the next visit, before any request.
Future<Database> openAnthosDatabase() {
  return databaseFactoryWeb.openDatabase('anthos_library');
}
