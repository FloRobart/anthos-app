import 'package:anthos_app/config/app_config.dart';
import 'package:anthos_app/config/constantes.dart';
import 'package:anthos_app/data/models/sync/local_changes.dart';
import 'package:anthos_app/data/models/sync/server_rows.dart';
import 'package:anthos_app/data/services/api/api_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [SyncApiClient].
final syncApiClientProvider = Provider<SyncApiClient>((ref) {
  return SyncApiClient(apiClient: ref.read(apiClientProvider));
});

/// Client of the synchronisation of anthos-api: the changes of the library of each device.
class SyncApiClient {
  const SyncApiClient({required this.apiClient});

  final ApiClient apiClient;

  static String get _changesUrl => '${AppConfig.dataUrl}/sync/changes';

  /// Gets the changes written after the version [since], one page at a time.
  Future<ServerChangesPage> fetchChanges(int since) async {
    final response = await apiClient.request(
      HttpMethod.get,
      _changesUrl,
      queryParameters: {
        'since': since,
        'limit': Constantes.pulledChangesPageSize,
      },
    );

    /* A page holds up to a thousand rows: read out of the main isolate, the screens stay fluid */
    return compute(_parseChangesPage, readJsonObject(response.data));
  }

  /// Sends the changes of this device.
  Future<void> sendChanges(LocalChanges changes) async {
    await apiClient.request(
      HttpMethod.post,
      _changesUrl,
      body: changes.toJson(),
    );
  }
}

ServerChangesPage _parseChangesPage(Map<String, dynamic> json) {
  return ServerChangesPage.fromJson(json);
}
