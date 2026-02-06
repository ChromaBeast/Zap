import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/notification_service.dart';

class AuthService extends GetxService {
  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;

  AuthService({FirebaseAuth? auth, FirebaseFirestore? firestore})
      : _auth = auth ?? FirebaseAuth.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  final _user = Rxn<User>();
  final _isReady = false.obs;
  
  User? get user => _user.value;
  bool get isReady => _isReady.value;

  @override
  void onInit() {
    super.onInit();
    _user.bindStream(_auth.authStateChanges());
    
    // Set isReady once we get the first value from the stream
    _auth.authStateChanges().first.then((_) {
      _isReady.value = true;
    });

    // Sync user to Firestore whenever auth state changes to logged in
    ever(_user, (User? u) {
      if (u != null) {
        _createOrUpdateUserDocument(u);
      }
    });
  }

  Stream<User?> get userChanges => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<User?> signInAnonymously() async {
    try {
      final userCredential = await _auth.signInAnonymously();
      // Sync anonymous user too (though they won't have email)
      if (userCredential.user != null) {
        await _createOrUpdateUserDocument(userCredential.user!);
      }
      return userCredential.user;
    } catch (e) {
      Get.log('Sign in failed: $e');
      return null;
    }
  }

  Future<User?> signInWithEmailAndPassword(
      String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Sync user to Firestore on explicit sign in
      if (credential.user != null) {
        await _createOrUpdateUserDocument(credential.user!);
      }
      return credential.user;
    } catch (e) {
      rethrow;
    }
  }

  Future<User?> createUserWithEmailAndPassword(
      String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      
      // Create user document in Firestore
      if (credential.user != null) {
        await _createOrUpdateUserDocument(credential.user!);
      }
      return credential.user;
    } catch (e) {
      rethrow;
    }
  }

  /// Create or update user document in Firestore user directory
  Future<void> _createOrUpdateUserDocument(User user) async {
    await _firestore.collection('users').doc(user.uid).set({
      'uid': user.uid,
      'email': user.email,
      'searchableEmail': user.email?.toLowerCase(),
      'displayName': user.displayName ?? '',
      'photoURL': user.photoURL,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> updateDisplayName(String name) async {
    final user = _auth.currentUser;
    if (user != null) {
      await user.updateDisplayName(name);
      // Sync to Firestore
      await _createOrUpdateUserDocument(user);
    }
  }

  Future<void> signOut() async {
    // Clear FCM token from database before signing out
    if (Get.isRegistered<NotificationService>()) {
      try {
        await Get.find<NotificationService>().clearFcmToken();
        Get.find<NotificationService>().cleanup();
      } catch (e) {
        Get.log('Error clearing FCM token on logout: $e');
      }
    }
    
    await _auth.signOut();
  }
}
