import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:zap/shared/state/zap.dart';

/// Whether the user can choose to stay signed in on this platform.
///
/// Only the web can end a session when the browser closes, which matters on a
/// shared computer. The apps always stay signed in, so they show no choice.
bool get canChooseToStaySignedIn => kIsWeb;

/// Keeps the next web sign-in for this browser tab only when [remember] is
/// false. Does nothing in the apps.
Future<void> applyStaySignedIn(bool remember, {FirebaseAuth? auth}) async {
  if (!canChooseToStaySignedIn) return;
  try {
    await (auth ?? FirebaseAuth.instance).setPersistence(
      remember ? Persistence.LOCAL : Persistence.SESSION,
    );
  } catch (error) {
    // The browser may refuse storage; signing in still works for this tab.
    Zap.log('Auth: could not set sign-in persistence: $error');
  }
}
