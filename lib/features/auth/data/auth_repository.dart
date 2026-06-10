import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../domain/auth_model.dart';

class AuthRepository {
  final fb_auth.FirebaseAuth? _firebaseAuth;
  final FirebaseFirestore? _firestore;

  // Local active session for demo mode
  UserProfile? _currentUser;
  bool _useDemoMode = true;

  AuthRepository({
    fb_auth.FirebaseAuth? firebaseAuth,
    FirebaseFirestore? firestore,
  }) : _firebaseAuth = firebaseAuth,
       _firestore = firestore {
    // Determine whether to use demo mode (enabled if firebase auth is missing)
    _useDemoMode = _firebaseAuth == null;
  }

  bool get isDemoMode => _useDemoMode;
  UserProfile? get currentUser => _currentUser;

  // Mock accounts for hackathon demo
  static final List<UserProfile> _mockUsers = [
    UserProfile(
      uid: 'admin_001',
      email: 'admin@crimegpt.gov',
      name: 'Inspector General Vikram',
      role: UserRole.admin,
      lastLogin: DateTime.now(),
    ),
    UserProfile(
      uid: 'officer_001',
      email: 'officer@crimegpt.gov',
      name: 'Inspector Arjun Sharma',
      role: UserRole.officer,
      lastLogin: DateTime.now(),
    ),
  ];

  Future<UserProfile?> checkSavedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final rememberMe = prefs.getBool('remember_me') ?? false;

    if (rememberMe) {
      final savedUserJson = prefs.getString('saved_user');
      if (savedUserJson != null) {
        try {
          final userMap = jsonDecode(savedUserJson);
          _currentUser = UserProfile.fromMap(userMap);
          return _currentUser;
        } catch (_) {
          return null;
        }
      }
    }
    return null;
  }

  Future<UserProfile> login({
    required String email,
    required String password,
    required UserRole role,
    required bool rememberMe,
  }) async {
    if (_useDemoMode) {
      await Future.delayed(
        const Duration(seconds: 1),
      ); // Simulated network delay

      // Look for user matching credentials and role in mocks
      final mockMatch = _mockUsers.firstWhere(
        (u) => u.email.toLowerCase() == email.toLowerCase() && u.role == role,
        orElse: () => UserProfile(
          uid: 'temp_${DateTime.now().millisecondsSinceEpoch}',
          email: email,
          name: role == UserRole.admin ? 'Admin User' : 'Officer User',
          role: role,
          lastLogin: DateTime.now(),
        ),
      );

      _currentUser = mockMatch.copyWith(lastLogin: DateTime.now());
      await _saveSession(rememberMe);
      return _currentUser!;
    } else {
      try {
        final credential = await _firebaseAuth!.signInWithEmailAndPassword(
          email: email,
          password: password,
        );

        final uid = credential.user!.uid;

        // Fetch role and details from Firestore
        final doc = await _firestore!.collection('users').doc(uid).get();
        UserProfile profile;

        if (doc.exists) {
          profile = UserProfile.fromMap(doc.data()!);
        } else {
          // If profile does not exist, create a default one based on role selection
          profile = UserProfile(
            uid: uid,
            email: email,
            name: email.split('@').first.toUpperCase(),
            role: role,
            lastLogin: DateTime.now(),
          );
          await _firestore.collection('users').doc(uid).set(profile.toMap());
        }

        // Update last login
        profile = profile.copyWith(lastLogin: DateTime.now());
        await _firestore.collection('users').doc(uid).update({
          'lastLogin': profile.lastLogin?.toIso8601String(),
        });

        _currentUser = profile;
        await _saveSession(rememberMe);
        return _currentUser!;
      } catch (e) {
        throw Exception('Authentication failed: ${e.toString()}');
      }
    }
  }

  Future<void> _saveSession(bool rememberMe) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('remember_me', rememberMe);
    if (rememberMe && _currentUser != null) {
      await prefs.setString('saved_user', jsonEncode(_currentUser!.toMap()));
    } else {
      await prefs.remove('saved_user');
    }
  }

  Future<void> logout() async {
    if (!_useDemoMode) {
      await _firebaseAuth!.signOut();
    }
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('saved_user');
    await prefs.setBool('remember_me', false);
  }

  Future<void> sendForgotPasswordEmail(String email) async {
    if (_useDemoMode) {
      await Future.delayed(const Duration(seconds: 1));
      // Simulate success
      return;
    } else {
      await _firebaseAuth!.sendPasswordResetEmail(email: email);
    }
  }
}
