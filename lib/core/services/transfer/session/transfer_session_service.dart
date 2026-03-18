import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/services/transfer/models/transfer_runtime_models.dart';

class TransferSessionService extends GetxService {
  final FirebaseFunctions _functions;
  final FirebaseDatabase _db;
  final AuthService _authService;

  TransferSessionService({
    FirebaseFunctions? functions,
    FirebaseDatabase? db,
    AuthService? authService,
  })  : _functions = functions ?? FirebaseFunctions.instance,
        _db = db ?? Get.find<FirebaseDatabase>(),
        _authService = authService ?? Get.find<AuthService>();

  Future<String> createSession({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
    String? transferId,
  }) async {
    final result = await createSessionResult(
      recipientUid: recipientUid,
      recipientDeviceId: recipientDeviceId,
      senderDeviceId: senderDeviceId,
      transferId: transferId,
    );
    return result.transferId;
  }

  Future<TransferSessionCreateResult> createSessionResult({
    required String recipientUid,
    required String recipientDeviceId,
    required String senderDeviceId,
    String? transferId,
  }) async {
    final callable = _functions.httpsCallable('CreateTransferSession');
    final result = await callable.call({
      'recipientUid': recipientUid,
      'recipientDeviceId': recipientDeviceId,
      'senderDeviceId': senderDeviceId,
      if (transferId != null) 'transferId': transferId,
    });

    final sessionId = (result.data as Map?)?['transferId'] as String?;
    if (sessionId == null || sessionId.isEmpty) {
      throw Exception('Failed to create transfer session');
    }

    // Ensure RTDB session exists for signaling rules and receiver validation.
    // This is safe even if the Cloud Function already created the node.
    final senderUid = _authService.currentUser?.uid;
    TransferSessionRecord? sessionRecord;
    if (senderUid != null) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final expiresAt = now + 15 * 60 * 1000; // 15 minutes
      sessionRecord = TransferSessionRecord(
        recipientUid: recipientUid,
        recipientDeviceId: recipientDeviceId,
        senderDeviceId: senderDeviceId,
        createdAt: now,
        expiresAt: expiresAt,
        status: TransferProgressStatus.pending,
      );
      try {
        await _db
            .ref('transfer_sessions/$senderUid/$sessionId')
            .set(sessionRecord.toJson());
      } catch (e) {
        Get.log('TransferSessionService: RTDB session write failed: $e');
      }
    }

    return TransferSessionCreateResult(
      transferId: sessionId,
      sessionRecord: sessionRecord,
    );
  }
}
