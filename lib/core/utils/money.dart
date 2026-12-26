class Money {
  const Money._();

  static int parseCents(String input) {
    final value = input.trim();
    final match = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(value);
    if (match == null) {
      throw const FormatException('Enter a valid amount with up to 2 decimals');
    }

    final whole = int.parse(match.group(1)!);
    final fraction = (match.group(2) ?? '').padRight(2, '0');
    return whole * 100 + (fraction.isEmpty ? 0 : int.parse(fraction));
  }

  static String formatCents(int cents, {String symbol = '₹'}) {
    final isNegative = cents < 0;
    final absolute = cents.abs();
    final rupees = absolute ~/ 100;
    final paise = (absolute % 100).toString().padLeft(2, '0');
    return '${isNegative ? '-' : ''}$symbol$rupees.$paise';
  }
}
