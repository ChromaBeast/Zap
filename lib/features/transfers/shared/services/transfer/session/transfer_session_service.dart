import 'package:cloud_functions/cloud_functions.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';

class TransferSessionService extends GetxService {
  final FirebaseFunctions _functions;
  final AuthService _authService;

  TransferSessionService({
    FirebaseFunctions? functions,
    AuthService? authService,
  })  : _functions = functions ?? FirebaseFunctions.instance,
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
    final authorizationMode =
        ((result.data as Map?)?['authorizationMode'] as String?) ??
            TransferAuthorizationMode.unknown;
    final networkHintHash =
        (result.data as Map?)?['networkHintHash'] as String?;

    final senderUid = _authService.currentUser?.uid;
    TransferSessionRecord? sessionRecord;
    if (senderUid != null) {
      final now = DateTime.now().millisecondsSinceEpoch;
      final expiresAt = now + 15 * 60 * 1000;
      sessionRecord = TransferSessionRecord(
        recipientUid: recipientUid,
        recipientDeviceId: recipientDeviceId,
        senderDeviceId: senderDeviceId,
        createdAt: now,
        expiresAt: expiresAt,
        status: TransferProgressStatus.pending,
        authorizationMode: authorizationMode,
        networkHintHash: networkHintHash,
      );
    }

    return TransferSessionCreateResult(
      transferId: sessionId,
      sessionRecord: sessionRecord,
    );
  }
}
