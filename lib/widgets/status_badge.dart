import 'package:material_ui/material_ui.dart';

import '../models/gift_status.dart';
import '../theme/app_colors.dart';

/// Pill badge visualizing a [GiftStatus] (Idea, Bought, or Given).
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final GiftStatus status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (status) {
      GiftStatus.idea => (
          AppColors.ideaContainer,
          AppColors.ideaBadge,
          Icons.lightbulb_outline,
        ),
      GiftStatus.bought => (
          AppColors.boughtContainer,
          AppColors.boughtBadge,
          Icons.shopping_bag_outlined,
        ),
      GiftStatus.given => (
          AppColors.givenContainer,
          AppColors.givenBadge,
          Icons.card_giftcard,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
