
import '../../core/usecases/usecase.dart';
import '../entities/card_details.dart';
import '../repositories/card_scanner_repository.dart';

class ScanCardParams {
  final String imagePath;
  const ScanCardParams({required this.imagePath});
}

class ScanCardUseCase implements UseCase<CardDetails, ScanCardParams> {
  final CardScannerRepository _repository;

  const ScanCardUseCase(this._repository);

  @override
  Future<CardDetails> call(ScanCardParams params) async {
    return _repository.scanCard(params.imagePath);
  }
}
