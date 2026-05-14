import '../../domain/entities/bank_details.dart';

class PassbookParser {
  BankDetails parsePassbook(String rawText) {
    final lines = rawText
        .split(RegExp(r'[\r\n]+'))
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    final ifsc = _extractIfsc(lines);
    final accountNumber = _extractAccountNumber(lines, ifsc);
    final accountHolder = _extractAccountHolder(lines, accountNumber, ifsc);

    return BankDetails(
      accountHolderName: accountHolder,
      accountNumber: accountNumber,
      ifscCode: ifsc,
    );
  }

  // ─── IFSC Code ────────────────────────────────────────────────────────────
  String? _extractIfsc(List<String> lines) {
    final ifscPattern = RegExp(r'\b([A-Z]{4}0[A-Z0-9]{6})\b');

    for (final line in lines) {
      final match = ifscPattern.firstMatch(line.toUpperCase());
      if (match != null) return match.group(1);
    }

    return null;
  }

  // ─── Account Number ───────────────────────────────────────────────────────
  String? _extractAccountNumber(List<String> lines, String? ifsc) {
    final labelPattern = RegExp(
      r'(a\/c|acc(?:ount)?\.?\s*(?:no|num|number)?\.?|खाता\s*(?:क्रमांक)?)',
      caseSensitive: false,
    );
    final digitBlock = RegExp(r'\b(\d{9,18})\b');

    for (final line in lines) {
      if (!labelPattern.hasMatch(line)) continue;
      final match = digitBlock.firstMatch(line);
      if (match != null) return match.group(1);
    }

    for (final line in lines) {
      if (ifsc != null && line.toUpperCase().contains(ifsc)) continue;

      for (final match in digitBlock.allMatches(line)) {
        final candidate = match.group(1)!;
        if (_looksLikeDateOrYear(candidate)) continue;
        return candidate;
      }
    }

    return null;
  }

  bool _looksLikeDateOrYear(String s) {
    if (s.length == 4) {
      final n = int.tryParse(s);
      if (n != null && n >= 1900 && n <= 2100) return true;
    }
    if (s.length == 8) {
      final day = int.tryParse(s.substring(0, 2));
      final month = int.tryParse(s.substring(2, 4));
      if (day != null && month != null && day <= 31 && month <= 12) return true;
    }
    return false;
  }

  // ─── Account Holder Name ──────────────────────────────────────────────────
  String? _extractAccountHolder(
    List<String> lines,
    String? accountNumber,
    String? ifsc,
  ) {
    const noiseTokens = {
      'BANK',
      'BRANCH',
      'IFSC',
      'MICR',
      'SWIFT',
      'NEFT',
      'IMPS',
      'RTGS',
      'PASSBOOK',
      'STATEMENT',
      'BALANCE',
      'DATE',
      'TRANSACTION',
      'DEBIT',
      'CREDIT',
      'OPENING',
      'CLOSING',
      'AMOUNT',
    };

    final labelPattern = RegExp(
      r'(name|a\/c\s*name|account\s*holder|account\s*name|खाताधारक)',
      caseSensitive: false,
    );

    final namePattern = RegExp(r'^[A-Za-z][A-Za-z\s\.]{4,50}$');

    for (final line in lines) {
      if (!labelPattern.hasMatch(line)) continue;

      final afterColon = line
          .replaceAll(labelPattern, '')
          .replaceAll(RegExp(r'^[\s:\-]+'), '')
          .trim();
      if (afterColon.length >= 3 && namePattern.hasMatch(afterColon)) {
        return _titleCase(afterColon);
      }

      final idx = lines.indexOf(line);
      if (idx + 1 < lines.length) {
        final next = lines[idx + 1].trim();
        if (namePattern.hasMatch(next) &&
            !_isNoiseLine(next, noiseTokens, accountNumber, ifsc)) {
          return _titleCase(next);
        }
      }
    }

    for (final line in lines) {
      if (!namePattern.hasMatch(line)) continue;
      if (_isNoiseLine(line, noiseTokens, accountNumber, ifsc)) continue;

      final words = line.trim().split(RegExp(r'\s+'));
      if (words.length < 2 || words.length > 6) continue;
      if (words.any((w) => RegExp(r'\d').hasMatch(w))) continue;
      if (words.any((w) => noiseTokens.contains(w.toUpperCase()))) continue;

      return _titleCase(line.trim());
    }

    return null;
  }

  bool _isNoiseLine(
    String line,
    Set<String> noiseTokens,
    String? accountNumber,
    String? ifsc,
  ) {
    final upper = line.toUpperCase();
    if (accountNumber != null && upper.contains(accountNumber)) return true;
    if (ifsc != null && upper.contains(ifsc)) return true;
    if (noiseTokens.any((t) => upper.contains(t))) return true;
    if (RegExp(r'\d{5,}').hasMatch(line)) return true;
    return false;
  }

  String _titleCase(String text) {
    return text
        .split(RegExp(r'\s+'))
        .map(
          (w) =>
              w.isEmpty ? w : w[0].toUpperCase() + w.substring(1).toLowerCase(),
        )
        .join(' ');
  }
}
