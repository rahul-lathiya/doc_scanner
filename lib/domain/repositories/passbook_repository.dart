import '../entities/bank_details.dart';

abstract class PassbookRepository {
  Future<BankDetails> scanPassbook(String imagePath);
}
