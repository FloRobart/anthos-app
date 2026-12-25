import 'package:anthos_app/config/app_config.dart';
import 'package:anthos_app/data/models/sync/json_fields.dart';
import 'package:anthos_app/data/services/api/api_client.dart';
import 'package:anthos_app/domain/models/sync/storage_usage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [StorageApiClient].
final storageApiClientProvider = Provider<StorageApiClient>((ref) {
  return StorageApiClient(apiClient: ref.read(apiClientProvider));
});

/// Client of the storage of anthos-api: the space the user takes, and the deletion of everything.
class StorageApiClient {
  const StorageApiClient({required this.apiClient});

  final ApiClient apiClient;

  static String get _baseUrl => '${AppConfig.dataUrl}/storage';

  Future<StorageUsage> fetchStorageUsage() async {
    final response = await apiClient.request(HttpMethod.get, _baseUrl);
    final json = readJsonObject(response.data);

    return StorageUsage(
      usedBytes: readRequiredInt(json, 'used_bytes'),
      trackCount: readRequiredInt(json, 'track_count'),
      uploadedTrackCount: readRequiredInt(json, 'uploaded_track_count'),
      quotaBytes: readOptionalInt(json, 'quota_bytes'),
    );
  }

  /// Deletes the whole library of the user on the server: its tracks, playlists and files.
  Future<void> deleteStorage() async {
    await apiClient.request(HttpMethod.delete, _baseUrl);
  }
}
