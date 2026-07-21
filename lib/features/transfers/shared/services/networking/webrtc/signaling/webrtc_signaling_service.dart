import 'dart:async';
import 'package:firebase_database/firebase_database.dart';
import 'package:zap/shared/state/zap.dart';
import 'webrtc_signaling_models.dart';

part 'webrtc_signaling_queue.dart';

typedef OfferSignalingCallback = void Function(WebRTCOfferSignal data);
typedef AnswerSignalingCallback = void Function(WebRTCAnswerSignal data);
typedef IceCandidateSignalingCallback = void Function(
    WebRTCIceCandidateSignal data);

class WebRTCSignalingService {
  static const int maxCandidatesPerBatch = 20;

  final FirebaseDatabase _db;
  final String _userId;
  final Duration candidateBatchWindow;
  StreamSubscription? _subscription;
  String? _listeningDeviceId;
  bool _isListening = false;
  final Map<String, List<WebRTCIceCandidateSignal>> _pendingCandidateSignals =
      {};
  final Map<String, bool> _pendingCandidateBatchingSupport = {};
  final Map<String, Timer> _candidateBatchTimers = {};
  // Tracks how many batches have already been flushed per key so we can
  // apply a tiered delay: fast on the first flush, slower on later ones.
  final Map<String, int> _candidateBatchFlushCount = {};
  // Callback invoked when the first signal of any type is received.
  // Used to pre-warm TURN credentials before offer handling begins.
  void Function()? onFirstSignalReceived;
  String get userId => _userId;
  bool get isListening => _isListening;
  String? get listeningDeviceId => _listeningDeviceId;
  OfferSignalingCallback? onOffer;
  AnswerSignalingCallback? onAnswer;
  IceCandidateSignalingCallback? onIceCandidate;
  WebRTCSignalingService(
    this._userId, {
    FirebaseDatabase? db,
    this.candidateBatchWindow = const Duration(milliseconds: 200),
  }) : _db = db ?? Zap.find<FirebaseDatabase>();

  /// Purges all stale signals for this device, then starts listening for
  /// new signals written after [listen] is called.
  Future<void> listen(String deviceId) async {
    _subscription?.cancel();
    _isListening = false;
    _listeningDeviceId = null;
    final ref = _db.ref('signaling/$_userId/$deviceId');
    Zap.log(
        'WebRTC Signaling: Listening on signaling/$_userId/$deviceId for inbound messages');
    try {
      await ref.remove();
    } catch (e) {
      Zap.log('WebRTC Signaling: Could not purge stale signals: $e');
    }
    final startTime = DateTime.now().millisecondsSinceEpoch;
    _subscription = ref.onChildAdded.listen((event) {
      try {
        final signal = WebRTCSignalMessage.fromMap(event.snapshot.value as Map);
        Zap.log('WebRTC Signaling: Received ${signal.type}'
            ' transfer=${signal.transferId}'
            ' fromUser=${signal.senderId}'
            ' fromDevice=${signal.senderDeviceId}');
        if (signal.timestamp < startTime) {
          event.snapshot.ref.remove().catchError((_) {});
          return;
        }
        if (signal.senderId.trim().isEmpty) {
          Zap.log('WebRTC Signaling: Dropping message with missing senderId');
          return;
        }
        onFirstSignalReceived?.call();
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
    // Tiered batch window: fast on the first flush, progressively slower later.
    final flushCount = _candidateBatchFlushCount[key] ?? 0;
    final baseWindowMs =
        candidateBatchWindow.inMilliseconds.clamp(1, 5000).toInt();
    final tieredWindow = Duration(
      milliseconds: flushCount == 0
          ? baseWindowMs
          : flushCount == 1
              ? (baseWindowMs * 2).clamp(1, 5000).toInt()
              : (baseWindowMs * 3).clamp(1, 5000).toInt(),
    );
    _candidateBatchTimers[key] = Timer(tieredWindow, () {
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
    _candidateBatchFlushCount.clear();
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
    return [targetUserId, targetDeviceId, senderDeviceId, transferId].join('|');
  }
}
