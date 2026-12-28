import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_outcome.dart';
import 'dart:convert';
import 'dart:math' show Random;
import 'dart:io'
    show
        File,
        Directory,
        IOSink,
        Platform,
        FileMode,
        FileSystemException,
        RandomAccessFile;
import 'package:flutter/foundation.dart'
    show kDebugMode, kIsWeb, listEquals, visibleForTesting;
import 'package:flutter/widgets.dart' show WidgetsBinding, AppLifecycleState;
import 'dart:typed_data';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:file_picker/file_picker.dart';
import 'signaling/webrtc_signaling_service.dart';
import 'signaling/webrtc_signaling_models.dart';
import 'signaling/webrtc_incoming_candidate_router.dart';
import 'turn/turn_credentials_service.dart';
import 'models/webrtc_transfer_admission.dart';
import 'models/webrtc_transfer_admission_policy.dart';
import 'models/webrtc_transfer_admission_registry.dart';
import 'models/webrtc_browser_receive_buffer.dart';
import 'models/webrtc_transfer_models.dart';
import 'models/webrtc_incoming_approvals.dart';
import 'models/webrtc_custom_ice_servers.dart';
import 'models/webrtc_transfer_session.dart';
import 'models/webrtc_transfer_session_store.dart';
import 'transfer/webrtc_chunk_cipher_factory.dart';
import 'package:zap/shared/native/native_crypto_kill_switch.dart';
import 'models/webrtc_chunk_cipher.dart';
import 'lan/webrtc_lan_handshake.dart';
import 'lan/webrtc_lan_links.dart';
import 'models/webrtc_incremental_digest.dart';
import 'transfer/webrtc_incremental_digest_factory.dart';
import 'transfer/webrtc_adaptive_send_window.dart';
import 'transfer/webrtc_compression_policy.dart';
import 'transfer/webrtc_gzip_worker.dart';
import 'models/webrtc_stream_inflater.dart';

import 'package:zap/shared/utils/web_file_saver.dart'
    if (dart.library.js_interop) 'package:zap/shared/utils/web_file_saver_web.dart'
    if (dart.library.io) 'package:zap/shared/utils/web_file_saver_io.dart';
import 'package:zap/shared/utils/compression_utils.dart';
import 'package:zap/shared/utils/macos_quarantine.dart';

import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as d;
import 'package:path/path.dart' as p;
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/services/system/history/history_file_actions_service.dart';
import 'package:zap/shared/database/database.dart';

import 'package:zap/features/transfers/shared/services/transfer/transport/connection_preferences.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/notification/models/transfer_notification_stage.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_diagnostics_policy.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_telemetry_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/transfer_performance_reporting_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/connection_timing_report.dart';
import 'package:zap/features/transfers/shared/services/transfer/telemetry/connection_timing_reporter.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/utils/download_directory.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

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
part 'connection/webrtc_connection_handler_init.dart';
part 'connection/webrtc_connection_handler_connect.dart';
part 'connection/webrtc_connection_handler_connect_helpers.dart';
part 'connection/webrtc_connection_handler_data.dart';
part 'connection/webrtc_connection_handler_data_messages.dart';
part 'connection/webrtc_connection_handler_slot.dart';
part 'connection/webrtc_connection_handler_wait.dart';
part 'connection/webrtc_connection_handler_utils.dart';
part 'connection/webrtc_connection_lifecycle.dart';
part 'connection/webrtc_connection_diagnostics.dart';
part 'connection/webrtc_connection_diagnostics_helpers.dart';
part 'connection/webrtc_connection_cleanup.dart';
part 'transfer/webrtc_transfer_sender.dart';
part 'transfer/webrtc_transfer_sender_helper.dart';
part 'transfer/webrtc_transfer_sender_tuning.dart';
part 'transfer/webrtc_transfer_sender_integrity.dart';
part 'transfer/webrtc_transfer_sender_progress.dart';
part 'transfer/webrtc_transfer_sender_payload.dart';
part 'transfer/webrtc_transfer_trailer.dart';
part 'lan/webrtc_lan_crypto.dart';
part 'lan/webrtc_lan_sender.dart';
part 'lan/webrtc_lan_receiver.dart';
part 'transfer/webrtc_transfer_crypto.dart';
part 'transfer/webrtc_transfer_crypto_init.dart';
part 'transfer/webrtc_transfer_sender_flow_control.dart';
part 'transfer/webrtc_transfer_sender_history.dart';
part 'transfer/webrtc_transfer_receiver.dart';
part 'transfer/webrtc_transfer_receiver_control.dart';
part 'transfer/webrtc_transfer_receiver_cancel.dart';
part 'transfer/webrtc_transfer_receiver_interrupt.dart';
part 'transfer/webrtc_transfer_receiver_disk.dart';
part 'transfer/webrtc_transfer_receiver_web.dart';
part 'transfer/webrtc_transfer_receiver_history.dart';
part 'transfer/webrtc_transfer_receiver_paths.dart';
part 'transfer/webrtc_transfer_receiver_digest.dart';
part 'transfer/webrtc_transfer_receiver_inflate.dart';
part 'transfer/webrtc_transfer_crypto_helpers.dart';
part 'transfer/webrtc_transfer_crypto_models.dart';
part 'signaling/webrtc_session_validation.dart';

