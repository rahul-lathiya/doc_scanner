import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/di/injection_container.dart';
import '../../core/utils/app_theme.dart';
import '../blocs/card_scanner/card_scanner_bloc.dart';
import '../widgets/info_row.dart';
import '../widgets/scan_action_buttons.dart';
import '../widgets/scanned_image_preview.dart';

class CardScannerPage extends StatelessWidget {
  static const routeName = '/card-scanner';

  const CardScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<CardScannerBloc>(
      create: (_) => sl<CardScannerBloc>(),
      child: const _CardScannerView(),
    );
  }
}

class _CardScannerView extends StatelessWidget {
  const _CardScannerView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Card Scanner'),
        actions: [
          BlocBuilder<CardScannerBloc, CardScannerState>(
            builder: (context, state) {
              if (state is CardScannerSuccess || state is CardScannerFailure) {
                return IconButton(
                  icon: const Icon(Icons.refresh_rounded),
                  onPressed: () => context.read<CardScannerBloc>().add(
                    const ResetCardScanner(),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
      body: BlocConsumer<CardScannerBloc, CardScannerState>(
        listener: (context, state) {
          if (state is CardScannerFailure) {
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
              CardScannerInitial() => const _InitialView(key: ValueKey('init')),
              CardScannerLoading() => const _LoadingView(
                key: ValueKey('loading'),
              ),
              CardScannerSuccess() => _SuccessView(
                key: const ValueKey('success'),
                state: state,
              ),
              CardScannerFailure() => _ErrorView(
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
          _CardIllustration(),
          const SizedBox(height: 32),
          const Text(
            'Scan Your Card',
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Point your camera at a credit or debit card,\nor upload an image from your gallery.',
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
              context.read<CardScannerBloc>().add(
                ScanCardFromCamera(imagePath: path),
              );
            },
          ),
          const SizedBox(height: 24),
          _HintChips(),
        ],
      ),
    );
  }
}

class _CardIllustration extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1A237E), Color(0xFF283593)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha:0.5),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -30,
            right: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha:0.05),
              ),
            ),
          ),
          Positioned(
            bottom: -20,
            left: -20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.secondary.withValues(alpha:0.1),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 44,
                      height: 34,
                      decoration: BoxDecoration(
                        color: Colors.amber.withValues(alpha:0.8),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    Icon(
                      Icons.wifi_rounded,
                      color: Colors.white.withValues(alpha:0.6),
                      size: 28,
                    ),
                  ],
                ),
                const Text(
                  'XXXX  XXXX  XXXX  1234',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    letterSpacing: 3,
                    fontFamily: 'monospace',
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CARD HOLDER',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha:0.5),
                            fontSize: 10,
                            letterSpacing: 1,
                          ),
                        ),
                        const Text(
                          'YOUR NAME',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'EXPIRES',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha:0.5),
                            fontSize: 10,
                            letterSpacing: 1,
                          ),
                        ),
                        const Text(
                          'MM/YY',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HintChips extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    const hints = [
      'Good lighting',
      'Flat surface',
      'Avoid glare',
      'Card fully visible',
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: hints
          .map(
            (h) => Chip(
              label: Text(
                h,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                ),
              ),
              backgroundColor: AppColors.cardBg,
              side: BorderSide(color: AppColors.secondary.withValues(alpha:0.2)),
              padding: EdgeInsets.zero,
            ),
          )
          .toList(),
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
            'Scanning card...',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 16),
          ),
          SizedBox(height: 8),
          Text(
            'Running OCR & parsing',
            style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _SuccessView extends StatelessWidget {
  final CardScannerSuccess state;
  const _SuccessView({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final card = state.cardDetails;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScannedImagePreview(imagePath: state.imagePath),
          const SizedBox(height: 24),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color:
                      (state.isCardValid ? AppColors.success : AppColors.error)
                          .withValues(alpha:0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: state.isCardValid
                        ? AppColors.success
                        : AppColors.error,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      state.isCardValid
                          ? Icons.verified_rounded
                          : Icons.warning_amber_rounded,
                      size: 16,
                      color: state.isCardValid
                          ? AppColors.success
                          : AppColors.error,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      state.isCardValid ? 'Luhn Valid' : 'Luhn Invalid',
                      style: TextStyle(
                        color: state.isCardValid
                            ? AppColors.success
                            : AppColors.error,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'EXTRACTED DATA',
                    style: TextStyle(
                      color: AppColors.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const Divider(height: 24, color: Colors.white12),
                  InfoRow(
                    label: 'Card Number',
                    value: card.maskedCardNumber,
                    copyable: false,
                  ),
                  InfoRow(
                    label: 'Raw Number',
                    value: card.cardNumber,
                    copyable: true,
                  ),
                  InfoRow(label: 'Expiry Date', value: card.expiryDate),
                  InfoRow(label: 'Card Holder', value: card.cardHolderName),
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
              onPressed: () =>
                  context.read<CardScannerBloc>().add(const ResetCardScanner()),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}
