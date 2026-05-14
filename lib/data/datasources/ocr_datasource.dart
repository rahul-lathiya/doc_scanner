
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../core/error/exceptions.dart';

abstract class OcrDataSource {
  Future<String> extractText(String imagePath);
  Future<void> dispose();
}

class MlKitOcrDataSource implements OcrDataSource {
  late final TextRecognizer _recognizer;

  MlKitOcrDataSource() {
    _recognizer = TextRecognizer(script: TextRecognitionScript.latin);
  }

  @override
  Future<String> extractText(String imagePath) async {
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognisedText = await _recognizer.processImage(inputImage);

      final buffer = StringBuffer();
      for (final block in recognisedText.blocks) {
        for (final line in block.lines) {
          buffer.writeln(line.text);
        }
        buffer.writeln();
      }

      final result = buffer.toString().trim();
      if (result.isEmpty) {
        throw const OcrException('No text detected in image. Try a clearer scan.');
      }
      return result;
    } on OcrException {
      rethrow;
    } catch (e) {
      throw OcrException('OCR processing failed: $e');
    }
  }

  @override
  Future<void> dispose() async {
    await _recognizer.close();
  }
}
