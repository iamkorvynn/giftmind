import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Compact pill badge displaying a person's relationship label.
class RelationshipChip extends StatelessWidget {
  const RelationshipChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: isDark
            ? AppColors.darkSecondaryContainer
            : AppColors.secondaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isDark
              ? AppColors.darkOnSecondaryContainer
              : AppColors.onSecondaryContainer,
          fontSize: 11.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
