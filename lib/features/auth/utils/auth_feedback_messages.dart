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
    final message = switch (error.code) {
      'invalid-email' => 'Enter a valid email address.',
      'user-not-found' => 'The email or password is incorrect.',
      'wrong-password' => 'The email or password is incorrect.',
      'invalid-credential' => 'Check your email and password, then try again.',
      'invalid-login-credentials' =>
        'Check your email and password, then try again.',
      'user-disabled' => 'This account has been disabled.',
      'email-already-in-use' =>
        'Could not create the account. Try signing in or use a different email.',
      'weak-password' => 'Choose a stronger password.',
      'too-many-requests' =>
        'Too many attempts. Please wait a moment and try again.',
      'network-request-failed' => 'Check your connection and try again.',
      'operation-not-allowed' => 'Email and password sign-in is not enabled.',
      'credential-already-in-use' =>
        'That sign-in method is already linked to another account.',
      'requires-recent-login' => 'Please sign in again to continue.',
      'expired-action-code' => 'This link has expired. Request a new one.',
      'invalid-action-code' =>
        'This link is no longer valid. Request a new one.',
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
      'already-exists' => 'Username is already taken. Please choose another.',
      'failed-precondition' => 'Username requirements not met.',
      'invalid-argument' => 'Username format is invalid.',
      'permission-denied' =>
        'You do not have permission to perform this action.',
      'unauthenticated' => 'Please sign in to continue.',
      'unavailable' => 'Service temporarily unavailable. Try again later.',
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
