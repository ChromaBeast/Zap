part of 'nearby_native_transport_service.dart';

/// Link codes and the offers made over them.
class _NearbyOfferState {
  /// Nearby's authentication token per connected endpoint. Both ends of one
  /// link see the same token; someone in between causes two different ones.
  final Map<String, String> linkCodes = {};

  /// Offers this device waits on, by offer id.
  final Map<String, _OutgoingNearbyOffer> outgoing = {};

  /// The one offer each endpoint may have open here.
  final Map<String, _IncomingNearbyOffer> incoming = {};

  /// Accepted files by endpoint and sender transfer id, not yet announced by
  /// a `file_meta`.
  final Map<String, Map<String, _NearbyApproval>> approved = {};

  /// Files that came without an offer, waiting for the next prompt.
  final Map<String, List<_IncomingNearbyMeta>> unprompted = {};
  final Map<String, Timer> promptTimers = {};
  final Map<String, _NearbyPrompt> openPrompts = {};

  /// Payloads turned away, with their endpoint, until Nearby reports the end.
  final Map<int, String> refused = {};
}

/// What the receiver takes, and whether it gets checksums after the payloads.
/// Both follow from one reading of its capabilities: a `hello` that arrives
/// while the sender is being asked changes neither.
typedef _NearbyClearance = ({Set<String> accepted, bool deferHash});

class _OutgoingNearbyOffer {
  _OutgoingNearbyOffer(this.id, this.endpointId, this.fileIds);

  final String id;
  final String endpointId;

  /// The transfer ids it lists; an answer can only name these.
  final Set<String> fileIds;
  final _answer = Completer<Set<String>>();

  /// The transfer ids the receiver takes; empty when it declined or left.
  Future<Set<String>> get answer => _answer.future;
  bool get isAnswered => _answer.isCompleted;

  void resolve(Set<String> accepted) {
    if (!_answer.isCompleted) _answer.complete(accepted);
  }
}

