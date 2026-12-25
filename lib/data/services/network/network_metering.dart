import 'package:anthos_android/anthos_android.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provides the [NetworkMetering].
final networkMeteringProvider = Provider<NetworkMetering>((ref) {
  return const NetworkMetering();
});

/// Tells a network paid by the amount of data (the mobile data) from the others.
class NetworkMetering {
  const NetworkMetering();

  /// Whether the current network is metered. Only Android tells it: the computers are on
  /// networks without limit.
  Future<bool> isActiveNetworkMetered() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;

    try {
      return await AnthosAndroid.isActiveNetworkMetered();
    } catch (error) {
      return true;
    }
  }
}
