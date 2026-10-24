import 'package:zap/l10n/app_copy.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_callable_exception.dart';

class AuthFeedbackMessage {
  final String title;
  final String detail;

  const AuthFeedbackMessage({
    required this.title,
    required this.detail,
  });
}

AuthFeedbackMessage authFeedbackMessage(
  Object error, {
  required String fallbackTitle,
  required String fallbackDetail,
}) {
  if (error is FirebaseAuthException) {
    if (error.code == 'keychain-error') {
      final hi = AppCopy.language.startsWith('hi');
      return AuthFeedbackMessage(
        title: fallbackTitle,
        detail: hi
            ? 'ज़ैप सुरक्षित कीचेन तक नहीं पहुँच सका। नया Mac बिल्ड इंस्टॉल करें और macOS के पूछने पर कीचेन की अनुमति दें।'
            : 'Zap could not access secure Keychain storage. Install the latest Mac build and approve macOS Keychain access if prompted.',
      );
    }
    final message = switch (error.code) {
      "invalid-email" => AppCopy.text('ui7f914f2a'),
      "user-not-found" => AppCopy.text('uif481a681'),
      "wrong-password" => AppCopy.text('uif481a681'),
      "invalid-credential" => AppCopy.text('ui8e631098'),
      "invalid-login-credentials" => AppCopy.text('ui8e631098'),
      "user-disabled" => AppCopy.text('uid3bc332e'),
      "email-already-in-use" => AppCopy.text('ui956341cc'),
      "weak-password" => AppCopy.text('uic9e0e45c'),
      "too-many-requests" => AppCopy.text('ui3d1de66e'),
      "network-request-failed" => AppCopy.text('ui48ef35cc'),
      "operation-not-allowed" => AppCopy.text('ui12b2ce2a'),
      "credential-already-in-use" => AppCopy.text('uidac1b838'),
      "requires-recent-login" => AppCopy.text('uia7731081'),
      "expired-action-code" => AppCopy.text('ui637088ba'),
      "invalid-action-code" => AppCopy.text('uia20799ab'),
      _ => null,
    };

    if (message != null) {
      return AuthFeedbackMessage(
        title: fallbackTitle,
        detail: message,
      );
    }
  }

  if (error is ZapCallableException) {
    final message = switch (error.code) {
      "already-exists" => AppCopy.text('ui1553cfbc'),
      "failed-precondition" => AppCopy.text('ui3cf999d2'),
      "invalid-argument" => AppCopy.text('uib583a9e3'),
      "permission-denied" => AppCopy.text('uib3c04cad'),
      "unauthenticated" => AppCopy.text('uiad7b0fa9'),
      "unavailable" => AppCopy.text('ui452214db'),
      _ => error.message.isNotEmpty ? error.message : null,
    };

    if (message != null) {
      return AuthFeedbackMessage(
        title: fallbackTitle,
        detail: message,
      );
    }
  }

  return AuthFeedbackMessage(
    title: fallbackTitle,
    detail: fallbackDetail,
  );
}
