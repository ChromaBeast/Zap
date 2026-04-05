import 'dart:async';
import 'dart:convert';
import 'dart:io'
    show File, Directory, IOSink, Platform, FileMode, FileSystemException;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:typed_data';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:file_picker/file_picker.dart';
import 'signaling/webrtc_signaling_service.dart';
import 'signaling/webrtc_signaling_models.dart';
import 'signaling/webrtc_incoming_candidate_router.dart';
import 'turn/turn_credentials_service.dart';
import 'models/webrtc_transfer_admission.dart';
import 'models/webrtc_transfer_admission_policy.dart';
import 'models/webrtc_transfer_admission_registry.dart';
import 'models/webrtc_transfer_models.dart';
import 'models/webrtc_transfer_session.dart';
import 'models/webrtc_transfer_session_store.dart';

import 'package:unishare_app/shared/utils/web_file_saver.dart'
    if (dart.library.js_interop) 'package:unishare_app/shared/utils/web_file_saver_web.dart'
    if (dart.library.io) 'package:unishare_app/shared/utils/web_file_saver_io.dart';
import 'package:unishare_app/shared/utils/compression_utils.dart';

import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as d;
import 'package:path/path.dart' as p;
import 'package:unishare_app/shared/services/system/history/history_service.dart';
import 'package:unishare_app/shared/services/system/history/history_file_actions_service.dart';
import 'package:unishare_app/shared/database/database.dart';

import 'package:get/get.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/transfers/shared/services/notification/notification_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:unishare_app/shared/utils/download_directory.dart';
import 'package:unishare_app/shared/utils/transfer_checksum.dart';
import 'package:unishare_app/shared/utils/transfer_string_utils.dart';

part 'state/webrtc_manager_connection_state.dart';
part 'state/webrtc_manager_rtc_configuration.dart';
part 'state/webrtc_manager_turn_configuration_refresh.dart';
part 'state/webrtc_manager_transfer_state.dart';
part 'state/webrtc_manager_listeners.dart';
part 'state/webrtc_transfer_slot.dart';
part 'state/webrtc_transfer_session_state.dart';
part 'state/webrtc_transfer_coordinator.dart';
part 'state/webrtc_transfer_logging.dart';
part 'state/webrtc_transfer_logging_pretty.dart';
part 'signaling/webrtc_signaling_handler.dart';
part 'signaling/webrtc_signaling_handler_candidates.dart';
part 'connection/webrtc_connection_handler.dart';
part 'connection/webrtc_connection_handler_init.dart';
part 'connection/webrtc_connection_handler_connect.dart';
part 'connection/webrtc_connection_handler_connect_helpers.dart';
part 'connection/webrtc_connection_handler_data.dart';
part 'connection/webrtc_connection_handler_wait.dart';
part 'connection/webrtc_connection_handler_utils.dart';
part 'connection/webrtc_connection_lifecycle.dart';
part 'connection/webrtc_connection_diagnostics.dart';
part 'connection/webrtc_connection_diagnostics_helpers.dart';
part 'connection/webrtc_connection_cleanup.dart';
part 'transfer/webrtc_transfer_sender.dart';
part 'transfer/webrtc_transfer_sender_flow_control.dart';
part 'transfer/webrtc_transfer_sender_history.dart';
part 'transfer/webrtc_transfer_receiver.dart';
part 'transfer/webrtc_transfer_receiver_control.dart';
part 'transfer/webrtc_transfer_receiver_disk.dart';
part 'transfer/webrtc_transfer_receiver_history.dart';
part 'transfer/webrtc_transfer_receiver_paths.dart';
part 'signaling/webrtc_session_validation.dart';

