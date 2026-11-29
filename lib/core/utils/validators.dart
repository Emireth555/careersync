class Validators {
  Validators._();

  static final _emailRegex =
      RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');

  static String? required(String? value,
      {String field = 'Este campo', int max = 100}) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return '$field es obligatorio';
    if (v.length > max) return '$field no puede superar $max caracteres';
    return null;
  }

  static String? optionalMax(String? value,
      {String field = 'Este campo', int max = 1000}) {
    final v = value?.trim() ?? '';
    if (v.length > max) return '$field no puede superar $max caracteres';
    return null;
  }

  static String? name(String? value) {
    final error = required(value, field: 'El nombre', max: 50);
    if (error != null) return error;
    if (value!.trim().length < 2) return 'El nombre es demasiado corto';
    return null;
  }

  static String? email(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Ingresa tu correo';
    if (v.length > 254 || !_emailRegex.hasMatch(v)) {
      return 'Ingresa un correo válido';
    }
    return null;
  }

  /// Política para registro: 8-64 caracteres, mayúscula, minúscula,
  /// número y símbolo.
  static String? newPassword(String? value) {
    final p = value ?? '';
    if (p.length < 8) return 'Mínimo 8 caracteres';
    if (p.length > 64) return 'Máximo 64 caracteres';
    if (!RegExp(r'[a-z]').hasMatch(p)) return 'Incluye una minúscula';
    if (!RegExp(r'[A-Z]').hasMatch(p)) return 'Incluye una mayúscula';
    if (!RegExp(r'[0-9]').hasMatch(p)) return 'Incluye un número';
    if (!RegExp(r'[^A-Za-z0-9]').hasMatch(p)) return 'Incluye un símbolo';
    return null;
  }

  /// Para login solo se exige que no esté vacía.
  static String? loginPassword(String? value) {
    if (value == null || value.isEmpty) return 'Ingresa tu contraseña';
    if (value.length > 64) return 'Contraseña no válida';
    return null;
  }

  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Confirma tu contraseña';
    if (value != original) return 'Las contraseñas no coinciden';
    return null;
  }

  /// Opcional. Solo acepta enlaces https.
  static String? optionalHttpsUrl(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    if (v.length > 500) return 'El enlace es demasiado largo';
    if (RegExp(r'\s').hasMatch(v)) return 'El enlace no puede tener espacios';
    final uri = Uri.tryParse(v);
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return 'Usa un enlace seguro que empiece con https://';
    }
    return null;
  }

  /// Opcional. Entero entre 0 y 10,000,000.
  static String? optionalSalary(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    final n = int.tryParse(v);
    if (n == null) return 'Ingresa solo números';
    if (n < 0 || n > 10000000) return 'Monto fuera de rango';
    return null;
  }

  static String? salaryRange(String? min, String? max) {
    final a = int.tryParse(min?.trim() ?? '');
    final b = int.tryParse(max?.trim() ?? '');
    if (a != null && b != null && a > b) {
      return 'El mínimo no puede ser mayor que el máximo';
    }
    return null;
  }
}