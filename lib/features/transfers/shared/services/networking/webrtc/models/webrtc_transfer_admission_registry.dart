import 'webrtc_transfer_admission.dart';

class WebRTCTransferAdmissionRegistry {
  final Map<String, WebRTCTransferAdmission> _admissions = {};

  Iterable<WebRTCTransferAdmission> get admissions => _admissions.values;

  bool get isEmpty => _admissions.isEmpty;

  bool get isNotEmpty => _admissions.isNotEmpty;

  WebRTCTransferAdmission? get primaryAdmission =>
      _admissions.values.isEmpty ? null : _admissions.values.first;

  WebRTCTransferAdmission? admissionForContext(String context) =>
      _admissions[context];

  WebRTCTransferAdmission? admissionForTransferId(String transferId) {
    for (final admission in _admissions.values) {
      if (admission.transferId == transferId) {
        return admission;
      }
    }
    return null;
  }

  void add(WebRTCTransferAdmission admission) {
    _admissions[admission.context] = admission;
  }

  void removeByContext(String context) {
    _admissions.remove(context);
  }

  void removeByTransferId(String transferId) {
    final keys = _admissions.values
        .where((admission) => admission.transferId == transferId)
        .map((admission) => admission.context)
        .toList(growable: false);
    for (final key in keys) {
      _admissions.remove(key);
    }
  }

  void clear() {
    _admissions.clear();
  }
}
