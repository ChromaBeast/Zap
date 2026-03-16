import 'package:cloud_functions/cloud_functions.dart';
import 'package:get/get.dart';

class TransferSessionService extends GetxService {
  final FirebaseFunctions _functions;

  TransferSessionService({FirebaseFunctions? functions})
      : _functions = functions ?? FirebaseFunctions.instance;

  Future<String> createSession({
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
    return sessionId;
  }
}
