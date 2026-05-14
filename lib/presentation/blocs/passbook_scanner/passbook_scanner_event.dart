
part of 'passbook_scanner_bloc.dart';

abstract class PassbookScannerEvent extends Equatable {
  const PassbookScannerEvent();

  @override
  List<Object?> get props => [];
}

class ScanPassbookFromImage extends PassbookScannerEvent {
  final String imagePath;
  const ScanPassbookFromImage({required this.imagePath});

  @override
  List<Object?> get props => [imagePath];
}

class ResetPassbookScanner extends PassbookScannerEvent {
  const ResetPassbookScanner();
}
