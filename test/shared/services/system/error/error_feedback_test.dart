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

  group('ErrorFeedbackMapper.readableDetail', () {
    test('keeps sentences written for people', () {
      expect(
        ErrorFeedbackMapper.readableDetail(
            '[firebase_functions/not-found] That user no longer exists.'),
        'That user no longer exists.',
      );
      expect(ErrorFeedbackMapper.readableDetail('Exception: File is too big'),
          'File is too big');
      expect(
          ErrorFeedbackMapper.readableDetail('ファイルを開けませんでした'), 'ファイルを開けませんでした');
    });

    test('drops codes, type names and stack fragments', () {
      for (final raw in [
        '[firebase_functions/internal] INTERNAL',
        'internal',
        "Null check operator used on a null value",
        "Instance of 'ZapCallableException'",
        'Bad state: rtc_peer_connection closed',
        'PlatformException(error, null, null, null)',
      ]) {
        expect(ErrorFeedbackMapper.readableDetail(raw), isNull, reason: raw);
      }
    });

    test('toast detail never shows a raw exception', () {
      final detail = ErrorFeedbackMapper.toastDetail(
          StateError('Bad state: rtc_peer_connection closed'));
      expect(detail, isNot(contains('rtc_peer_connection')));
    });
  });
}
