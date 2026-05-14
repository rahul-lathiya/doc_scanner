
import '../entities/card_details.dart';

abstract class CardScannerRepository {
  Future<CardDetails> scanCard(String imagePath);

  bool validateCard(String cardNumber);
}
