import 'package:flutter_test/flutter_test.dart';
import 'package:giftmind/theme/app_colors.dart';
import 'package:giftmind/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppTheme component themes', () {
    final theme = AppTheme.light;

    test('configures AppBarTheme without elevation', () {
      expect(theme.appBarTheme.backgroundColor, AppColors.background);
      expect(theme.appBarTheme.elevation, 0);
      expect(theme.appBarTheme.centerTitle, isFalse);
    });

    test('configures FloatingActionButtonTheme with primary accent', () {
      expect(theme.floatingActionButtonTheme.backgroundColor, AppColors.primary);
      expect(theme.floatingActionButtonTheme.foregroundColor, Colors.white);
    });

    test('configures NavigationBarTheme indicator color', () {
      expect(theme.navigationBarTheme.backgroundColor, AppColors.surface);
      expect(theme.navigationBarTheme.indicatorColor, AppColors.primaryContainer);
    });

    test('configures DividerTheme with warm card border color', () {
      expect(theme.dividerTheme.color, AppColors.cardBorder);
      expect(theme.dividerTheme.thickness, 1);
    });
  });
}
