
import 'package:equatable/equatable.dart';

class CardDetails extends Equatable {
  final String? cardNumber;
  final String? expiryDate;
  final String? cardHolderName;

  const CardDetails({
    this.cardNumber,
    this.expiryDate,
    this.cardHolderName,
  });

  String get maskedCardNumber {
    if (cardNumber == null || cardNumber!.length < 4) return '---- ---- ---- ----';
    final last4 = cardNumber!.substring(cardNumber!.length - 4);
    final groups = <String>[];
    final totalGroups = ((cardNumber!.length - 4) / 4).ceil();
    for (int i = 0; i < totalGroups; i++) {
      groups.add('XXXX');
    }
    groups.add(last4);
    return groups.join(' ');
  }

  bool get hasData => cardNumber != null || expiryDate != null || cardHolderName != null;

  @override
  List<Object?> get props => [cardNumber, expiryDate, cardHolderName];
}
