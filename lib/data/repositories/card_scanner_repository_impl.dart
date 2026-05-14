
import '../../core/error/exceptions.dart';
import '../../core/utils/card_parser.dart';
import '../../domain/entities/card_details.dart';
import '../../domain/repositories/card_scanner_repository.dart';
import '../datasources/ocr_datasource.dart';

class CardScannerRepositoryImpl implements CardScannerRepository {
  final OcrDataSource _ocrDataSource;
  final CardParser _cardParser;

  const CardScannerRepositoryImpl({
    required OcrDataSource ocrDataSource,
    required CardParser cardParser,
  })  : _ocrDataSource = ocrDataSource,
        _cardParser = cardParser;

  @override
  Future<CardDetails> scanCard(String imagePath) async {
    try {
      final rawText = await _ocrDataSource.extractText(imagePath);
      final details = _cardParser.parseCard(rawText);

      if (!details.hasData) {
        throw const ParseException(
          'Could not extract card details. Ensure the card is clearly visible.',
        );
      }

      return details;
    } on OcrException catch (e) {
      throw ParseException('OCR failed: ${e.message}');
    } on ParseException {
      rethrow;
    } catch (e) {
      throw ParseException('Unexpected error scanning card: $e');
    }
  }

  @override
  bool validateCard(String cardNumber) => _cardParser.isValidCard(cardNumber);
}
