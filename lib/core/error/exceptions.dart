class CameraException implements Exception {
  final String message;
  const CameraException(this.message);
}

class OcrException implements Exception {
  final String message;
  const OcrException(this.message);
}

class ParseException implements Exception {
  final String message;
  const ParseException(this.message);
}

class ImagePickerException implements Exception {
  final String message;
  const ImagePickerException(this.message);
}
