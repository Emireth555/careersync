import 'package:cloud_firestore/cloud_firestore.dart';

class DataException implements Exception {
  const DataException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Sin conexión, Firestore guarda la escritura en el teléfono pero su Future
/// no termina hasta que el servidor la confirma. Pasado este tiempo, los
/// formularios se cierran y avisan que se sincronizará después.
const offlineWriteTimeout = Duration(seconds: 8);

const offlineSavedMessage =
    'Guardado en tu teléfono. Se sincronizará cuando haya conexión';

/// Ejecuta una operación y convierte los errores de Firestore en
/// [DataException] con mensajes genéricos.
Future<T> guard<T>(Future<T> Function() action) async {
  try {
    return await action();
  } on FirebaseException catch (e) {
    switch (e.code) {
      case 'permission-denied':
        return Future.error(const DataException(
          'No tienes permiso para esta acción. Verifica tu correo e inténtalo de nuevo',
        ));
      case 'unavailable':
      case 'deadline-exceeded':
        return Future.error(
          const DataException('Sin conexión. Inténtalo de nuevo'),
        );
      case 'not-found':
        return Future.error(
          const DataException('El elemento ya no existe'),
        );
      default:
        return Future.error(
          const DataException('Ocurrió un error. Inténtalo de nuevo'),
        );
    }
  }
}