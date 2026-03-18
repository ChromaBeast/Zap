import 'dart:async';
import 'dart:convert';
import 'dart:io' show File, Directory, IOSink, Platform, FileMode;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:typed_data';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import 'webrtc_signaling_service.dart';

import '../../utils/web_file_saver.dart'
    if (dart.library.js_interop) '../../utils/web_file_saver_web.dart'
    if (dart.library.io) '../../utils/web_file_saver_io.dart';
import '../../utils/compression_utils.dart';

import 'package:uuid/uuid.dart';
import 'package:drift/drift.dart' as d;
import 'package:unishare_app/core/services/history/history_service.dart';
import 'package:unishare_app/core/database/database.dart';

import 'package:get/get.dart';
import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/services/notification/notification_service.dart';
import 'package:unishare_app/core/services/transfer/transfer_telemetry_service.dart';
import 'package:unishare_app/core/utils/transfer_string_utils.dart';

part 'webrtc_signaling_handler.dart';
part 'webrtc_connection_handler.dart';
part 'webrtc_connection_handler_init.dart';
part 'webrtc_connection_handler_connect.dart';
part 'webrtc_connection_handler_data.dart';
part 'webrtc_connection_handler_utils.dart';
part 'webrtc_transfer_sender.dart';
part 'webrtc_transfer_receiver.dart';
part 'webrtc_transfer_receiver_disk.dart';

class WebRTCManager extends GetxService {
  final AuthService? _auth;
  final FirebaseDatabase _db;
  WebRTCSignalingService? _signaling;
  RTCPeerConnection? _peerConnection;
  RTCDataChannel? _dataChannel;

  static WebRTCManager get to => Get.find<WebRTCManager>();

  WebRTCManager({
    AuthService? auth,
    WebRTCSignalingService? signaling,
    FirebaseDatabase? db,
  })  : _auth = auth,
        _signaling = signaling,
        _db = db ?? FirebaseDatabase.instance;

  StreamSubscription? _networkSubscription;
  StreamSubscription? _authSub;

  final Map<String, dynamic> _config = {
    'iceServers': [
      {'urls': 'stun:stun.l.google.com:19302'},
      {'urls': 'stun:stun1.l.google.com:19302'},
      {'urls': 'stun:stun2.l.google.com:19302'},
      {'urls': 'stun:stun.cloudflare.com:3478'},
      {
        'urls': [
          'turn:turn.sheershjaiswal.in:3478?transport=udp',
          'turn:turn.sheershjaiswal.in:3478?transport=tcp',
          'turns:turn.sheershjaiswal.in:5349?transport=tcp',
        ],
        'username': 'sheersh',
        'credential': 'sheersh123',
      },
      {
        'urls': [
          'turn:openrelay.metered.ca:80',
          'turn:openrelay.metered.ca:443',
          'turn:openrelay.metered.ca:443?transport=tcp',
        ],
        'username': 'openrelayproject',
        'credential': 'openrelayproject',
      },
    ],
    'iceTransportPolicy': 'all',
  };

  final RxString connectionState = ''.obs;
  final RxString iceConnectionState = ''.obs;
  final RxString iceGatheringState = ''.obs;
  final RxString dataChannelState = ''.obs;
  final List<Map<String, dynamic>> _debugEvents = [];

  // Transfer State
  dynamic _fileSink; // IOSink on mobile, List<int> on web
  int _receivedBytes = 0;
  int _expectedSize = 0;
  String? _incomingFileName;
  bool _isCompressed = false;
  final List<int> _webReceivedChunks = [];

  /// True when the sender's 'end' signal has arrived but we have not yet
  /// received all expected bytes. Finalization is deferred until the
  /// last chunk arrives (fixes stuck-at-41% on Android).
  bool _endSignalPending = false;

  static const int _maxFileSizeBytes = 2 * 1024 * 1024 * 1024; // 2 GB

  final List<RTCIceCandidate> _queuedCandidates = [];

  final List<void Function(String transferId, double progress)>
      _progressListeners = [];
  final List<void Function(String transferId, int receivedBytes, int totalBytes)>
      _resumeListeners = [];
  final List<void Function(String transferId, int offset, int totalBytes)>
      _senderResumeListeners = [];
  final List<void Function(String path)> _fileReceivedListeners = [];
  final List<bool Function(String fileName, String deviceId, int size,
      String transferId, String? remoteUserId)> _incomingRequestHandlers = [];

  Map<String, dynamic>? _bufferedIncomingRequest;
  String? _incomingTransferId;

  void addProgressListener(
          void Function(String transferId, double progress) listener) =>
      _progressListeners.add(listener);
  void removeProgressListener(
          void Function(String transferId, double progress) listener) =>
      _progressListeners.remove(listener);

  void addResumeListener(void Function(
          String transferId, int receivedBytes, int totalBytes) listener) =>
      _resumeListeners.add(listener);
  void removeResumeListener(void Function(
          String transferId, int receivedBytes, int totalBytes) listener) =>
      _resumeListeners.remove(listener);

