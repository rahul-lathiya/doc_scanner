import 'package:flutter/material.dart';

import 'core/di/injection_container.dart';
import 'core/utils/app_theme.dart';
import 'presentation/pages/card_scanner_page.dart';
import 'presentation/pages/home_page.dart';
import 'presentation/pages/passbook_scanner_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const DocuScanApp());
}

class DocuScanApp extends StatelessWidget {
  const DocuScanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DocuScan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      initialRoute: HomePage.routeName,
      routes: {
        HomePage.routeName: (_) => const HomePage(),
        CardScannerPage.routeName: (_) => const CardScannerPage(),
        PassbookScannerPage.routeName: (_) => const PassbookScannerPage(),
      },
    );
  }
}
