import 'package:finalproject/core/widgets/empty_state.dart';
import 'package:finalproject/features/auth/login_screen.dart';
import 'package:finalproject/features/auth/verify_email_screen.dart';
import 'package:finalproject/features/home/home_screen.dart';
import 'package:finalproject/providers/auth_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authStateProvider);

    return auth.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, stack) => Scaffold(
        body: EmptyState(
          icon: Icons.cloud_off_outlined,
          title: 'No se pudo cargar la sesión',
          message: 'Revisa tu conexión e inténtalo de nuevo',
          action: RetryButton(
            onPressed: () => ref.invalidate(authStateProvider),
          ),
        ),
      ),
      data: (user) {
        if (user == null) return const LoginScreen();
        if (!user.emailVerified) return const VerifyEmailScreen();
        return const HomeScreen();
      },
    );
  }
}