
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/exceptions.dart';
import '../../../domain/entities/card_details.dart';
import '../../../domain/usecases/scan_card_usecase.dart';
import '../../../domain/usecases/validate_card_usecase.dart';

part 'card_scanner_event.dart';
part 'card_scanner_state.dart';

class CardScannerBloc extends Bloc<CardScannerEvent, CardScannerState> {
  final ScanCardUseCase _scanCardUseCase;
  final ValidateCardUseCase _validateCardUseCase;

  CardScannerBloc({
    required ScanCardUseCase scanCardUseCase,
    required ValidateCardUseCase validateCardUseCase,
  })  : _scanCardUseCase = scanCardUseCase,
        _validateCardUseCase = validateCardUseCase,
        super(const CardScannerInitial()) {
    on<ScanCardFromCamera>(_onScanCard);
    on<ResetCardScanner>(_onReset);
  }

  Future<void> _onScanCard(
    ScanCardFromCamera event,
    Emitter<CardScannerState> emit,
  ) async {
    emit(const CardScannerLoading());
    try {
      final details = await _scanCardUseCase(
        ScanCardParams(imagePath: event.imagePath),
      );

      final isValid = details.cardNumber != null
          ? _validateCardUseCase(details.cardNumber!)
          : false;

      emit(CardScannerSuccess(
        cardDetails: details,
        imagePath: event.imagePath,
        isCardValid: isValid,
      ));
    } on ParseException catch (e) {
      emit(CardScannerFailure(message: e.message));
    } catch (e) {
      emit(CardScannerFailure(message: 'An unexpected error occurred: $e'));
    }
  }

  void _onReset(ResetCardScanner event, Emitter<CardScannerState> emit) {
    emit(const CardScannerInitial());
  }
}
