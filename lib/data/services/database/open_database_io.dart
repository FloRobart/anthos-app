import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';

/// Opens the database of the library, in the private folder of the application.
Future<Database> openAnthosDatabase() async {
  final supportFolder = await getApplicationSupportDirectory();

  return databaseFactoryIo.openDatabase(
    path.join(supportFolder.path, 'anthos_library.db'),
  );
}
