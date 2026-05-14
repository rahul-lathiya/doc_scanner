
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/utils/app_theme.dart';

class InfoRow extends StatelessWidget {
  final String label;
  final String? value;
  final bool copyable;
  final Color? valueColor;

  const InfoRow({
    super.key,
    required this.label,
    this.value,
    this.copyable = false,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final displayValue = value ?? '—';
    final isAvailable = value != null && value!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.5,
              ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    displayValue,
                    style: TextStyle(
                      color: valueColor ??
                          (isAvailable ? AppColors.textPrimary : AppColors.textSecondary),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      fontFamily: isAvailable ? 'monospace' : null,
                    ),
                  ),
                ),
                if (copyable && isAvailable)
                  IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    color: AppColors.secondary,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: value!));
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('$label copied'),
                          duration: const Duration(seconds: 1),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
