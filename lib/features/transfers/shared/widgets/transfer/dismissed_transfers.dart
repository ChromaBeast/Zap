import 'package:zap/shared/state/zap.dart';

/// Finished rows the user dismissed from the transfer list.
///
/// Every transport keeps its own rows and clears them on its own timer, so a
/// dismissal is recorded here and [collectActiveTransfers] hides the row at
/// once for whichever transport produced it.
final AppSignalSet<String> dismissedTransferIds = <String>{}.signal;

/// Hides the finished row [id] from the transfer list.
void dismissTransferRow(String id) => dismissedTransferIds.add(id);
