import 'package:anthos_app/data/services/auth/auth_manager.dart';
import 'package:anthos_app/domain/models/sync/storage_usage.dart';
import 'package:anthos_app/domain/models/sync/sync_status.dart';
import 'package:anthos_app/domain/models/sync/transfer_status.dart';
import 'package:anthos_app/routing/routes.dart';
import 'package:anthos_app/ui/core/ui/utils/formatting.dart';
import 'package:anthos_app/ui/core/ui/utils/show_message.dart';
import 'package:anthos_app/ui/core/ui/widgets/confirm_dialog.dart';
import 'package:anthos_app/ui/core/view_models/library_state.dart';
import 'package:anthos_app/ui/settings/view_models/settings_viewmodel.dart';
import 'package:anthos_app/ui/settings/widgets/settings_section.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

/// The account and the synchronisation: optional on the devices, the library works alone.
class AccountSection extends ConsumerWidget {
  const AccountSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated =
        ref.watch(authNotifierProvider) == AuthStatus.authenticated;

    return SettingsSection(
      title: 'Compte et synchronisation',
      children: isAuthenticated
          ? const [
              _AccountTile(),
              _SyncTile(),
              _TransferTile(),
              _StorageTile(),
              _TransferSwitches(),
              _AccountActions(),
            ]
          : const [_LoginCard()],
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard();

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Connectez-vous avec votre compte FlorAccess pour retrouver vos musiques, vos '
              'playlists et vos fréquences sur tous vos appareils, et les écouter sur le web.',
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => context.push(AppRoutes.login),
              icon: const Icon(Icons.login_rounded),
              label: const Text('Se connecter'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountTile extends ConsumerWidget {
  const _AccountTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(authNotifierProvider);
    final email = ref.read(authNotifierProvider.notifier).getEmail;

    return ListTile(
      leading: const Icon(Icons.account_circle_outlined),
      title: const Text('Connecté'),
      subtitle: Text(email ?? ''),
    );
  }
}

class _SyncTile extends ConsumerWidget {
  const _SyncTile();

  String _describe(SyncStatus status) {
    final lastSuccessAt = status.lastSuccessAt;

    return switch (status.state) {
      SyncState.running => 'Synchronisation en cours…',
      SyncState.failed => switch (status.failure) {
        SyncFailure.unreachable =>
          'Serveur injoignable : nouvel essai plus tard',
        SyncFailure.sessionExpired => 'Session expirée : reconnectez-vous',
        _ => 'La synchronisation a échoué',
      },
      SyncState.idle =>
        lastSuccessAt == null
            ? 'Pas encore synchronisé'
            : 'Synchronisé à ${DateFormat.Hm().format(lastSuccessAt)}',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(syncStatusProvider);
    final isRunning = status.state == SyncState.running;

    return ListTile(
      leading: const Icon(Icons.sync_rounded),
      title: const Text('Synchronisation'),
      subtitle: Text(_describe(status)),
      trailing: IconButton(
        onPressed: isRunning
            ? null
            : () async {
                await ref.read(settingsViewModelProvider).synchronizeNow();
                if (!context.mounted) return;

                ref.invalidate(storageUsageProvider);
              },
        tooltip: 'Synchroniser maintenant',
        icon: const Icon(Icons.refresh_rounded),
      ),
    );
  }
}

class _TransferTile extends ConsumerWidget {
  const _TransferTile();

  String _describe(TransferStatus status) {
    final currentTitle = status.currentTitle;
    if (currentTitle != null) {
      final action = status.isCurrentUpload ? 'Envoi' : 'Téléchargement';
      return '$action de ${quote(currentTitle)}';
    }

    final pauseReason = status.pauseReason;
    if (pauseReason != null) return pauseReason;

    final pendingCount =
        status.pendingUploadCount + status.pendingDownloadCount;
    if (pendingCount == 0) return 'Toutes les musiques sont à jour';

    return '${pluralize(status.pendingUploadCount, 'musique', 'musiques')} à envoyer · '
        '${status.pendingDownloadCount} à télécharger';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kIsWeb) return const SizedBox.shrink();

    final status = ref.watch(transferStatusProvider);

    return ListTile(
      leading: const Icon(Icons.swap_vert_rounded),
      title: const Text('Fichiers de musique'),
      subtitle: Text(_describe(status)),
    );
  }
}

class _StorageTile extends ConsumerWidget {
  const _StorageTile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storageUsage = ref.watch(storageUsageProvider);

    return ListTile(
      leading: const Icon(Icons.cloud_outlined),
      title: const Text('Espace sur le serveur'),
      subtitle: Text(
        storageUsage.when(
          data: _describe,
          loading: () => 'Chargement…',
          error: (_, _) => 'Indisponible pour le moment',
        ),
      ),
    );
  }

  String _describe(StorageUsage usage) {
    final quotaBytes = usage.quotaBytes;
    final usedSpace = quotaBytes == null
        ? '${formatByteSize(usage.usedBytes)} utilisés'
        : '${formatByteSize(usage.usedBytes)} sur ${formatByteSize(quotaBytes)}';

    return '$usedSpace · ${pluralize(usage.uploadedTrackCount, 'musique', 'musiques')}';
  }
}

class _TransferSwitches extends ConsumerWidget {
  const _TransferSwitches();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (kIsWeb) return const SizedBox.shrink();