class WebRTCManager extends GetxService
    with
        _WebRTCManagerConnectionState,
        _WebRTCManagerTurnConfigurationRefresh,
        _WebRTCManagerRtcConfiguration,
        _WebRTCManagerTransferState {
  final AuthService? _auth;
  final FirebaseDatabase _db;
  @override
  TurnCredentialsService? _turnCredentialsService;

  static WebRTCManager get to => Get.find<WebRTCManager>();

  WebRTCManager({
    AuthService? auth,
    WebRTCSignalingService? signaling,
    FirebaseDatabase? db,
    TurnCredentialsService? turnCredentialsService,
  })  : _auth = auth,
        _db = db ?? FirebaseDatabase.instance,
        _turnCredentialsService = turnCredentialsService {
    _signaling = signaling;
  }

  bool tryAcquireTransferAdmission(WebRTCTransferAdmission admission) {
    if (hasActiveTransferAdmission) {
      _recoverStaleTransferAdmission(admission.context);
    }
    final decision = _admissionPolicy.canAcquire(
      active: activeTransferAdmissions,
      requested: admission,
    );
    if (!decision.allowed) {
      final activeAdmission = activeTransferAdmission;
      _logTransferState('transfer_admission_busy', data: {
        'requestedContext': admission.context,
        'requestedKind': admission.kind.name,
        'requestedTransferId': admission.transferId,
        'activeContext': activeAdmission?.context,
        'activeKind': activeAdmission?.kind.name,
        'activeTransferId': activeAdmission?.transferId,
        'activeAdmissionCount': activeTransferAdmissions.length,
        'policyReason': decision.reason,
      });
      return false;
    }
    _admissionRegistry.add(admission);
    _logTransferState('transfer_admission_acquired', data: {
      'context': admission.context,
      'kind': admission.kind.name,
      'transferId': admission.transferId,
      'activeAdmissionCount': activeTransferAdmissions.length,
    });
    return true;
  }

  bool tryAcquireTransferSlot(String context) {
    return tryAcquireTransferAdmission(WebRTCTransferAdmission(
      context: context,
      kind: WebRTCTransferAdmissionKind.unknown,
    ));
  }

  void releaseTransferAdmission({
    String? reason,
    String? context,
    String? transferId,
  }) {
    final previousAdmission = context != null
        ? activeTransferAdmissions
            .where((admission) => admission.context == context)
            .cast<WebRTCTransferAdmission?>()
            .firstWhere((admission) => admission != null, orElse: () => null)
        : transferId != null
            ? activeTransferAdmissions
                .where((admission) => admission.transferId == transferId)
                .cast<WebRTCTransferAdmission?>()
                .firstWhere((admission) => admission != null,
                    orElse: () => null)
            : activeTransferAdmission;
    if (previousAdmission == null) return;
    final previousContext = previousAdmission.context;
    final previousKind = previousAdmission.kind.name;
    final previousTransferId = previousAdmission.transferId;
    final peerState = _peerConnection?.connectionState;
    final iceState = _peerConnection?.iceConnectionState;
    final dataState = _dataChannel?.state;
    final hasLingeringArtifacts = _peerConnection != null ||
        _dataChannel != null ||
        _activeTransferSessionId != null;
    if (hasLingeringArtifacts) {
      _resetConnectionArtifacts(
        reason: reason == null
            ? 'release_transfer_admission'
            : 'release_transfer_admission_$reason',
        preserveTransferSlot: false,
        targetTransferSessionId: previousTransferId,
      );
    } else {
      _admissionRegistry.removeByContext(previousAdmission.context);
      _activeTransferSessionId = null;
      _remoteDeviceId = null;
      _remoteUserId = null;
      _remoteDisplayName = null;
      _incomingTransferId = null;
      _bufferedIncomingRequest = null;
      _queuedCandidates.clear();
      _preSessionCandidates.clear();
      _pendingOfferTransferIds.clear();
    }

    _logTransferState('transfer_admission_released', data: {
      'previousContext': previousContext,
      'previousKind': previousKind,
      'previousTransferId': previousTransferId,
      if (reason != null) 'reason': reason,
      'activeAdmissionCount': activeTransferAdmissions.length,
      'peerState': peerState?.toString(),
      'iceState': iceState?.toString(),
      'dataState': dataState?.toString(),
    });
  }

  void releaseTransferSlot({String? reason}) {
    releaseTransferAdmission(reason: reason);
  }

  @override
  void onInit() {
    super.onInit();
    final auth = _auth ?? Get.find<AuthService>();

    _authSub = auth.userChanges.listen((user) {
      if (user != null && _signaling == null) {
        _signaling = WebRTCSignalingService(user.uid);
        if (_myDeviceId != null) {
          unawaited(_signaling!.listen(_myDeviceId!));
        }
      } else if (user == null) {
        _turnCredentialsService?.clearCache();
        _clearResolvedTurnCredentials();
        _signaling?.dispose();
        _signaling = null;
      }
    });

    final user = auth.currentUser;
    if (user != null) {
      _signaling = WebRTCSignalingService(user.uid);
    }
  }

  @override
  void onClose() {
    dispose();
    super.onClose();
  }

  void dispose() {
    _authSub?.cancel();
    _networkSubscription?.cancel();
    _resetConnectionArtifacts(
      reason: 'dispose',
      preserveTransferSlot: false,
    );
    _signaling?.dispose();
    _signaling = null;
  }
}
