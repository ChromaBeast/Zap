import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:zap/shared/state/zap.dart';

/// Host of the Firebase Local Emulator Suite, set with
/// `--dart-define=FIREBASE_EMULATOR_HOST=<host>`. Empty means production.
const String kFirebaseEmulatorHost = String.fromEnvironment(
  'FIREBASE_EMULATOR_HOST',
);

/// Whether this build talks to the local emulators instead of production.
bool get firebaseEmulatorEnabled => kFirebaseEmulatorHost.trim().isNotEmpty;

/// Returns the trimmed emulator host from [raw], or null when it is blank.
String? parseFirebaseEmulatorHost(String raw) {
  final host = raw.trim();
  return host.isEmpty ? null : host;
}

const int _authPort = 9099;
const int _firestorePort = 8080;
const int _databasePort = 9000;
const int _functionsPort = 5001;

/// Points Auth, Firestore, Realtime Database and Functions at the emulators.
///
/// Call right after every `Firebase.initializeApp`. No-op unless
/// `FIREBASE_EMULATOR_HOST` is set. Safe to call again on hot restart.
Future<void> connectFirebaseEmulators({
  String host = kFirebaseEmulatorHost,
  FirebaseApp? app,
}) async {
  final emulatorHost = parseFirebaseEmulatorHost(host);
  if (emulatorHost == null) return;
  final firebaseApp = app ?? Firebase.app();
  try {
    await FirebaseAuth.instanceFor(app: firebaseApp)
        .useAuthEmulator(emulatorHost, _authPort);
  } catch (e) {
    Zap.log('Firebase emulator: auth already connected or failed: $e');
  }
  try {
    FirebaseFirestore.instanceFor(app: firebaseApp)
        .useFirestoreEmulator(emulatorHost, _firestorePort);
  } catch (e) {
    Zap.log('Firebase emulator: firestore already connected or failed: $e');
  }
  try {
    // The SDK derives the namespace from the app's databaseURL
    // (`<project>-default-rtdb`), so the seed script writes to that name.
    FirebaseDatabase.instanceFor(app: firebaseApp)
        .useDatabaseEmulator(emulatorHost, _databasePort);
  } catch (e) {
    Zap.log('Firebase emulator: database already connected or failed: $e');
  }
  try {
    FirebaseFunctions.instanceFor(app: firebaseApp)
        .useFunctionsEmulator(emulatorHost, _functionsPort);
  } catch (e) {
    Zap.log('Firebase emulator: functions already connected or failed: $e');
  }
  Zap.log('Firebase emulators connected at $emulatorHost');
}
