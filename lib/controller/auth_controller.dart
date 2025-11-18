import 'package:calling_app/controller/online_user_controller.dart';
import 'package:calling_app/controller/presence_controller.dart';
import 'package:calling_app/controller/zego_controller.dart';
import 'package:calling_app/models/user_model.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final Rxn<User> _firebaseUser = Rxn<User>();
  Stream<User?> get authStateChanges => _auth.authStateChanges();
  User? get user => _firebaseUser.value;

  @override
  void onInit() {
    _firebaseUser.bindStream(_auth.authStateChanges());
    super.onInit();
  }

  Future<UserModel?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final u = cred.user;
      if (u == null) return null;

      await u.updateDisplayName(name);
      final profile = UserModel(id: u.uid, name: name, email: email.trim());

      await _db.collection('users').doc(u.uid).set(
            profile.toMap(),
            SetOptions(merge: true),
          );

      return profile;
    } on FirebaseAuthException catch (e) {
      rethrow;
    }
  }

  Future<UserModel?> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final u = cred.user;
      if (u == null) return null;

      final doc = await _db.collection('users').doc(u.uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }

      final fallback = UserModel(
        id: u.uid,
        name: u.displayName ?? '',
        email: u.email ?? email.trim(),
      );

      await _db.collection('users').doc(u.uid).set(
            fallback.toMap(),
            SetOptions(merge: true),
          );

      return fallback;
    } on FirebaseAuthException catch (e) {
      rethrow;
    }
  }

  Future<void> signOut() async {
    final uid = _auth.currentUser?.uid;
    if (Get.isRegistered<PresenceController>()) {
      await Get.find<PresenceController>().stop(uid: uid);
    }
    Get.delete<ZegoController>(force: true);
    Get.delete<OnlineUserController>(force: true);
    await _auth.signOut();
  }

  Future<UserModel?> currentUserProfile() async {
    final u = _auth.currentUser;
    if (u == null) return null;

    final doc = await _db.collection('users').doc(u.uid).get();
    if (doc.exists) {
      return UserModel.fromFirestore(doc);
    }

    return UserModel(
      id: u.uid,
      name: u.displayName ?? '',
      email: u.email ?? '',
    );
  }

  Future<void> updateDisplayName(String name) async {
    final u = _auth.currentUser;
    if (u == null) return;
    await u.updateDisplayName(name);
    await _db.collection('users').doc(u.uid).set(
          {'name': name},
          SetOptions(merge: true),
        );
  }
}
