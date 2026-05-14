
import '../../core/error/exceptions.dart';
import '../../core/utils/passbook_parser.dart';
import '../../domain/entities/bank_details.dart';
import '../../domain/repositories/passbook_repository.dart';
import '../datasources/ocr_datasource.dart';

class PassbookRepositoryImpl implements PassbookRepository {
  final OcrDataSource _ocrDataSource;
  final PassbookParser _passbookParser;

  const PassbookRepositoryImpl({
    required OcrDataSource ocrDataSource,
    required PassbookParser passbookParser,
  })  : _ocrDataSource = ocrDataSource,
        _passbookParser = passbookParser;

  @override
  Future<BankDetails> scanPassbook(String imagePath) async {
    try {
      final rawText = await _ocrDataSource.extractText(imagePath);
      final details = _passbookParser.parsePassbook(rawText);

      if (!details.hasData) {
        throw const ParseException(
          'Could not extract bank details. Ensure the passbook page is clearly visible.',
        );
      }

      return details;
    } on OcrException catch (e) {
      throw ParseException('OCR failed: ${e.message}');
    } on ParseException {
      rethrow;
    } catch (e) {
      throw ParseException('Unexpected error scanning passbook: $e');
    }
  }
}
