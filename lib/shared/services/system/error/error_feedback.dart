import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

enum ErrorKind {
  timeout,
  network,
  permission,
  auth,
  storage,
  unavailable,
  validation,
  unknown,
}

class ErrorFeedback {
  const ErrorFeedback({
    required this.kind,
    required this.title,
    required this.detail,
  });

  final ErrorKind kind;
  final String title;
  final String detail;
}

class ErrorFeedbackMapper {
  ErrorFeedbackMapper._();

  static ErrorFeedback classify(
    Object error, {
    required String fallbackTitle,
    String? fallbackDetail,
  }) {
    if (error is TimeoutException) {
      return ErrorFeedback(
        kind: ErrorKind.timeout,
        title: fallbackTitle,
        detail: 'The operation timed out. Check connection and try again.',
      );
    }
    if (error is SocketException) {
      return ErrorFeedback(
        kind: ErrorKind.network,
        title: fallbackTitle,
        detail: 'Network unavailable. Reconnect and retry.',
      );
    }
    if (error is FileSystemException) {
      return ErrorFeedback(
        kind: ErrorKind.storage,
        title: fallbackTitle,
        detail:
            'Storage access failed. Check file availability and permissions.',
      );
    }
    if (error is PlatformException) {
      final code = error.code.toLowerCase();
      if (_isPermission(code, error.message)) {
        return ErrorFeedback(
          kind: ErrorKind.permission,
          title: fallbackTitle,
          detail: 'Permission is required to continue. Update access settings.',
        );
      }
      if (_isUnavailable(code, error.message)) {
        return ErrorFeedback(
          kind: ErrorKind.unavailable,
          title: fallbackTitle,
          detail: 'Service is temporarily unavailable. Try again shortly.',
        );
      }
      return ErrorFeedback(
        kind: ErrorKind.unknown,
        title: fallbackTitle,
        detail: _cleanDetail(error.message ?? error.toString(), fallbackDetail),
      );
    }
    if (error is FirebaseException) {
      final code = error.code.toLowerCase();
      if (_isPermission(code, error.message)) {
        return ErrorFeedback(
          kind: ErrorKind.permission,
          title: fallbackTitle,
          detail: 'Access was denied. Verify account permissions and retry.',
        );
      }
      if (_isAuth(code, error.message)) {
        return ErrorFeedback(
          kind: ErrorKind.auth,
          title: fallbackTitle,
          detail: 'Authentication expired. Sign in again and retry.',
        );
      }
      if (_isNetwork(code, error.message)) {
        return ErrorFeedback(
          kind: ErrorKind.network,
          title: fallbackTitle,
          detail: 'Unable to reach the service. Check connection and retry.',
        );
      }
      if (_isUnavailable(code, error.message)) {
        return ErrorFeedback(
          kind: ErrorKind.unavailable,
          title: fallbackTitle,
          detail: 'Service is currently unavailable. Retry in a moment.',
        );
      }
      return ErrorFeedback(
        kind: ErrorKind.unknown,
        title: fallbackTitle,
        detail: _cleanDetail(error.message ?? error.toString(), fallbackDetail),
      );
    }

    final raw = error.toString().toLowerCase();
    if (_isPermission(raw, raw)) {
      return ErrorFeedback(
        kind: ErrorKind.permission,
        title: fallbackTitle,
        detail: 'Permission is required to continue. Update access settings.',
      );
    }
    if (_isNetwork(raw, raw)) {
      return ErrorFeedback(
        kind: ErrorKind.network,
        title: fallbackTitle,
        detail: 'Network issue detected. Check connection and retry.',
      );
    }
    if (_isUnavailable(raw, raw)) {
      return ErrorFeedback(
        kind: ErrorKind.unavailable,
        title: fallbackTitle,
        detail: 'Service is unavailable right now. Try again shortly.',
      );
    }
    if (raw.contains('invalid') || raw.contains('format')) {
      return ErrorFeedback(
        kind: ErrorKind.validation,
        title: fallbackTitle,
        detail: 'Invalid input or unsupported data. Please verify and retry.',
      );
    }

    return ErrorFeedback(
      kind: ErrorKind.unknown,
      title: fallbackTitle,
      detail: _cleanDetail(error.toString(), fallbackDetail),
    );
  }

  static void showToast(
    Object error, {
    required String fallbackTitle,
    String? fallbackDetail,
  }) {
    final feedback = classify(
      error,
      fallbackTitle: fallbackTitle,
      fallbackDetail: fallbackDetail,
    );
    AppToast.error(feedback.title, detail: feedback.detail);
  }

  static bool _isPermission(String codeOrText, String? message) {
    final text = '$codeOrText ${message ?? ''}'.toLowerCase();
    return text.contains('permission') || text.contains('denied');
  }

  static bool _isAuth(String codeOrText, String? message) {
    final text = '$codeOrText ${message ?? ''}'.toLowerCase();
    return text.contains('unauth') ||
        text.contains('auth') ||
        text.contains('token') ||
        text.contains('sign in') ||
        text.contains('login');
  }

  static bool _isNetwork(String codeOrText, String? message) {
    final text = '$codeOrText ${message ?? ''}'.toLowerCase();
    return text.contains('network') ||
        text.contains('socket') ||
        text.contains('offline') ||
        text.contains('connection');
  }

  static bool _isUnavailable(String codeOrText, String? message) {
    final text = '$codeOrText ${message ?? ''}'.toLowerCase();
    return text.contains('unavailable') ||
        text.contains('internal') ||
        text.contains('service');
  }

  static String _cleanDetail(String raw, String? fallbackDetail) {
    final firstLine = raw.split('\n').first.trim();
    if (firstLine.isEmpty || firstLine.length > 140) {
      return fallbackDetail ?? 'Something went wrong. Please retry.';
    }
    return firstLine;
  }
}
