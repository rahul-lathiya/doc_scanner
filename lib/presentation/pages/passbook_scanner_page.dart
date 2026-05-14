import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection_container.dart';
import '../../core/utils/app_theme.dart';
import '../blocs/passbook_scanner/passbook_scanner_bloc.dart';
import '../widgets/info_row.dart';
import '../widgets/scan_action_buttons.dart';
import '../widgets/scanned_image_preview.dart';

class PassbookScannerPage extends StatelessWidget {
  static const routeName = '/passbook-scanner';

  const PassbookScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PassbookScannerBloc>(
      create: (_) => sl<PassbookScannerBloc>(),
      child: const _PassbookScannerView(),
    );
  }
}

class _PassbookScannerView extends StatelessWidget {
  const _PassbookScannerView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Passbook Scanner'),
        actions: [
          BlocBuilder<PassbookScannerBloc, PassbookScannerState>(
            builder: (context, state) {
              if (state is PassbookScannerSuccess ||
                  state is PassbookScannerFailure) {
                return IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () => context.read<PassbookScannerBloc>().add(
                    const ResetPassbookScanner(),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocConsumer<PassbookScannerBloc, PassbookScannerState>(
        listener: (context, state) {
          if (state is PassbookScannerFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: switch (state) {
              PassbookScannerInitial() => const _InitialView(
                key: ValueKey('init'),
              ),
              PassbookScannerLoading() => const _LoadingView(
                key: ValueKey('loading'),
              ),
              PassbookScannerSuccess() => _SuccessView(
                key: const ValueKey('success'),
                state: state,
              ),
              PassbookScannerFailure() => _ErrorView(
                key: const ValueKey('error'),
                message: state.message,
              ),
              _ => const SizedBox.shrink(),
            },
          );
        },
      ),
    );
  }
}

class _InitialView extends StatelessWidget {
  const _InitialView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 32),
          _PassbookIllustration(),
          const SizedBox(height: 32),
          const Text(
            'Scan Bank Passbook',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Capture or upload a passbook page to extract\naccount details automatically.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 15,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 40),
          ScanActionButtons(
            onImageSelected: (path) {
              context.read<PassbookScannerBloc>().add(
                ScanPassbookFromImage(imagePath: path),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PassbookIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF004D40), Color(0xFF00695C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF004D40).withValues(alpha: 0.5),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.account_balance_rounded,
                  color: Colors.white,
                  size: 28,
                ),
                SizedBox(width: 12),
                Text(
                  'BANK PASSBOOK',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
            _passbookField('Account Holder', 'YOUR NAME'),
            _passbookField('Account Number', 'XXXXXXXXXXXX'),
            _passbookField('IFSC Code', 'BANKXXXXXXXX'),
          ],
        ),
      ),
    );
  }

  Widget _passbookField(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.6),
            fontSize: 12,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.secondary),
          SizedBox(height: 24),
          Text(
            'Scanning passbook...',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),
          SizedBox(height: 8),
          Text(
            'Detecting IFSC, Account Number & Name',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  final PassbookScannerSuccess state;
  const _SuccessView({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final bank = state.bankDetails;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScannedImagePreview(imagePath: state.imagePath),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'BANK DETAILS',
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const Divider(height: 24, color: Colors.white12),
                  InfoRow(
                    label: 'Account Holder',
                    value: bank.accountHolderName,
                    copyable: true,
                  ),
                  InfoRow(
                    label: 'Account Number',
                    value: bank.accountNumber,
                    copyable: true,
                  ),
                  InfoRow(
                    label: 'IFSC Code',
                    value: bank.ifscCode,
                    copyable: true,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  const _ErrorView({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 72,
              color: AppColors.error,
            ),
            const SizedBox(height: 20),
            const Text(
              'Scan Failed',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => context.read<PassbookScannerBloc>().add(
                const ResetPassbookScanner(),
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
