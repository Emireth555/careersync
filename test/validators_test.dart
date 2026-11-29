import 'package:finalproject/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.email', () {
    test('acepta un correo válido', () {
      expect(Validators.email('joj@correo.com'), isNull);
    });

    test('rechaza correos inválidos o vacíos', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('sin-arroba'), isNotNull);
      expect(Validators.email('a@b'), isNotNull);
    });
  });

  group('Validators.newPassword', () {
    test('acepta una contraseña fuerte', () {
      expect(Validators.newPassword('Segura#2026'), isNull);
    });

    test('rechaza contraseñas débiles', () {
      expect(Validators.newPassword('corta'), isNotNull);
      expect(Validators.newPassword('sinmayuscula#1'), isNotNull);
      expect(Validators.newPassword('SINMINUSCULA#1'), isNotNull);
      expect(Validators.newPassword('SinNumero#abc'), isNotNull);
      expect(Validators.newPassword('SinSimbolo123'), isNotNull);
    });
  });

  group('Validators.optionalHttpsUrl', () {
    test('acepta vacío y enlaces https', () {
      expect(Validators.optionalHttpsUrl(''), isNull);
      expect(Validators.optionalHttpsUrl('https://empresa.com/vacante'), isNull);
    });

    test('rechaza http y otros esquemas', () {
      expect(Validators.optionalHttpsUrl('http://empresa.com'), isNotNull);
      expect(Validators.optionalHttpsUrl('javascript:alert(1)'), isNotNull);
    });

    test('rechaza enlaces con espacios o saltos de línea', () {
      expect(Validators.optionalHttpsUrl('https://a.com/x y'), isNotNull);
      expect(Validators.optionalHttpsUrl('https://a.com/\nmalo'), isNotNull);
    });
  });

  group('Validators.salaryRange', () {
    test('rechaza mínimo mayor que máximo', () {
      expect(Validators.salaryRange('20000', '10000'), isNotNull);
      expect(Validators.salaryRange('10000', '20000'), isNull);
    });
  });
}