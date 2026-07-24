import 'package:uuid/uuid.dart';

/// Generador centralizado de identificadores únicos.
/// Si en el futuro se desea cambiar la estrategia de IDs
/// (por ejemplo para sincronización en la nube), solo se
/// modifica este archivo.
class IdGenerator {
  IdGenerator._();

  static const Uuid _uuid = Uuid();

  static String generate() => _uuid.v4();
}
