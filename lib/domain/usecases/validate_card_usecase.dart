
import '../repositories/card_scanner_repository.dart';

class ValidateCardUseCase {
  final CardScannerRepository _repository;

  const ValidateCardUseCase(this._repository);

  bool call(String cardNumber) => _repository.validateCard(cardNumber);
}
