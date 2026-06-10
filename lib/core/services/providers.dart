import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import '../../features/auth/data/auth_repository.dart';
import '../../features/cases/data/cases_repository.dart';
import './gemini_service.dart';
import './pdf_report_service.dart';

// Firebase core providers (null in offline/demo mode)
final firebaseAuthProvider = Provider<fb_auth.FirebaseAuth?>((ref) {
  try {
    return fb_auth.FirebaseAuth.instance;
  } catch (_) {
    return null; // Fallback for offline mode
  }
});

final firestoreProvider = Provider<FirebaseFirestore?>((ref) {
  try {
    return FirebaseFirestore.instance;
  } catch (_) {
    return null; // Fallback for offline mode
  }
});

// Repositories & Services
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final firebaseAuth = ref.watch(firebaseAuthProvider);
  final firestore = ref.watch(firestoreProvider);
  return AuthRepository(firebaseAuth: firebaseAuth, firestore: firestore);
});

final casesRepositoryProvider = Provider<CasesRepository>((ref) {
  final firestore = ref.watch(firestoreProvider);
  return CasesRepository(firestore: firestore);
});

final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService();
});

final pdfReportServiceProvider = Provider<PdfReportService>((ref) {
  return PdfReportService();
});
