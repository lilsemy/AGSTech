import 'package:app_frontend/styles/app_themes.dart';
import 'package:flutter/material.dart';

enum SnackBarType { error, warning, info, success }

class AppSnackbar {
  static void show(
    BuildContext context, {
    required String message,
    SnackBarType type = SnackBarType.info,
  }) {
    final colors = {
      SnackBarType.error: AppColors.red,
      SnackBarType.warning: AppColors.copper,
      SnackBarType.info: AppColors.navy,
      SnackBarType.success: AppColors.sageDark
    };

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: colors[type],
        content: Text(
          message,
          style: const TextStyle(color: AppColors.white, fontSize: 14),
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
