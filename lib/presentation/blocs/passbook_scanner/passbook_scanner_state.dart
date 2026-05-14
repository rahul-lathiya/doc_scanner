
part of 'passbook_scanner_bloc.dart';

abstract class PassbookScannerState extends Equatable {
  const PassbookScannerState();

  @override
  List<Object?> get props => [];
}

class PassbookScannerInitial extends PassbookScannerState {
  const PassbookScannerInitial();
}

class PassbookScannerLoading extends PassbookScannerState {
  const PassbookScannerLoading();
}

class PassbookScannerSuccess extends PassbookScannerState {
  final BankDetails bankDetails;
  final String imagePath;

  const PassbookScannerSuccess({
    required this.bankDetails,
    required this.imagePath,
  });

  @override
  List<Object?> get props => [bankDetails, imagePath];
}

class PassbookScannerFailure extends PassbookScannerState {
  final String message;
  const PassbookScannerFailure({required this.message});

  @override
  List<Object?> get props => [message];
}