  void addSenderResumeListener(
          void Function(String transferId, int offset, int totalBytes)
              listener) =>
      _senderResumeListeners.add(listener);
  void removeSenderResumeListener(
          void Function(String transferId, int offset, int totalBytes)
              listener) =>
      _senderResumeListeners.remove(listener);

  void addFileReceivedListener(void Function(String path) listener) =>
      _fileReceivedListeners.add(listener);
  void removeFileReceivedListener(void Function(String path) listener) =>
      _fileReceivedListeners.remove(listener);

  void addIncomingFileRequestHandler(
      bool Function(String fileName, String deviceId, int size,
              String transferId, String? remoteUserId)
          handler) {
    _incomingRequestHandlers.add(handler);
    _tryFlushBufferedRequest();
  }

  void removeIncomingFileRequestHandler(
          bool Function(String fileName, String deviceId, int size,
                  String transferId, String? remoteUserId)
              handler) =>
      _incomingRequestHandlers.remove(handler);

  bool _dispatchIncomingRequest(Map<String, dynamic> request) {
    for (final handler in List.of(_incomingRequestHandlers)) {
      if (handler(
        request['fileName'],
        request['deviceId'],
        request['size'],
        request['transferId'],
        request['remoteUserId'],
      )) {
        return true;
      }
    }
    return false;
  }

  void _tryFlushBufferedRequest() {
    if (_bufferedIncomingRequest == null) return;
    Get.log('WebRTC: Flushing buffered incoming request');
    if (_dispatchIncomingRequest(_bufferedIncomingRequest!)) {
      _bufferedIncomingRequest = null;
    }
  }

  Completer<int>? _transferAcceptanceCompleter;

  String? _myDeviceId;
  String? _remoteDeviceId;
  String? _remoteUserId;
  String? _remoteDisplayName;
  bool _isInitiator = false;
  int _autoAcceptRemaining = 0;
  String? _activeTransferSessionId;

  void setAutoAcceptNext() => _autoAcceptRemaining = 1;

  void setAutoAcceptForCount(int count) {
    if (count <= 0) return;
    _autoAcceptRemaining = count;
  }

  PlatformFile? _hostedFile;
  void setHostedFile(PlatformFile? file) => _hostedFile = file;

  RTCDataChannelState? get currentDataChannelState => _dataChannel?.state;
  List<Map<String, dynamic>> get debugEvents => List.unmodifiable(_debugEvents);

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
        _signaling?.dispose();
        _signaling = null;
      }
    });

    final user = auth.currentUser;
    if (user != null) {
      _signaling = WebRTCSignalingService(user.uid);
    }
  }

  void dispose() {
    _authSub?.cancel();
    _networkSubscription?.cancel();
    _peerConnection?.close();
    _signaling?.dispose();
  }

  void _logTransferState(String stage,
      {String? transferId, Map<String, dynamic>? data}) {
    final effectiveTransferId =
        transferId ?? _incomingTransferId ?? _activeTransferSessionId;
    final event = <String, dynamic>{
      'stage': stage,
      'timestamp': DateTime.now().toIso8601String(),
      if (effectiveTransferId != null) 'transferId': effectiveTransferId,
      if (_activeTransferSessionId != null) 'sessionId': _activeTransferSessionId,
      if (_myDeviceId != null) 'myDeviceId': _myDeviceId,
      if (_remoteDeviceId != null) 'remoteDeviceId': _remoteDeviceId,
      if (_remoteUserId != null) 'remoteUserId': _remoteUserId,
      'initiator': _isInitiator,
      'connectionState': connectionState.value,
      'iceConnectionState': iceConnectionState.value,
      'iceGatheringState': iceGatheringState.value,
      'dataChannelState': dataChannelState.value,
      if (data != null) ...data,
    };
    _debugEvents.add(event);
    if (_debugEvents.length > 250) {
      _debugEvents.removeAt(0);
    }
    Get.log('TransferState: $event');

    if (effectiveTransferId != null &&
        Get.isRegistered<TransferTelemetryService>()) {
      final telemetry = Get.find<TransferTelemetryService>();
      telemetry.event(
        effectiveTransferId,
        'webrtc_$stage',
        data: {
          if (_activeTransferSessionId != null)
            'sessionId': _activeTransferSessionId,
          if (_myDeviceId != null) 'myDeviceId': _myDeviceId,
          if (_remoteDeviceId != null) 'remoteDeviceId': _remoteDeviceId,
          if (_remoteUserId != null) 'remoteUserId': _remoteUserId,
          'initiator': _isInitiator,
          'connectionState': connectionState.value,
          'iceConnectionState': iceConnectionState.value,
          'iceGatheringState': iceGatheringState.value,
          'dataChannelState': dataChannelState.value,
          if (data != null) ...data,
        },
      );
    }
  }

  String _candidateType(RTCIceCandidate candidate) {
    final value = candidate.candidate ?? '';
    final match = RegExp(r'typ ([a-zA-Z0-9]+)').firstMatch(value);
    return match?.group(1) ?? 'unknown';
  }
}

