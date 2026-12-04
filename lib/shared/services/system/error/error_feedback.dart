import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/shared/state/zap.dart';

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
        detail: AppCopy.text('ui4941342a'),
      );
    }
    if (error is SocketException) {
      return ErrorFeedback(
        kind: ErrorKind.network,
        title: fallbackTitle,
        detail: AppCopy.text('uia7c8539'),
      );
    }
    if (error is FileSystemException) {
      return ErrorFeedback(
        kind: ErrorKind.storage,
        title: fallbackTitle,
        detail: AppCopy.text('ui20fb27c9'),
      );
    }
    if (error is PlatformException) {
      final code = error.code.toLowerCase();
      if (_isPermission(code, error.message)) {
        return ErrorFeedback(
          kind: ErrorKind.permission,
          title: fallbackTitle,
          detail: AppCopy.text('ui79280c61'),
        );
      }
      if (_isUnavailable(code, error.message)) {
        return ErrorFeedback(
          kind: ErrorKind.unavailable,
          title: fallbackTitle,
          detail: AppCopy.text('ui7fc42596'),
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
          detail: AppCopy.text('ui73a78f5c'),
        );
      }
      if (_isAuth(code, error.message)) {
        return ErrorFeedback(
          kind: ErrorKind.auth,
          title: fallbackTitle,
          detail: AppCopy.text('ui4877bc61'),
        );
      }
      if (_isNetwork(code, error.message)) {
        return ErrorFeedback(
          kind: ErrorKind.network,
          title: fallbackTitle,
          detail: AppCopy.text('uib61a81f9'),
        );
      }
      if (_isUnavailable(code, error.message)) {
        return ErrorFeedback(
          kind: ErrorKind.unavailable,
          title: fallbackTitle,
          detail: AppCopy.text('uibaf32f26'),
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
        detail: AppCopy.text('ui79280c61'),
      );
    }
    if (_isNetwork(raw, raw)) {
      return ErrorFeedback(
        kind: ErrorKind.network,
        title: fallbackTitle,
        detail: AppCopy.text('uib3e407d5'),
      );
    }
    if (_isUnavailable(raw, raw)) {
      return ErrorFeedback(
        kind: ErrorKind.unavailable,
        title: fallbackTitle,
        detail: AppCopy.text('ui6a8b7280'),
      );
    }
    if (raw.contains('invalid') || raw.contains('format')) {
      return ErrorFeedback(
        kind: ErrorKind.validation,
        title: fallbackTitle,
        detail: AppCopy.text('ui4670fe76'),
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

  /// A plain-language detail line for a toast about [error]. The raw error
  /// is kept out of the UI and left as a Crashlytics breadcrumb instead.
  static String toastDetail(Object error) {
    Zap.log('Error toast: ${error.runtimeType}');
    return classify(error, fallbackTitle: '').detail;
  }

  static final _codePrefix = RegExp(r'^\[[^\]]*\]\s*');
  static final _typePrefix = RegExp(r'^[A-Za-z]*(Exception|Error):\s*');
  static final _ascii = RegExp(r'^[\x00-\x7F]+$');
  static final _technical = RegExp(
    r'[\[\]{}<>_#]|://|\bnull\b|Instance of|\.dart|0x[0-9a-f]',
    caseSensitive: false,
  );

  /// The first line of [raw] with error-code and type prefixes removed, or
  /// null when what is left reads like a code, stack fragment or type name.
  static String? readableDetail(String raw) {
    var line = raw.split('\n').first.trim();
    line = line.replaceFirst(_codePrefix, '').replaceFirst(_typePrefix, '');
    // A lone ASCII word ("internal", "unavailable") is a code, not a sentence.
    // Scripts written without spaces (Japanese, Chinese) still pass.
    final loneWord = !line.contains(' ') && _ascii.hasMatch(line);
    final readable = line.length >= 4 &&
        line.length <= 140 &&
        !loneWord &&
        !_technical.hasMatch(line) &&
        !_shouting(line);
    return readable ? line : null;
  }

  /// All caps ("INTERNAL", "DEADLINE EXCEEDED") reads as a code. Scripts
  /// without case, such as Japanese, never count as shouting.
  static bool _shouting(String line) =>
      line.toUpperCase() == line && line.toLowerCase() != line;

  static String _cleanDetail(String raw, String? fallbackDetail) =>
      readableDetail(raw) ?? fallbackDetail ?? AppCopy.text('uiae9f3da4');
}
