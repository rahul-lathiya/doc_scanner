
import '../../core/usecases/usecase.dart';
import '../entities/bank_details.dart';
import '../repositories/passbook_repository.dart';

class ScanPassbookParams {
  final String imagePath;
  const ScanPassbookParams({required this.imagePath});
}

class ScanPassbookUseCase implements UseCase<BankDetails, ScanPassbookParams> {
  final PassbookRepository _repository;

  const ScanPassbookUseCase(this._repository);

  @override
  Future<BankDetails> call(ScanPassbookParams params) async {
    return _repository.scanPassbook(params.imagePath);
  }
}
