part of '../notification_service.dart';

/// Whether a push addressed to [recipientUid] is for an account other than the
/// one on this device. The server sends to a stored token, which can outlive a
/// sign-out that happened offline.
///
/// [revocationPending] marks a sign-out that could not invalidate the token.
/// Without it a missing user is not proof of a sign-out: the session may not
/// have been restored yet, and dropping the push would lose a real request.
@visibleForTesting
bool isPushForAnotherAccount({
  required String? recipientUid,
  required String? signedInUid,
  required bool revocationPending,
}) {
  final recipient = recipientUid?.trim() ?? '';
  if (recipient.isEmpty) return false;
  if (signedInUid == null) return revocationPending;
  return signedInUid != recipient;
}

bool _isForAnotherAccount(NotificationPayload? payload) {
  if (payload is! TransferRequestNotificationPayload) return false;
  final foreign = isPushForAnotherAccount(
    recipientUid: payload.recipientUid,
    signedInUid: _signedInUid(),
    revocationPending:
        GetStorage().read<bool>(NotificationService._tokenRevocationKey) ==
            true,
  );
  if (foreign) Zap.log('NotificationService: push is for another account');
  return foreign;
}

String? _signedInUid() {
  try {
    return FirebaseAuth.instance.currentUser?.uid;
  } catch (e) {
    Zap.log('NotificationService: no auth session to check: ${e.runtimeType}');
    return null;
  }
}
