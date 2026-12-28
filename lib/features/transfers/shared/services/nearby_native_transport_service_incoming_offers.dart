part of 'nearby_native_transport_service.dart';

/// Files a sender asks to send, collected from its `offer` messages.
class _IncomingNearbyOffer {
  _IncomingNearbyOffer(this.id);

  /// More files than this in one offer are declined.
  static const maxFiles = 2000;

  final String id;
  final files = <String, _AnnouncedNearbyFile>{};
  final prompt = _NearbyPrompt();
  bool valid = true;

  /// Runs until the last part is here.
  Timer? expiry;
  bool complete = false;

  void add(Object? rawFiles) {
    if (rawFiles is! List) {
      valid = false;
      return;
    }
    for (final raw in rawFiles) {
      final file = raw is Map ? _AnnouncedNearbyFile.tryParse(raw) : null;
      if (file == null ||
          files.length >= maxFiles ||
          files.containsKey(file.remoteId)) {
        valid = false;
        return;
      }
      files[file.remoteId] = file;
    }
  }
}

/// The user's yes to one file of the offer [offerId].
typedef _NearbyApproval = ({
  String offerId,
  _AnnouncedNearbyFile file,
  _AcceptedIncomingNearbyTransfer saveTo,
});

/// An open accept prompt. [payloadIds] lists the payloads it is about; it
/// closes once all of them are gone.
class _NearbyPrompt {
  final watch = TransferOfferWatch();
  final Set<int> payloadIds = {};
}

extension NearbyNativeTransportServiceIncomingOffers
    on NearbyNativeTransportService {
  void _onOffer(String endpointId, NearbyNativePayloadMessage message) {
    final id =
        OfflineNearbyPresenceLimits.boundedString(message['offerId'], 64);
    if (id == null) return;
    final open = _offers.incoming[endpointId];
    if (open != null && (open.id != id || open.complete)) {
      // One question at a time per device.
      if (open.id != id) unawaited(_answerOffer(endpointId, id, const []));
      return;
    }
    final offer = open ?? _openOffer(endpointId, id);
    offer.add(message['files']);
    if (message['last'] != true && offer.valid) return;
    offer.complete = true;
    offer.expiry?.cancel();
    if (!offer.valid ||
        offer.files.isEmpty ||
        !_admitsSender(message['senderUid'])) {
      _offers.incoming.remove(endpointId);
      unawaited(_answerOffer(endpointId, id, const []));
      return;
    }
    unawaited(_promptOffer(endpointId, offer));
  }

  _IncomingNearbyOffer _openOffer(String endpointId, String id) {
    final offer = _offers.incoming[endpointId] = _IncomingNearbyOffer(id);
    offer.expiry = Timer(_timings.fileMeta, () {
      if (!identical(_offers.incoming[endpointId], offer)) return;
      _offers.incoming.remove(endpointId);
      unawaited(_answerOffer(endpointId, id, const []));
    });
    return offer;
  }

  Future<void> _promptOffer(
      String endpointId, _IncomingNearbyOffer offer) async {
    final files = {
      for (final file in offer.files.values)
        _localTransferId(endpointId, file.remoteId): file,
    };
    final answer = await _askToReceive(
      endpointId,
      files,
      prompt: offer.prompt,
      code: _offers.linkCodes[endpointId],
    );
    // Withdrawn, or the link went away, while the prompt was open.
    if (!identical(_offers.incoming[endpointId], offer)) return;
    _offers.incoming.remove(endpointId);
    final accepted = [
      if (answer != null)
        for (final entry in files.entries)
          if (answer.acceptedIds.contains(entry.key)) entry.value,
    ];
    if (answer != null) {
      final approved = _offers.approved.putIfAbsent(endpointId, () => {});
      for (final file in accepted) {
        approved[file.remoteId] =
            (offerId: offer.id, file: file, saveTo: answer.saveTo);
      }
    }
    await _answerOffer(
        endpointId, offer.id, accepted.map((file) => file.remoteId));
  }

  Future<void> _answerOffer(
      String endpointId, String offerId, Iterable<String> accepted) async {
    try {
      await _sendControl(endpointId,
          NearbyNativeProtocol.offerAnswerMessage(offerId, accepted));
    } catch (error) {
      Zap.log('NearbyNativeTransport: answering an offer failed: $error');
    }
  }

  /// Also takes back a yes already given: the receiver may accept before the
  /// sender finds that the codes differ.
  void _onOfferCancel(String endpointId, NearbyNativePayloadMessage message) {
    final offerId = message['offerId'];
    _offers.approved[endpointId]
        ?.removeWhere((_, approval) => approval.offerId == offerId);
    final offer = _offers.incoming[endpointId];
    if (offer == null || offer.id != offerId) return;
    _offers.incoming.remove(endpointId);
    offer.expiry?.cancel();
    offer.prompt.watch.markGone();
  }

  /// Uses up the approval of exactly this file, if the user gave one.
  _AcceptedIncomingNearbyTransfer? _takeApproval(_IncomingNearbyMeta meta) {
    final approved = _offers.approved[meta.endpointId];
    final entry = approved?[meta.announced.remoteId];
    if (entry == null || !entry.file.sameAs(meta.announced)) return null;
    approved!.remove(meta.announced.remoteId);
    return entry.saveTo;
  }

  /// The sender names its own account, so this only turns away devices that do
  /// not even claim to be this account or a friend. It proves nothing; the
  /// user is always asked.
  bool _admitsSender(Object? senderUid) {
    final admission = TransferAdmissionService.resolve().evaluateIncoming(
      senderUid: senderUid is String ? senderUid : null,
      recipientUid: _authService.currentUser?.uid,
      currentDeviceId: _deviceService.currentDeviceId,
      allowFriendClaim: true,
    );
    return !admission.shouldReject;
  }

  String _localTransferId(String endpointId, String remoteId) =>
      'nearby_in_${endpointId}_$remoteId';
}
