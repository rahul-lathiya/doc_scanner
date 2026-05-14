
import 'package:get_it/get_it.dart';

import '../../core/utils/card_parser.dart';
import '../../core/utils/passbook_parser.dart';
import '../../data/datasources/ocr_datasource.dart';
import '../../data/repositories/card_scanner_repository_impl.dart';
import '../../data/repositories/passbook_repository_impl.dart';
import '../../domain/repositories/card_scanner_repository.dart';
import '../../domain/repositories/passbook_repository.dart';
import '../../domain/usecases/scan_card_usecase.dart';
import '../../domain/usecases/scan_passbook_usecase.dart';
import '../../domain/usecases/validate_card_usecase.dart';
import '../../presentation/blocs/card_scanner/card_scanner_bloc.dart';
import '../../presentation/blocs/passbook_scanner/passbook_scanner_bloc.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  // ─── External / Utilities ─────────────────────────────────────────────────
  sl.registerLazySingleton<OcrDataSource>(() => MlKitOcrDataSource());
  sl.registerLazySingleton<CardParser>(() => CardParser());
  sl.registerLazySingleton<PassbookParser>(() => PassbookParser());

  // ─── Repositories ─────────────────────────────────────────────────────────
  sl.registerLazySingleton<CardScannerRepository>(
    () => CardScannerRepositoryImpl(
      ocrDataSource: sl<OcrDataSource>(),
      cardParser: sl<CardParser>(),
    ),
  );

  sl.registerLazySingleton<PassbookRepository>(
    () => PassbookRepositoryImpl(
      ocrDataSource: sl<OcrDataSource>(),
      passbookParser: sl<PassbookParser>(),
    ),
  );

  // ─── Use Cases ────────────────────────────────────────────────────────────
  sl.registerLazySingleton<ScanCardUseCase>(
    () => ScanCardUseCase(sl<CardScannerRepository>()),
  );

  sl.registerLazySingleton<ValidateCardUseCase>(
    () => ValidateCardUseCase(sl<CardScannerRepository>()),
  );

  sl.registerLazySingleton<ScanPassbookUseCase>(
    () => ScanPassbookUseCase(sl<PassbookRepository>()),
  );

  // ─── BLoCs (factory — new instance per page) ──────────────────────────────
  sl.registerFactory<CardScannerBloc>(
    () => CardScannerBloc(
      scanCardUseCase: sl<ScanCardUseCase>(),
      validateCardUseCase: sl<ValidateCardUseCase>(),
    ),
  );

  sl.registerFactory<PassbookScannerBloc>(
    () => PassbookScannerBloc(
      scanPassbookUseCase: sl<ScanPassbookUseCase>(),
    ),
  );
}
