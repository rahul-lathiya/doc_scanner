
part of 'card_scanner_bloc.dart';

abstract class CardScannerState extends Equatable {
  const CardScannerState();

  @override
  List<Object?> get props => [];
}

class CardScannerInitial extends CardScannerState {
  const CardScannerInitial();
}

class CardScannerLoading extends CardScannerState {
  const CardScannerLoading();
}

class CardScannerSuccess extends CardScannerState {
  final CardDetails cardDetails;
  final String imagePath;
  final bool isCardValid;

  const CardScannerSuccess({
    required this.cardDetails,
    required this.imagePath,
    required this.isCardValid,
  });

  @override
  List<Object?> get props => [cardDetails, imagePath, isCardValid];
}

class CardScannerFailure extends CardScannerState {
  final String message;
  const CardScannerFailure({required this.message});

  @override
  List<Object?> get props => [message];
}
