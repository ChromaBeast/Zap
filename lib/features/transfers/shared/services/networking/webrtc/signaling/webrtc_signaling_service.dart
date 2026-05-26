import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'webrtc_signaling_models.dart';

typedef OfferSignalingCallback = void Function(WebRTCOfferSignal data);
typedef AnswerSignalingCallback = void Function(WebRTCAnswerSignal data);
typedef IceCandidateSignalingCallback = void Function(
    WebRTCIceCandidateSignal data);

class _QueuedCandidateBatch {
  _QueuedCandidateBatch({
    required this.targetUserId,
    required this.targetDeviceId,
    required this.senderDeviceId,
    required this.transferId,
    required this.allowBatching,
    required this.candidates,
  });
  final String targetUserId;
  final String targetDeviceId;
  final String senderDeviceId;
  final String transferId;
  final bool allowBatching;
  final List<WebRTCIceCandidateSignal> candidates;
}

class WebRTCSignalingService {
  static const int maxCandidatesPerBatch = 20;

  final FirebaseDatabase _db;
  final String _userId;
  StreamSubscription? _subscription;
  final Duration _candidateBatchWindow;
  String? _listeningDeviceId;
  bool _isListening = false;
  final Map<String, List<WebRTCIceCandidateSignal>> _pendingCandidateSignals =
      {};
  final Map<String, bool> _pendingCandidateBatchingSupport = {};
  final Map<String, Timer> _candidateBatchTimers = {};
  String get userId => _userId;
  bool get isListening => _isListening;
  String? get listeningDeviceId => _listeningDeviceId;
  OfferSignalingCallback? onOffer;
  AnswerSignalingCallback? onAnswer;
  IceCandidateSignalingCallback? onIceCandidate;
  WebRTCSignalingService(
    this._userId, {
    FirebaseDatabase? db,
    Duration candidateBatchWindow = const Duration(milliseconds: 200),
  })  : _db = db ?? Zap.find<FirebaseDatabase>(),
        _candidateBatchWindow = candidateBatchWindow;

  /// Purges all stale signals for this device, then starts listening for
  /// new signals written after [listen] is called.
  Future<void> listen(String deviceId) async {
    _subscription?.cancel();
    _isListening = false;
    _listeningDeviceId = null;
    final ref = _db.ref('signaling/$_userId/$deviceId');
    Zap.log(
        'WebRTC Signaling: Listening on signaling/$_userId/$deviceId for inbound messages');
    // Eagerly delete any leftover messages from previous sessions so they are
    // never processed. This is safe because each signal is only relevant for
    // one session and is deleted after processing anyway.
    try {
      await ref.remove();
    } catch (e) {
      Zap.log('WebRTC Signaling: Could not purge stale signals: $e');
    }
    // Record a startup timestamp — any message written before this point
    // (in the rare race where a write sneaks in before our remove completes)
    // will be silently discarded and cleaned up.
    final startTime = DateTime.now().millisecondsSinceEpoch;
    _subscription = ref.onChildAdded.listen((event) {
      try {
        final signal = WebRTCSignalMessage.fromMap(event.snapshot.value as Map);
        Zap.log('WebRTC Signaling: Received ${signal.type}'
            ' transfer=${signal.transferId}'
            ' fromUser=${signal.senderId}'
            ' fromDevice=${signal.senderDeviceId}');
        // Ignore messages that pre-date this listening session.
        if (signal.timestamp < startTime) {
          event.snapshot.ref.remove().catchError((_) {});
          return;
        }
        // Security: drop messages with a missing or empty senderId —
        // the RTDB rule already enforces this at write time, but we add a
        // client-side guard for defence-in-depth.
        if (signal.senderId.trim().isEmpty) {
          Zap.log('WebRTC Signaling: Dropping message with missing senderId');
          return;
        }
        switch (signal) {
          case final WebRTCOfferSignal offer:
            onOffer?.call(offer);
            break;
          case final WebRTCAnswerSignal answer:
            onAnswer?.call(answer);
            break;
          case final WebRTCIceCandidateSignal candidate:
            onIceCandidate?.call(candidate);
            break;
          case final WebRTCIceCandidateBatchSignal batch:
            for (final candidate in batch.candidates) {
              onIceCandidate?.call(candidate);
            }
            break;
          default:
            Zap.log('WebRTC Signaling: Ignoring unsupported signal');
        }
      } catch (e) {
        Zap.log('WebRTC Signaling: Error handling message: $e');
      } finally {
        // Always try to remove — catch permission errors gracefully.
        event.snapshot.ref.remove().catchError((e) {
          Zap.log('WebRTC Signaling: Could not delete signal: $e');
        });
      }
    }, onError: (e) {
      _isListening = false;
      Zap.log(
          'WebRTC Signaling: listen failed for signaling/$_userId/$deviceId: $e');
    });
    _listeningDeviceId = deviceId;
    _isListening = true;
  }

