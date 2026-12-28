import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/shared/services/firebase/functions_auth_guard.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_function_calls.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

part 'transfer_request_service_requests.dart';
part 'transfer_request_models.dart';
part 'transfer_request_payloads.dart';
part 'transfer_request_service_rate_limit.dart';
part 'transfer_request_service_utils.dart';

enum TransferRequestStatus { pending, accepted, rejected, cancelled, expired }

class TransferRequestService extends AppResource {
  final FirebaseDatabase _db;
  final AuthService _authService;
  final FirebaseFirestore _firestore;

  /// Nullable so Windows can run without the cloud_functions plugin: when
  /// null, [zapInvokeFunction] routes calls over its desktop REST fallback.
  final FirebaseFunctions? _functions;
  final Future<void> Function({bool requireVerifiedEmail}) _authGuard;

  TransferRequestService({
    FirebaseDatabase? db,
    AuthService? authService,
    FirebaseFirestore? firestore,
    FirebaseFunctions? functions,
    Future<void> Function({bool requireVerifiedEmail})? authGuard,
  })  : _db = db ?? FirebaseDatabase.instance,
        _authService = authService ?? Zap.find<AuthService>(),
        _firestore = firestore ?? FirebaseFirestore.instance,
        _functions = functions,
        _authGuard = authGuard ?? ensureCallableAuthReady;

  StreamSubscription? _requestsSub;
  StreamSubscription? _authSub;
  final _incomingRequests = <TransferRequest>[].signal;
  AppSignalList<TransferRequest> get incomingRequests => _incomingRequests;
  final Set<String> _lastPendingRequestIds = <String>{};

  static const int _clientRateLimitMax = 3;
  static const Duration _clientRateLimitWindow = Duration(minutes: 1);
  final Map<String, List<int>> _recentRequestTimes = {};
  final Map<String, int> _cooldownUntilMs = {};
  String? _rateLimitOwnerUid;

  int get clientRateLimitMax => _clientRateLimitMax;
  Duration get clientRateLimitWindow => _clientRateLimitWindow;

  bool isPermissionDeniedReadError(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('permission-denied') ||
        message.contains('permission denied') ||
        message.contains('permission_denied');
  }

  void logReadError(String operation, String path, Object error) {
    final qualifier =
        isPermissionDeniedReadError(error) ? 'permission denied' : 'failed';
    Zap.log(
      'TransferRequestService: $operation $qualifier for $path: $error',
    );
  }

  @override
  void onInit() {
    super.onInit();
    _authSub = _authService.userChanges.listen((user) {
      if (user?.uid != _rateLimitOwnerUid) {
        _rateLimitOwnerUid = user?.uid;
        _recentRequestTimes.clear();
        _cooldownUntilMs.clear();
      }
      if (user != null) {
        _listenToRequests(user.uid);
      } else {
        _requestsSub?.cancel();
        _lastPendingRequestIds.clear();
        _incomingRequests.clear();
      }
    });
  }

  @override
  void onClose() {
    _authSub?.cancel();
    _requestsSub?.cancel();
    super.onClose();
  }
}
