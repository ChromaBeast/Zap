import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:unishare_app/core/models/device_model.dart';

/// Test fixtures providing factory methods for common test data
class TestFixtures {
  /// Creates a mock User object for testing
  static User createMockUser({
    String uid = 'test-uid-123',
    String? email = 'test@example.com',
    String? displayName = 'Test User',
    String? photoURL,
  }) {
    return _MockUser(
      uid: uid,
      email: email,
      displayName: displayName,
      photoURL: photoURL,
    );
  }

  /// Creates a mock DeviceModel for testing
  static DeviceModel createMockDevice({
    String? id,
    String? name,
    String os = 'android',
    bool isOnline = true,
    DateTime? lastSeen,
  }) {
    return DeviceModel(
      id: id ?? 'test-device-${DateTime.now().millisecondsSinceEpoch}',
      name: name ?? 'Test Device',
      os: os,
      isOnline: isOnline,
      lastSeen: lastSeen ?? DateTime.now(),
    );
  }

  /// Creates a mock PlatformFile for testing
  static PlatformFile createMockFile({
    String name = 'test.txt',
    int size = 1024,
    String? path,
  }) {
    return PlatformFile(
      name: name,
      size: size,
      path: path,
    );
  }

  /// Creates a mock FilePickerResult for testing
  static FilePickerResult createMockFilePickerResult({
    List<PlatformFile>? files,
  }) {
    return FilePickerResult(
      files ?? [createMockFile()],
    );
  }

  /// Creates mock notification payload for testing
  static Map<String, dynamic> createMockNotificationPayload({
    String title = 'Test Notification',
    String body = 'Test notification body',
    Map<String, dynamic>? data,
  }) {
    return {
      'notification': {
        'title': title,
        'body': body,
      },
      'data': data ?? {'type': 'test', 'id': '123'},
    };
  }

  /// Creates mock transfer metadata for testing
  static Map<String, dynamic> createMockTransferMetadata({
    String fileName = 'test.txt',
    int fileSize = 1024,
    bool compressed = false,
    String? transferId,
  }) {
    return {
      'fileName': fileName,
      'fileSize': fileSize,
      'compressed': compressed,
      'transferId': transferId ?? 'transfer-${DateTime.now().millisecondsSinceEpoch}',
    };
  }

  /// Creates mock friend request data for testing
  static Map<String, dynamic> createMockFriendRequest({
    String fromUserId = 'user-1',
    String toUserId = 'user-2',
    String status = 'pending',
    DateTime? createdAt,
  }) {
    return {
      'fromUserId': fromUserId,
      'toUserId': toUserId,
      'status': status,
      'createdAt': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }

  /// Creates mock WebRTC offer/answer data for testing
  static Map<String, dynamic> createMockWebRTCOffer({
    String type = 'offer',
    String sdp = 'mock-sdp-data',
  }) {
    return {
      'type': type,
      'sdp': sdp,
    };
  }

  /// Creates mock ICE candidate data for testing
  static Map<String, dynamic> createMockICECandidate({
    String candidate = 'mock-candidate',
    String sdpMid = 'data',
    int sdpMLineIndex = 0,
  }) {
    return {
      'candidate': candidate,
      'sdpMid': sdpMid,
      'sdpMLineIndex': sdpMLineIndex,
    };
  }
}

/// Mock User implementation for testing
class _MockUser implements User {
  @override
  final String uid;

  @override
  final String? email;

  @override
  final String? displayName;

  @override
  final String? photoURL;

  _MockUser({
    required this.uid,
    this.email,
    this.displayName,
    this.photoURL,
  });

  @override
  bool get emailVerified => true;

  @override
  bool get isAnonymous => email == null;

  @override
  UserMetadata get metadata => throw UnimplementedError();

  @override
  List<UserInfo> get providerData => [];

  @override
  String? get phoneNumber => null;

  @override
  String? get refreshToken => null;

  @override
  String? get tenantId => null;

  @override
  Future<void> delete() => Future.value();

  @override
  Future<String> getIdToken([bool forceRefresh = false]) =>
      Future.value('mock-token');

  @override
  Future<IdTokenResult> getIdTokenResult([bool forceRefresh = false]) =>
      throw UnimplementedError();

  @override
  Future<UserCredential> linkWithCredential(AuthCredential credential) =>
      throw UnimplementedError();

  @override
  Future<ConfirmationResult> linkWithPhoneNumber(
    String phoneNumber, [
    RecaptchaVerifier? verifier,
  ]) =>
      throw UnimplementedError();

  @override
  Future<UserCredential> linkWithProvider(AuthProvider provider) =>
      throw UnimplementedError();

  @override
  Future<UserCredential> reauthenticateWithCredential(
          AuthCredential credential) =>
      throw UnimplementedError();

  @override
  Future<UserCredential> reauthenticateWithProvider(AuthProvider provider) =>
      throw UnimplementedError();

  @override
  Future<void> reload() => Future.value();

  @override
  Future<void> sendEmailVerification([ActionCodeSettings? actionCodeSettings]) =>
      Future.value();

  @override
  Future<User> unlink(String providerId) => throw UnimplementedError();

  Future<void> updateEmail(String newEmail) => Future.value();

  @override
  Future<void> updatePassword(String newPassword) => Future.value();

  @override
  Future<void> updatePhoneNumber(PhoneAuthCredential phoneCredential) =>
      Future.value();

  @override
  Future<void> updatePhotoURL(String? photoURL) => Future.value();

  @override
  Future<void> updateDisplayName(String? displayName) => Future.value();

  @override
  Future<void> updateProfile({String? displayName, String? photoURL}) =>
      Future.value();

  @override
  Future<void> verifyBeforeUpdateEmail(
    String newEmail, [
    ActionCodeSettings? actionCodeSettings,
  ]) =>
      Future.value();

  @override
  MultiFactor get multiFactor => throw UnimplementedError();

  @override
  Future<UserCredential> linkWithPopup(AuthProvider provider) =>
      throw UnimplementedError();

  @override
  Future<UserCredential> reauthenticateWithPopup(AuthProvider provider) =>
      throw UnimplementedError();

  @override
  Future<void> reauthenticateWithRedirect(AuthProvider provider) =>
      throw UnimplementedError();

  @override
  Future<void> linkWithRedirect(AuthProvider provider) =>
      throw UnimplementedError();
}
