import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/theme/app_colors.dart';
import 'package:giftmind/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppColors', () {
    test('defines distinct warm primary, secondary, and tertiary colors', () {
      expect(AppColors.primary, isNot(equals(AppColors.secondary)));
      expect(AppColors.secondary, isNot(equals(AppColors.tertiary)));
      expect(AppColors.primary, isNot(equals(AppColors.tertiary)));
    });

    test('uses warm background rather than stark white or corporate blue', () {
      expect(AppColors.background.r, greaterThan(0.95));
      expect(AppColors.primary.r, greaterThan(AppColors.primary.b));
    });

    test('defines distinct semantic gift status badge colors', () {
      expect(AppColors.ideaBadge, isNot(equals(AppColors.boughtBadge)));
      expect(AppColors.boughtBadge, isNot(equals(AppColors.givenBadge)));
    });
  });

  group('AppTheme', () {
    test('enables Material 3 with light brightness', () {
      final theme = AppTheme.light;
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.brightness, Brightness.light);
    });

    test('configures expected scaffold background and primary accent', () {
      final theme = AppTheme.light;
      expect(theme.scaffoldBackgroundColor, AppColors.background);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.secondary, AppColors.secondary);
      expect(theme.colorScheme.tertiary, AppColors.tertiary);
    });

    test('configures card and input themes with 20dp rounded corners', () {
      final theme = AppTheme.light;
      final cardShape = theme.cardTheme.shape as RoundedRectangleBorder;
      expect(cardShape.borderRadius, BorderRadius.circular(20));
      expect(theme.inputDecorationTheme.filled, isTrue);
    });

    test('provides warm celebratory dark theme with 20dp rounded cards', () {
      final theme = AppTheme.dark;
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, AppColors.darkBackground);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.secondary, AppColors.secondary);
      final cardShape = theme.cardTheme.shape as RoundedRectangleBorder;
      expect(cardShape.borderRadius, BorderRadius.circular(20));
    });
  });
}
