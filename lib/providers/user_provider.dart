import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../config/constants.dart';
import '../models/quiz_session.dart';
import '../models/user_profile.dart';

class UserProvider extends ChangeNotifier {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  UserProfile? _profile;
  String? _anonymousId;
  int _quizCount = 0;
  bool _isRegistered = false;
  bool _isBlocked = false;
  String? _classId;
  bool _emailVerificationPending = false;

  UserProfile? get profile => _profile;
  String get userId => _auth.currentUser?.uid ?? _anonymousId ?? '';
  int get quizCount => _quizCount;
  bool get isRegistered => _isRegistered;
  bool get isBlocked => _isBlocked;
  String? get classId => _classId;
  bool get emailVerificationPending => _emailVerificationPending;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();

    // Ensure anonymous ID exists
    _anonymousId = prefs.getString(AppConfig.prefAnonymousId);
    if (_anonymousId == null) {
      _anonymousId = const Uuid().v4();
      await prefs.setString(AppConfig.prefAnonymousId, _anonymousId!);
    }

    _quizCount = prefs.getInt(AppConfig.prefQuizCount) ?? 0;
    _classId = prefs.getString(AppConfig.prefClassId);
    _isBlocked = prefs.getBool(AppConfig.prefIsBlocked) ?? false;
    _isRegistered = prefs.getBool(AppConfig.prefIsRegistered) ?? false;

    // If Firebase user is signed in, sync from Firestore
    final user = _auth.currentUser;
    if (user != null) {
      await _syncFromFirestore(user.uid);
      _isRegistered = user.emailVerified && (_profile?.isRegistered ?? false);
    }

    notifyListeners();
  }

  Future<void> setClass(String classId) async {
    _classId = classId;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConfig.prefClassId, classId);

    final user = _auth.currentUser;
    if (user != null && _profile != null) {
      _profile = _profile!.copyWith(classId: classId);
      await _firestore
          .collection(AppConfig.colUsers)
          .doc(user.uid)
          .update({'classId': classId});
    }
    notifyListeners();
  }

  /// Returns the registration gate that should be shown after a quiz completes.
  Future<RegistrationGate> onQuizCompleted() async {
    if (_isRegistered) return RegistrationGate.none;

    _quizCount++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(AppConfig.prefQuizCount, _quizCount);

    final user = _auth.currentUser;
    if (user != null) {
      await _firestore
          .collection(AppConfig.colUsers)
          .doc(user.uid)
          .update({'quizCompletedCount': _quizCount});
    }

    notifyListeners();

    if (_quizCount >= AppConfig.quizBlockAfter) {
      _isBlocked = true;
      await prefs.setBool(AppConfig.prefIsBlocked, true);
      notifyListeners();
      return RegistrationGate.blocked;
    }
    if (_quizCount == AppConfig.quizInvite2) return RegistrationGate.invite2;
    if (_quizCount == AppConfig.quizInvite1) return RegistrationGate.invite1;
    return RegistrationGate.none;
  }

  // ── Registration ──────────────────────────────────────────────────────────

  Future<String?> register({
    required String firstName,
    required String lastName,
    required String phone,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      final user = cred.user!;

      await user.sendEmailVerification();
      _emailVerificationPending = true;

      final profile = UserProfile(
        uid: user.uid,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        classId: _classId,
        isRegistered: false, // true once email verified
        emailVerified: false,
        quizCompletedCount: _quizCount,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection(AppConfig.colUsers)
          .doc(user.uid)
          .set(profile.toMap());

      _profile = profile;
      notifyListeners();
      return null; // no error
    } on FirebaseAuthException catch (e) {
      return _authErrorMessage(e.code);
    } catch (e) {
      return e.toString();
    }
  }

  Future<bool> checkEmailVerification() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    await user.reload();
    final refreshed = _auth.currentUser!;
    if (!refreshed.emailVerified) return false;

    // Mark as registered in Firestore
    await _firestore
        .collection(AppConfig.colUsers)
        .doc(refreshed.uid)
        .update({'isRegistered': true, 'emailVerified': true});

    _isRegistered = true;
    _isBlocked = false;
    _emailVerificationPending = false;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConfig.prefIsRegistered, true);
    await prefs.setBool(AppConfig.prefIsBlocked, false);

    if (_profile != null) {
      _profile = _profile!.copyWith(isRegistered: true, emailVerified: true);
    }

    notifyListeners();
    return true;
  }

  Future<void> resendVerificationEmail() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  // ── Helpers ───────────────────────────────────────────────────────────────

  Future<void> _syncFromFirestore(String uid) async {
    final doc =
        await _firestore.collection(AppConfig.colUsers).doc(uid).get();
    if (!doc.exists) return;
    _profile = UserProfile.fromMap(doc.data()!);
    _quizCount = _profile!.quizCompletedCount;
    _classId ??= _profile!.classId;
  }

  String _authErrorMessage(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Cette adresse email est déjà utilisée.';
      case 'weak-password':
        return 'Le mot de passe doit contenir au moins 6 caractères.';
      case 'invalid-email':
        return 'Adresse email invalide.';
      default:
        return 'Une erreur est survenue. Veuillez réessayer.';
    }
  }
}
