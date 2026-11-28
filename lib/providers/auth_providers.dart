import 'package:finalproject/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

/// Emite el usuario actual cada vez que cambia la sesión o su verificación.
final authStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authServiceProvider).userChanges,
);