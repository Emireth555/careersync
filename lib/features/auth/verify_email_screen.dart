import 'dart:async';

import 'package:finalproject/core/widgets/auth_shell.dart';
import 'package:finalproject/providers/auth_providers.dart';
import 'package:finalproject/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  bool _checking = false;
  bool _sending = false;
  int _cooldown = 0;
  Timer? _timer;
  String? _message;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _check() async {
    setState(() {
      _checking = true;
      _message = null;
    });
    try {
      final verified =
          await ref.read(authServiceProvider).refreshVerification();
      if (verified) {
        // Fuerza a AuthGate a leer al usuario ya verificado.
        ref.invalidate(authStateProvider);
        return;
      }
      if (mounted) {
        setState(() => _message =
            'Aún no aparece verificado. Revisa tu bandeja y la carpeta de spam.');
      }
    } catch (_) {
      if (mounted) {
        setState(() => _message = 'No se pudo comprobar. Revisa tu conexión.');
      }
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _sending = true);
    try {
      await ref.read(authServiceProvider).resendVerification();
      if (!mounted) return;
      setState(() => _message = 'Te enviamos un nuevo correo de verificación.');
      _startCooldown();
    } on AuthException catch (e) {
      if (mounted) setState(() => _message = e.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _startCooldown() {
    _timer?.cancel();
    setState(() => _cooldown = 60);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() => _cooldown--);
      if (_cooldown <= 0) t.cancel();
    });
  }

  @override
  Widget build(BuildContext context) {
    final email = ref.read(authServiceProvider).currentUser?.email ?? '';

    return AuthShell(
      title: 'Verifica tu correo',
      subtitle: 'Enviamos un enlace de verificación a $email',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_message != null) ...[
            Text(_message!, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 16),
          ],
          FilledButton(
            onPressed: _checking ? null : _check,
            child: _checking
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Ya verifiqué mi correo'),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: (_cooldown > 0 || _sending) ? null : _resend,
            child: Text(
              _cooldown > 0
                  ? 'Reenviar correo ($_cooldown s)'
                  : 'Reenviar correo',
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => ref.read(authServiceProvider).signOut(),
            child: const Text('Usar otro correo'),
          ),
        ],
      ),
    );
  }
}