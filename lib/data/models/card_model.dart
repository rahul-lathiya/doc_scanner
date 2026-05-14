
import '../../domain/entities/card_details.dart';

class CardModel extends CardDetails {
  const CardModel({
    super.cardNumber,
    super.expiryDate,
    super.cardHolderName,
  });

  factory CardModel.fromEntity(CardDetails entity) {
    return CardModel(
      cardNumber: entity.cardNumber,
      expiryDate: entity.expiryDate,
      cardHolderName: entity.cardHolderName,
    );
  }

  Map<String, dynamic> toJson() => {
        'card_number': cardNumber,
        'expiry_date': expiryDate,
        'card_holder_name': cardHolderName,
      };

  factory CardModel.fromJson(Map<String, dynamic> json) => CardModel(
        cardNumber: json['card_number'] as String?,
        expiryDate: json['expiry_date'] as String?,
        cardHolderName: json['card_holder_name'] as String?,
      );
}
