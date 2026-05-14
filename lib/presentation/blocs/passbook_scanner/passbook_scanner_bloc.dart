
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/error/exceptions.dart';
import '../../../domain/entities/bank_details.dart';
import '../../../domain/usecases/scan_passbook_usecase.dart';

part 'passbook_scanner_event.dart';
part 'passbook_scanner_state.dart';

class PassbookScannerBloc extends Bloc<PassbookScannerEvent, PassbookScannerState> {
  final ScanPassbookUseCase _scanPassbookUseCase;

  PassbookScannerBloc({required ScanPassbookUseCase scanPassbookUseCase})
      : _scanPassbookUseCase = scanPassbookUseCase,
        super(const PassbookScannerInitial()) {
    on<ScanPassbookFromImage>(_onScanPassbook);
    on<ResetPassbookScanner>(_onReset);
  }

  Future<void> _onScanPassbook(
    ScanPassbookFromImage event,
    Emitter<PassbookScannerState> emit,
  ) async {
    emit(const PassbookScannerLoading());
    try {
      final details = await _scanPassbookUseCase(
        ScanPassbookParams(imagePath: event.imagePath),
      );

      emit(PassbookScannerSuccess(
        bankDetails: details,
        imagePath: event.imagePath,
      ));
    } on ParseException catch (e) {
      emit(PassbookScannerFailure(message: e.message));
    } catch (e) {
      emit(PassbookScannerFailure(message: 'An unexpected error occurred: $e'));
    }
  }

  void _onReset(ResetPassbookScanner event, Emitter<PassbookScannerState> emit) {
    emit(const PassbookScannerInitial());
  }
}