    final settings = ref.watch(appSettingsProvider);
    final viewModel = ref.read(settingsViewModelProvider);
    final isAndroid = defaultTargetPlatform == TargetPlatform.android;

    return Column(
      children: [
        SwitchListTile(
          value: settings.isUploadEnabled,
          onChanged: viewModel.setUploadEnabled,
          secondary: const Icon(Icons.cloud_upload_outlined),
          title: const Text('Envoyer mes musiques sur le serveur'),
          subtitle: const Text(
            'Pour les retrouver sur mes autres appareils et sur le web',
          ),
        ),
        SwitchListTile(
          value: settings.isDownloadEnabled,
          onChanged: viewModel.setDownloadEnabled,
          secondary: const Icon(Icons.cloud_download_outlined),
          title: const Text('Télécharger les musiques de mes autres appareils'),
          subtitle: const Text('Pour les écouter sans connexion'),
        ),
        if (isAndroid)
          SwitchListTile(
            value: settings.areMeteredTransfersAllowed,
            onChanged: viewModel.setMeteredTransfersAllowed,
            secondary: const Icon(Icons.signal_cellular_alt_rounded),
            title: const Text('Utiliser les données mobiles'),
            subtitle: const Text(
              'Sinon, les fichiers attendent une connexion Wi-Fi',
            ),
          ),
      ],
    );
  }
}

class _AccountActions extends ConsumerWidget {
  const _AccountActions();

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final isConfirmed = await showConfirmDialog(
      context,
      title: 'Se déconnecter ?',
      message:
          'Les musiques venues de vos autres appareils sont retirées de celui-ci. Vos musiques, '
          'playlists et fréquences restent sur le serveur, pour votre prochaine connexion.',
      confirmLabel: 'Se déconnecter',
    );
    if (!isConfirmed) return;

    await ref.read(settingsViewModelProvider).logout();
  }

  Future<void> _deleteServerLibrary(BuildContext context, WidgetRef ref) async {
    final isConfirmed = await showConfirmDialog(
      context,
      title: 'Supprimer vos musiques du serveur ?',
      message:
          'Toutes vos musiques, playlists et fréquences sont supprimées du serveur, puis vous êtes '
          'déconnecté. Les fichiers de vos appareils ne sont pas touchés. Cette action est '
          'définitive.',
    );
    if (!isConfirmed || !context.mounted) return;

    final viewModel = ref.read(settingsViewModelProvider);
    final isDeleted = await viewModel.deleteServerLibrary();
    if (!context.mounted) return;

    showMessage(
      context,
      isDeleted
          ? 'Vos musiques ont été supprimées du serveur'
          : 'La suppression a échoué. Réessayez plus tard.',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final errorColor = Theme.of(context).colorScheme.error;

    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.logout_rounded),
          title: const Text('Se déconnecter'),
          onTap: () => _logout(context, ref),
        ),
        ListTile(
          leading: Icon(Icons.delete_forever_outlined, color: errorColor),
          title: Text(
            'Supprimer mes musiques du serveur',
            style: TextStyle(color: errorColor),
          ),
          onTap: () => _deleteServerLibrary(context, ref),
        ),
      ],
    );
  }
}
