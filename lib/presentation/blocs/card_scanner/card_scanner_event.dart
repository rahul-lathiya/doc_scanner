
part of 'card_scanner_bloc.dart';

abstract class CardScannerEvent extends Equatable {
  const CardScannerEvent();

  @override
  List<Object?> get props => [];
}

class ScanCardFromCamera extends CardScannerEvent {
  final String imagePath;
  const ScanCardFromCamera({required this.imagePath});

  @override
  List<Object?> get props => [imagePath];
}

class ResetCardScanner extends CardScannerEvent {
  const ResetCardScanner();
}