class WebRTCManager extends AppResource
    with
        _WebRTCManagerConnectionState,
        _WebRTCManagerTurnConfigurationRefresh,
        _WebRTCManagerRtcConfiguration,
        _WebRTCManagerTransferState {
  final AuthService? _auth;
  final FirebaseDatabase _db;
  final Future<RTCPeerConnection> Function(Map<String, dynamic>)
      _peerConnectionFactory;
  @override
  TurnCredentialsService? _turnCredentialsService;

  static WebRTCManager get to => Zap.find<WebRTCManager>();

  WebRTCManager({
    AuthService? auth,
    WebRTCSignalingService? signaling,
    FirebaseDatabase? db,
    TurnCredentialsService? turnCredentialsService,
    Future<RTCPeerConnection> Function(Map<String, dynamic>)?
        peerConnectionFactory,
    TransferCancelRouter? cancelRouter,
  })  : _auth = auth,
        _db = db ?? FirebaseDatabase.instance,
        _peerConnectionFactory = peerConnectionFactory ?? createPeerConnection,
        _turnCredentialsService = turnCredentialsService,
        _cancelRouter = cancelRouter {
    _signaling = signaling;
    cancelRouter?.register('webrtc', _cancelRoute);
  }

  final TransferCancelRouter? _cancelRouter;
  late final TransferCanceller _cancelRoute = _cancelRoutedTransfer;

  @override
  void onInit() {
    super.onInit();
    final auth = _auth ?? Zap.find<AuthService>();

    _authSub = auth.userChanges.listen((user) {
      if (user != null) {
        if (_signaling == null) {
          _signaling = WebRTCSignalingService(user.uid, db: _db);
          if (_myDeviceId != null) {
            unawaited(_signaling!.listen(_myDeviceId!));
          }
        }
        Zap.log(
            'WebRTC: Proactive TURN configuration refresh triggered on user login');
        unawaited(_refreshTurnConfiguration().catchError((e) {
          Zap.log('WebRTC: Proactive TURN refresh failed on login: $e');
        }));
      } else if (user == null) {
        _closePreparedPeerConnection();
        _turnCredentialsService?.clearCache();
        _clearResolvedTurnCredentials();
        _signaling?.dispose();
        _signaling = null;
      }
    });

    final user = auth.currentUser;
    if (user != null) {
      _signaling = WebRTCSignalingService(user.uid, db: _db);
      Zap.log(
          'WebRTC: Proactive TURN configuration refresh triggered on onInit');
      unawaited(_refreshTurnConfiguration().catchError((e) {
        Zap.log('WebRTC: Proactive TURN refresh failed on onInit: $e');
      }));
    }
  }

  bool get hasActiveTransfers {
    return _sessionStore.entries
        .any((entry) => _sessionHasLiveArtifacts(entry.value));
  }

  @override
  void onClose() {
    dispose();
  }

  @override
  void dispose() {
    _cancelRouter?.unregister('webrtc', _cancelRoute);
    _closePreparedPeerConnection();
    _authSub?.cancel();
    _networkSubscription?.cancel();
    _resetConnectionArtifacts(
      reason: 'dispose',
      preserveTransferSlot: false,
    );
    _signaling?.dispose();
    _signaling = null;
    super.dispose();
  }
}
