import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AuthService extends GetxService {
  static AuthService get to => Get.find<AuthService>();

  FirebaseAuth get _firebaseAuth => FirebaseAuth.instance;

  final user = Rxn<User>();
  StreamSubscription<User?>? _authSubscription;
  bool _isListening = false;

  User? get currentUser {
    _startListening();
    return user.value;
  }

  bool get isAuthenticated => currentUser != null;

  void _startListening() {
    if (_isListening) return;
    _isListening = true;
    user.value = _firebaseAuth.currentUser;
    _authSubscription = _firebaseAuth.authStateChanges().listen((user) {
      this.user.value = user;
    });
  }

  Future<void> signIn({required String email, required String password}) async {
    _startListening();
    final credential = await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    user.value = credential.user;
  }

  Future<void> register({
    required String email,
    required String password,
    String? displayName,
  }) async {
    _startListening();
    final credential = await _firebaseAuth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (displayName != null && displayName.isNotEmpty) {
      await credential.user?.updateDisplayName(displayName);
    }
    user.value = credential.user;
  }

  Future<void> logout() => signOut();

  Future<void> signOut() async {
    await _firebaseAuth.signOut();
    user.value = null;
  }

  @override
  void onClose() {
    unawaited(_authSubscription?.cancel());
    super.onClose();
  }
}

void registerAuthService() {
  if (!Get.isRegistered<AuthService>()) {
    Get.lazyPut<AuthService>(() => AuthService(), fenix: true);
  }
}
