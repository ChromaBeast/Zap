import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';

void main() {
  group('authFeedbackMessage', () {
    test('does not disclose whether the email exists on login', () {
      final userMissing = authFeedbackMessage(
        FirebaseAuthException(code: 'user-not-found'),
        fallbackTitle: 'Login failed',
        fallbackDetail: 'Please try again.',
      );
      final wrongPassword = authFeedbackMessage(
        FirebaseAuthException(code: 'wrong-password'),
        fallbackTitle: 'Login failed',
        fallbackDetail: 'Please try again.',
      );

      expect(userMissing.detail, 'The email or password is incorrect.');
      expect(wrongPassword.detail, 'The email or password is incorrect.');
    });
  });
}
