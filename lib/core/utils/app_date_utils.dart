import 'package:intl/intl.dart';

/// Utilidades de fecha usadas para identificar el "día de trabajo"
/// (clave de historial) y para mostrar etiquetas legibles en español.
class AppDateUtils {
  AppDateUtils._();

  /// Clave estable para agrupar por día, ej: 2026-07-23
  static String dayKey(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String todayKey() => dayKey(DateTime.now());

  /// Etiqueta legible en español, ej: "23 de julio de 2026"
  static String longLabel(DateTime date) {
    try {
      return DateFormat("d 'de' MMMM 'de' y", 'es').format(date);
    } catch (_) {
      return DateFormat("d MMMM y").format(date);
    }
  }

  /// Etiqueta corta, ej: "23 Jul"
  static String shortLabel(DateTime date) {
    try {
      return DateFormat('d MMM', 'es').format(date);
    } catch (_) {
      return DateFormat('d MMM').format(date);
    }
  }

  static String timeLabel(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }
}
