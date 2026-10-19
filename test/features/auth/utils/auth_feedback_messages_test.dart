import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';

void main() {
  group('authFeedbackMessage', () {
    test(
        'Keychain failures explain the build issue without blaming credentials',
        () {
      final feedback = authFeedbackMessage(
        FirebaseAuthException(
            code: 'keychain-error', message: 'SecItemAdd -34018'),
        fallbackTitle: 'Login failed',
        fallbackDetail: 'Please try again.',
      );
      expect(feedback.detail, contains('Keychain'));
      expect(feedback.detail, contains('latest Mac build'));
      expect(feedback.detail, isNot(contains('password')));
      expect(feedback.detail, isNot(contains('-34018')));
    });
    test('Keychain failure guidance is localized in Hindi', () {
      AppCopy.language = 'hi';
      addTearDown(() {
        AppCopy.language = 'en';
      });
      final feedback = authFeedbackMessage(
        FirebaseAuthException(code: 'keychain-error'),
        fallbackTitle: 'Login failed',
        fallbackDetail: 'Please try again.',
      );
      expect(feedback.detail, contains('कीचेन'));
    });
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
