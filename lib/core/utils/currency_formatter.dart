/// Formatea montos monetarios usando el símbolo de moneda configurado
/// por el usuario en Configuración. Se mantiene simple e independiente
/// de locale para no romper en dispositivos sin datos de idioma.
class CurrencyFormatter {
  CurrencyFormatter._();

  static String format(double value, String symbol) {
    final fixed = value.toStringAsFixed(2);
    return '$symbol$fixed';
  }
}
