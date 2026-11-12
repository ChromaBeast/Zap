import 'package:zap/shared/state/zap.dart';

/// Cancels [transferId] if the transport owns it and reports whether it did.
typedef TransferCanceller = Future<bool> Function(String transferId);

/// Routes a cancel request keyed only by transfer id (for example the Cancel
/// action on a progress notification) to the transport that owns it.
///
/// Each transport registers one canceller under its own name when it is
/// constructed and unregisters it when closed, so a recreated transport
/// replaces its predecessor. The router holds no transfer state of its own;
/// every transport keeps using its existing cancel path.
class TransferCancelRouter {
  final Map<String, TransferCanceller> _routes = {};

  Iterable<String> get transports => _routes.keys;

  void register(String transport, TransferCanceller canceller) {
    _routes[transport] = canceller;
  }

  /// Removes [canceller] only if it is still the one registered, so closing a
  /// stale instance cannot remove the route of the instance that replaced it.
  void unregister(String transport, TransferCanceller canceller) {
    if (_routes[transport] == canceller) _routes.remove(transport);
  }

  /// Asks each transport in turn; returns true once one of them owned and
  /// cancelled [transferId].
  Future<bool> cancel(String transferId) async {
    for (final entry in List.of(_routes.entries)) {
      try {
        if (await entry.value(transferId)) return true;
      } catch (error) {
        Zap.log('TransferCancelRouter: ${entry.key} cancel failed for '
            '$transferId: $error');
      }
    }
    return false;
  }
}
