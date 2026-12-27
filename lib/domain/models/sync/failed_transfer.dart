import 'package:anthos_app/domain/models/tracks/track.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'failed_transfer.freezed.dart';

/// Why a music file could not be transferred.
enum TransferFailure {
  /// The file to send is larger than what the server accepts.
  tooLarge('Fichier trop volumineux pour le serveur'),

  /// The file to send is not where it was found on the device.
  missingOnDevice('Fichier introuvable sur cet appareil'),

  /// The server does not have the file to download.
  missingOnServer('Fichier absent du serveur'),

  /// The file downloaded is not the expected music: cut short, or changed on the server.
  damaged('Fichier reçu incomplet ou abîmé'),

  /// The server refused the request.
  refused('Fichier refusé par le serveur'),

  /// The server failed while it handled the request.
  serverError('Erreur du serveur'),

  /// The request could not even be written.
  invalidRequest('Demande impossible à envoyer au serveur');

  const TransferFailure(this.label);

  /// The reason, written for the user.
  final String label;
}

/// A track whose music file could not be transferred, and why.
@freezed
abstract class FailedTransfer with _$FailedTransfer {
  const factory FailedTransfer({
    required Track track,
    required TransferFailure failure,
  }) = _FailedTransfer;
}
