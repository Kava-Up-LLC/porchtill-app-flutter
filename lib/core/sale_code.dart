/// The 6-character sale code (spec §2 rule 2). Never 0/O/1/I/L.
abstract final class SaleCode {
  static const alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  static const length = 6;

  /// What the person typed → only the characters a code can have, upper case, at most 6.
  /// "r7k 2q9" → "R7K2Q9".
  static String clean(String text) {
    final upper = text.toUpperCase();
    final buf = StringBuffer();
    for (final ch in upper.split('')) {
      if (alphabet.contains(ch)) buf.write(ch);
      if (buf.length == length) break;
    }
    return buf.toString();
  }

  /// True when [code] (already cleaned) is a whole code.
  static bool isComplete(String code) => code.length == length && clean(code) == code;

  /// "R7K2Q9" → "R7K 2Q9".
  static String format(String code) => code.length == length ? '${code.substring(0, 3)} ${code.substring(3)}' : code;
}