extension NearbyNativeTransportServiceOutgoingOffers
    on NearbyNativeTransportService {
  /// Answers the sender's code prompt in tests, in place of the dialog. The
  /// code is null for a receiver that shows none.
  @visibleForTesting
  static Future<bool?> Function(String? code)? debugConfirmCode;

  List<_PlannedNearbyFile> _planFiles(List<ShareableFile> files) {
    final stamp = DateTime.now().microsecondsSinceEpoch;
    return [
      for (var index = 0; index < files.length; index += 1)
        if (files[index].path case final String path when path.isNotEmpty)
          _PlannedNearbyFile(
            transferId: 'nearby_native_${stamp}_$index',
            file: files[index],
            path: path,
            index: index,
          ),
    ];
  }

  /// Returns what may be sent to [peer], once the user has
  /// confirmed the link's code here and the receiver has accepted. Throws a
  /// [NearbySendFailure] otherwise; no file payload has been sent then.
  Future<_NearbyClearance> _clearToSend(
    LocalNearbyPeer peer,
    List<_PlannedNearbyFile> files, {
    required String myUid,
  }) async {
    final endpointId = peer.address;
    final code = _offers.linkCodes[endpointId];
    if (code == null) {
      throw const NearbySendFailure(NearbySendResult(
          NearbySendStatus.safeFailure,
          detail: 'The connection has no code to compare.'));
    }
    final capabilities = await _peerCapabilities(endpointId);
    // Versions without offers show no code and take the file unasked, so the
    // sender is warned instead. A device can also only pretend to be one.
    final offer = capabilities.contains(NearbyNativeProtocol.offerCap)
        ? _OutgoingNearbyOffer(const Uuid().v4(), endpointId,
            {for (final file in files) file.transferId})
        : null;
    Timer? expiry;
    try {
      if (offer != null) {
        _offers.outgoing[offer.id] = offer;
        expiry = Timer(_timings.offerAnswer, () => offer.resolve(const {}));
        await _sendOffer(offer, files, myUid: myUid);
      }
      final confirmed = await _confirmLinkCode(peer, code, offer);
      if (confirmed != true) {
        final declined =
            confirmed == null && offer != null && offer.isAnswered;
        await _withdraw(endpointId, offer);
        throw NearbySendFailure(declined
            ? _receiverDeclined()
            : const NearbySendResult(NearbySendStatus.cancelled));
      }
      final accepted = offer == null
          ? {for (final file in files) file.transferId}
          : await offer.answer;
      if (accepted.isEmpty) throw NearbySendFailure(_receiverDeclined());
      // The code belongs to one link; a new link needs a new comparison.
      if (_offers.linkCodes[endpointId] != code) {
        throw const NearbySendFailure(NearbySendResult(NearbySendStatus.failed,
            detail: 'The connection to the other device was lost.'));
      }
      return (
        accepted: accepted,
        deferHash: capabilities.contains(NearbyNativeProtocol.deferredHashCap),
      );
    } finally {
      expiry?.cancel();
      if (offer != null) _offers.outgoing.remove(offer.id);
    }
  }

  NearbySendResult _receiverDeclined() => NearbySendResult(
      NearbySendStatus.rejected,
      detail: AppCopy.text('ui48eddaf4'));

  Future<void> _sendOffer(
    _OutgoingNearbyOffer offer,
    List<_PlannedNearbyFile> files, {
    required String myUid,
  }) async {
    final messages = NearbyNativeProtocol.offerMessages(
      offer.id,
      [
        for (final planned in files)
          {
            'transferId': planned.transferId,
            'fileName': planned.file.name,
            'relativePath': planned.file.normalizedRelativePath,
            'size': planned.file.size,
          },
      ],
      senderUid: myUid,
    );
    for (final message in messages) {
      await _sendControl(offer.endpointId, message);
    }
  }

  Future<bool?> _confirmLinkCode(
    LocalNearbyPeer peer,
    String code,
    _OutgoingNearbyOffer? offer,
  ) {
    final shownCode = offer == null ? null : code;
    final debugConfirm = debugConfirmCode;
    if (debugConfirm != null) return debugConfirm(shownCode);
    return NearbyCodeDialog.show(
      peerName: peer.displayName,
      code: shownCode,
      receiverAnswer: offer?.answer.then((accepted) => accepted.isNotEmpty),
    );
  }

  /// Takes the offer back and drops the link the sender did not trust.
  Future<void> _withdraw(String endpointId, _OutgoingNearbyOffer? offer) async {
    if (offer != null) {
      _offers.outgoing.remove(offer.id);
      try {
        await _sendControl(
            endpointId, NearbyNativeProtocol.offerCancelMessage(offer.id));
      } catch (error) {
        Zap.log('NearbyNativeTransport: offer cancel failed: $error');
      }
    }
    if (_endpointBusy(endpointId)) return;
    _connectedEndpoints.remove(endpointId);
    _forgetLink(endpointId);
    try {
      await _nearby.disconnectFromEndpoint(endpointId);
    } catch (error) {
      Zap.log('NearbyNativeTransport: disconnect failed: $error');
    }
    unawaited(_resumeRadios());
  }

  void _onOfferAnswer(String endpointId, NearbyNativePayloadMessage message) {
    final offer = _offers.outgoing[message['offerId']];
    if (offer == null || offer.endpointId != endpointId) return;
    final accepted = message['accepted'];
    offer.resolve(accepted is List
        ? offer.fileIds.intersection(accepted.toSet())
        : const <String>{});
  }

  /// Ends everything tied to the link with [endpointId].
  void _forgetLink(String endpointId) {
    _offers.linkCodes.remove(endpointId);
    _offers.approved.remove(endpointId);
    _offers.incoming.remove(endpointId)
      ?..expiry?.cancel()
      ..prompt.watch.markGone();
    for (final offer in _offers.outgoing.values.toList()) {
      if (offer.endpointId == endpointId) offer.resolve(const {});
    }
    _forgetEndpointDigests(endpointId);
  }

  Future<void> _recordSkippedByReceiver(
    LocalNearbyPeer peer,
    _PlannedNearbyFile planned,
  ) async {
    const detail = 'Skipped by receiver';
    _putTransfer(ActiveTransfer(
      routeLabel: 'Nearby',
      id: planned.transferId,
      fileName: planned.file.name,
      status: 'Skipped',
      progress: 0,
      isDownload: false,
      phase: TransferUiPhase.waiting,
      targetLabel: peer.displayName,
    ));
    await _completeOutgoing(
      _OutgoingNearbyTransfer(
        transferId: planned.transferId,
        payloadId: 0,
        file: planned.file,
        targetLabel: peer.displayName,
        endpointId: peer.address,
      ),
      status: 'skipped',
      detail: detail,
    );
  }
}
