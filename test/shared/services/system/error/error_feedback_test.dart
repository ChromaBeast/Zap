import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';

void main() {
  group('ErrorFeedbackMapper.classify', () {
    test('classifies timeout exceptions', () {
      final feedback = ErrorFeedbackMapper.classify(
        TimeoutException('operation timed out'),
        fallbackTitle: 'Transfer failed',
      );

      expect(feedback.kind, ErrorKind.timeout);
      expect(feedback.title, 'Transfer failed');
    });

    test('classifies socket failures as network errors', () {
      final feedback = ErrorFeedbackMapper.classify(
        const SocketException('No route to host'),
        fallbackTitle: 'Transfer failed',
      );

      expect(feedback.kind, ErrorKind.network);
    });

    test('classifies permission platform exceptions', () {
      final feedback = ErrorFeedbackMapper.classify(
        PlatformException(
          code: 'permission-denied',
          message: 'Permission denied by user',
        ),
        fallbackTitle: 'Failed to pick files',
      );

      expect(feedback.kind, ErrorKind.permission);
    });

    test('classifies firebase unauthenticated errors', () {
      final feedback = ErrorFeedbackMapper.classify(
        FirebaseException(
          plugin: 'cloud_functions',
          code: 'unauthenticated',
          message: 'Sign in required to continue',
        ),
        fallbackTitle: 'Transfer failed',
      );

      expect(feedback.kind, ErrorKind.auth);
    });

    test('classifies firebase unavailable errors', () {
      final feedback = ErrorFeedbackMapper.classify(
        FirebaseException(
          plugin: 'cloud_functions',
          code: 'unavailable',
          message: 'Service temporarily unavailable',
        ),
        fallbackTitle: 'Transfer failed',
      );

      expect(feedback.kind, ErrorKind.unavailable);
    });

    test('uses fallback detail for long unknown errors', () {
      final longMessage = 'x' * 200;
      final feedback = ErrorFeedbackMapper.classify(
        Exception(longMessage),
        fallbackTitle: 'Operation failed',
        fallbackDetail: 'Please retry.',
      );

      expect(feedback.kind, ErrorKind.unknown);
      expect(feedback.detail, 'Please retry.');
    });
  });
}