  Future<void> sendOffer(
      String targetUserId,
      String targetDeviceId,
      String senderDeviceId,
      String transferId,
      WebRTCOfferSignal offerData) async {
    Zap.log('WebRTC Signaling: Sending offer'
        ' transfer=$transferId'
        ' targetUser=$targetUserId'
        ' targetDevice=$targetDeviceId'
        ' senderDevice=$senderDeviceId');
    // Write to recipient's inbox
    await _db.ref('signaling/$targetUserId/$targetDeviceId').push().set({
      ...offerData.toJson(),
      'senderId': _userId,
      'senderDeviceId': senderDeviceId,
      'transferId': transferId,
      'ts': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> sendAnswer(
      String targetUserId,
      String targetDeviceId,
      String senderDeviceId,
      String transferId,
      WebRTCAnswerSignal answerData) async {
    Zap.log('WebRTC Signaling: Sending answer'
        ' transfer=$transferId'
        ' targetUser=$targetUserId'
        ' targetDevice=$targetDeviceId'
        ' senderDevice=$senderDeviceId');
    await _db.ref('signaling/$targetUserId/$targetDeviceId').push().set({
      ...answerData.toJson(),
      'senderId': _userId,
      'senderDeviceId': senderDeviceId,
      'transferId': transferId,
      'ts': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> sendCandidate(
    String targetUserId,
    String targetDeviceId,
    String senderDeviceId,
    String transferId,
    WebRTCIceCandidateSignal candidateData, {
    bool allowBatching = false,
  }) async {
    final key = _candidateBatchKey(
      targetUserId: targetUserId,
      targetDeviceId: targetDeviceId,
      senderDeviceId: senderDeviceId,
      transferId: transferId,
    );
    final pending = _pendingCandidateSignals.putIfAbsent(
      key,
      () => <WebRTCIceCandidateSignal>[],
    );
    pending.add(WebRTCIceCandidateSignal(
      senderId: _userId,
      senderDeviceId: senderDeviceId,
      transferId: transferId,
      timestamp: DateTime.now().millisecondsSinceEpoch,
      candidate: candidateData.candidate,
      sdpMid: candidateData.sdpMid,
      sdpMLineIndex: candidateData.sdpMLineIndex,
    ));
    _pendingCandidateBatchingSupport[key] =
        (_pendingCandidateBatchingSupport[key] ?? false) || allowBatching;
    _candidateBatchTimers[key]?.cancel();
    _candidateBatchTimers[key] = Timer(_candidateBatchWindow, () {
      unawaited(_flushCandidateBatch(
        targetUserId: targetUserId,
        targetDeviceId: targetDeviceId,
        senderDeviceId: senderDeviceId,
        transferId: transferId,
      ));
    });
  }

  void dispose() {
    for (final timer in _candidateBatchTimers.values) {
      timer.cancel();
    }
    _candidateBatchTimers.clear();
    _pendingCandidateSignals.clear();
    _pendingCandidateBatchingSupport.clear();
    _subscription?.cancel();
    _isListening = false;
    _listeningDeviceId = null;
  }

  String _candidateBatchKey({
    required String targetUserId,
    required String targetDeviceId,
    required String senderDeviceId,
    required String transferId,
  }) {
    return [
      targetUserId,
      targetDeviceId,
      senderDeviceId,
      transferId,
    ].join('|');
  }

  Future<void> _flushCandidateBatch({
    required String targetUserId,
    required String targetDeviceId,
    required String senderDeviceId,
    required String transferId,
  }) async {
    final key = _candidateBatchKey(
      targetUserId: targetUserId,
      targetDeviceId: targetDeviceId,
      senderDeviceId: senderDeviceId,
      transferId: transferId,
    );
    final signals = _pendingCandidateSignals.remove(key);
    final allowBatching = _pendingCandidateBatchingSupport.remove(key) ?? false;
    final timer = _candidateBatchTimers.remove(key);
    timer?.cancel();
    if (signals == null || signals.isEmpty) {
      return;
    }
    final batch = _QueuedCandidateBatch(
      targetUserId: targetUserId,
      targetDeviceId: targetDeviceId,
      senderDeviceId: senderDeviceId,
      transferId: transferId,
      allowBatching: allowBatching,
      candidates: List<WebRTCIceCandidateSignal>.of(signals),
    );
    await _sendCandidateBatch(batch);
  }

  Future<void> _sendCandidateBatch(_QueuedCandidateBatch batch) async {
    Zap.log('WebRTC Signaling: Sending candidate batch'
        ' transfer=${batch.transferId}'
        ' targetUser=${batch.targetUserId}'
        ' targetDevice=${batch.targetDeviceId}'
        ' senderDevice=${batch.senderDeviceId}'
        ' allowBatching=${batch.allowBatching}'
        ' count=${batch.candidates.length}');
    final shouldSendBatch = batch.allowBatching && batch.candidates.length > 1;
    if (!shouldSendBatch) {
      for (final candidate in batch.candidates) {
        await _db
            .ref('signaling/${batch.targetUserId}/${batch.targetDeviceId}')
            .push()
            .set(
              WebRTCIceCandidateSignal(
                senderId: _userId,
                senderDeviceId: batch.senderDeviceId,
                transferId: batch.transferId,
                timestamp: candidate.timestamp,
                candidate: candidate.candidate,
                sdpMid: candidate.sdpMid,
                sdpMLineIndex: candidate.sdpMLineIndex,
              ).toJson(),
            );
      }
      return;
    }
    for (var index = 0;
        index < batch.candidates.length;
        index += maxCandidatesPerBatch) {
      final end = (index + maxCandidatesPerBatch < batch.candidates.length)
          ? index + maxCandidatesPerBatch
          : batch.candidates.length;
      final message = WebRTCIceCandidateBatchSignal(
        senderId: _userId,
        senderDeviceId: batch.senderDeviceId,
        transferId: batch.transferId,
        timestamp: DateTime.now().millisecondsSinceEpoch,
        candidates: batch.candidates.sublist(index, end),
      ).toJson();
      await _db
          .ref('signaling/${batch.targetUserId}/${batch.targetDeviceId}')
          .push()
          .set(message);
    }
  }
}
