import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

class CameraFailure extends Failure {
  const CameraFailure(super.message);
}

class OcrFailure extends Failure {
  const OcrFailure(super.message);
}

class ParseFailure extends Failure {
  const ParseFailure(super.message);
}

class ImagePickerFailure extends Failure {
  const ImagePickerFailure(super.message);
}
