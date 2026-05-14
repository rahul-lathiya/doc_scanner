import 'package:doc_scanner/domain/entities/card_details.dart';

class CardParser {
  CardDetails parseCard(String rawText) {
    final normalised = _normalise(rawText);
    final lines = normalised
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final cardNumber = _extractCardNumber(lines);
    final expiryDate = _extractExpiry(lines);
    final cardHolder = _extractCardHolder(lines, cardNumber, expiryDate);

    return CardDetails(
      cardNumber: cardNumber,
      expiryDate: expiryDate,
      cardHolderName: cardHolder,
    );
  }

  // ─── Normalisation ────────────────────────────────────────────────────────
  String _normalise(String text) {
    return text
        .replaceAll('O', '0')
        .replaceAll('l', '1')
        .replaceAll('I', '1')
        .replaceAll('S', '5')
        .replaceAll('\r', '\n');
  }

  // ─── Card Number ──────────────────────────────────────────────────────────
  String? _extractCardNumber(List<String> lines) {
    final separatorPattern = RegExp(r'[\s\-]');
    final digitBlockPattern = RegExp(r'\d[\d\s\-]{11,22}\d');

    for (final line in lines) {
      final match = digitBlockPattern.firstMatch(line);
      if (match == null) continue;

      final candidate = match.group(0)!.replaceAll(separatorPattern, '');
      if (candidate.length >= 13 &&
          candidate.length <= 19 &&
          isValidCard(candidate)) {
        return candidate;
      }
    }

    final fullText = lines.join(' ');
    for (final match in digitBlockPattern.allMatches(fullText)) {
      final candidate = match.group(0)!.replaceAll(separatorPattern, '');
      if (candidate.length >= 13 &&
          candidate.length <= 19 &&
          isValidCard(candidate)) {
        return candidate;
      }
    }

    return null;
  }

  String? _extractExpiry(List<String> lines) {
    final patterns = [
      RegExp(r'\b(0[1-9]|1[0-2])[\/\-](20\d{2})\b'),
      RegExp(r'\b(0[1-9]|1[0-2])[\/\-](\d{2})\b'),
      RegExp(r'\b(0[1-9]|1[0-2])(\d{2})\b'),
    ];

    for (final line in lines) {
      for (final pattern in patterns) {
        final match = pattern.firstMatch(line);
        if (match == null) continue;

        final month = int.parse(match.group(1)!);
        final yearRaw = match.group(2)!;
        final year = yearRaw.length == 2
            ? 2000 + int.parse(yearRaw)
            : int.parse(yearRaw);

        if (!_isExpiryPlausible(month, year)) continue;
        return '${match.group(1)}/$yearRaw';
      }
    }

    return null;
  }

  bool _isExpiryPlausible(int month, int year) {
    if (month < 1 || month > 12) return false;
    final now = DateTime.now();
    final expiry = DateTime(year, month);
    return !expiry.isBefore(DateTime(now.year, now.month)) &&
        year <= now.year + 10;
  }

  String? _extractCardHolder(
    List<String> lines,
    String? cardNumber,
    String? expiry,
  ) {
    const noiseTokens = {
      'VISA',
      'MASTERCARD',
      'RUPAY',
      'AMEX',
      'DISCOVER',
      'VALID',
      'THRU',
      'FROM',
      'DEBIT',
      'CREDIT',
      'BANK',
      'CARD',
      'EXPIRES',
      'MEMBER',
      'SINCE',
      'GOOD',
    };

    final namePattern = RegExp(r'^[A-Z][A-Z\s\.]{4,26}[A-Z]$');

    for (final line in lines) {
      final trimmed = line.trim().toUpperCase();

      if (cardNumber != null &&
          trimmed.replaceAll(' ', '').contains(cardNumber)) {
        continue;
      }
      if (expiry != null && trimmed.contains(expiry)) continue;

      if (!namePattern.hasMatch(trimmed)) continue;

      final words = trimmed.split(RegExp(r'\s+'));
      if (words.length < 2 || words.length > 5) continue;

      if (words.any((w) => noiseTokens.contains(w))) continue;

      if (words.any((w) => RegExp(r'\d').hasMatch(w))) continue;

      return words.map(_toTitleCase).join(' ');
    }

    return null;
  }

  String _toTitleCase(String word) => word.isEmpty
      ? word
      : word[0].toUpperCase() + word.substring(1).toLowerCase();

  // Luhn Algorithm
  bool isValidCard(String cardNumber) {
    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 13 || digits.length > 19) return false;

    int sum = 0;
    bool alternate = false;

    for (int i = digits.length - 1; i >= 0; i--) {
      int n = int.parse(digits[i]);
      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alternate = !alternate;
    }

    return sum % 10 == 0;
  }
}
