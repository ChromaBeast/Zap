import 'package:flutter/widgets.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:flutter_background_service/flutter_background_service.dart';
import 'package:get_storage/get_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/firebase_options.dart';
import 'package:zap/app/bootstrap/firebase_emulator.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/requests/transfer_request_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'background_transfer_runner.dart';

@pragma('vm:entry-point')
void backgroundTransferMain(ServiceInstance service) async {
  // 1. Init Flutter bindings
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Init GetStorage (for settings/preferences)
  await GetStorage.init();
  AppCopy.language = GetStorage().read<String>('app.locale') ?? 'en';

  // 3. Init Firebase (essential for WebRTC and Firestore)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await connectFirebaseEmulators();

  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    Zap.log('backgroundTransferMain: No authenticated user. Stopping.');
    await service.stopSelf();
    return;
  }

  // 4. Register minimal services in our custom dependency manager (Zap)
  final authService =
      AuthService(auth: FirebaseAuth.instance, ownsLocalData: false);
  Zap.put<AuthService>(authService, permanent: true);

  final firebaseDb = FirebaseDatabase.instance;
  Zap.put<FirebaseDatabase>(firebaseDb, permanent: true);

  final firestore = FirebaseFirestore.instance;
  Zap.put<FirebaseFirestore>(firestore, permanent: true);

  final functions = FirebaseFunctions.instance;
  Zap.put<FirebaseFunctions>(functions, permanent: true);

  final requestService = TransferRequestService(
    db: firebaseDb,
    firestore: firestore,
    functions: functions,
    authService: authService,
  );
  Zap.put<TransferRequestService>(requestService, permanent: true);

  final receivePrefs = ReceivePreferencesService();
  Zap.put<ReceivePreferencesService>(receivePrefs, permanent: true);

  final telemetryService = TransferTelemetryService();
  Zap.put<TransferTelemetryService>(telemetryService, permanent: true);

  final logFileService = TransferLogFileService();
  await logFileService.init();
  Zap.put<TransferLogFileService>(logFileService, permanent: true);

  final historyService = HistoryService();
  await historyService.init();
  Zap.put<HistoryService>(historyService, permanent: true);

  final historyMetadataService = TransferHistoryMetadataService();
  Zap.put<TransferHistoryMetadataService>(historyMetadataService,
      permanent: true);

  // The notification Cancel action must reach transfers this isolate owns.
  final cancelRouter = TransferCancelRouter();
  final webrtcManager = WebRTCManager(
    auth: authService,
    db: firebaseDb,
    cancelRouter: cancelRouter,
  );
  Zap.put<WebRTCManager>(webrtcManager, permanent: true);

  // Put NotificationService so WebRTCManager can find it, but don't call its UI init()
  final notificationService = NotificationService(cancelRouter: cancelRouter);
  Zap.put<NotificationService>(notificationService, permanent: true);

  // Trigger runner to consume pending accept jobs
  final runner = BackgroundTransferRunner(service: service);
  await runner.drainPendingAccepts();

  // Shut down service once done
  await service.stopSelf();
}
