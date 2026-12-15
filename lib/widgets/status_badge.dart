import 'package:material_ui/material_ui.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/gift_status.dart';
import '../theme/app_colors.dart';
import 'app_motion.dart';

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
          PhosphorIconsRegular.lightbulb,
        ),
      GiftStatus.bought => (
          AppColors.boughtContainer,
          AppColors.boughtBadge,
          PhosphorIconsRegular.shoppingBag,
        ),
      GiftStatus.given => (
          AppColors.givenContainer,
          AppColors.givenBadge,
          PhosphorIconsRegular.gift,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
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

/// Interactive 3-step Idea -> Bought -> Given tracker matching the Stitch design.
class GiftStatusJourneyTracker extends StatelessWidget {
  const GiftStatusJourneyTracker({
    super.key,
    required this.currentStatus,
    this.onSelectStatus,
    this.onAdvanceStatus,
    this.compact = false,
  });

  final GiftStatus currentStatus;
  final ValueChanged<GiftStatus>? onSelectStatus;
  final VoidCallback? onAdvanceStatus;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final trackBg = AppColors.adaptiveSurfaceLow(context);
    final mutedText = AppColors.adaptiveTextSecondary(context);
    final animate = AppMotion.enabled(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: trackBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          for (final step in GiftStatus.values)
            Expanded(
              child: _JourneyStepPill(
                status: step,
                isActive: currentStatus == step,
                isCompleted: step.index < currentStatus.index,
                mutedText: mutedText,
                compact: compact,
                animate: animate,
                onTap: _tapHandlerFor(step),
              ),
            ),
        ],
      ),
    );
  }

  VoidCallback? _tapHandlerFor(GiftStatus step) {
    if (onSelectStatus != null) {
      return () => onSelectStatus!(step);
    }
    if (onAdvanceStatus != null && step == currentStatus.nextStatus) {
      return onAdvanceStatus;
    }
    return null;
  }
}

class _JourneyStepPill extends StatelessWidget {
  const _JourneyStepPill({
    required this.status,
    required this.isActive,
    required this.isCompleted,
    required this.mutedText,
    required this.compact,
    required this.animate,
    this.onTap,
  });

  final GiftStatus status;
  final bool isActive;
  final bool isCompleted;
  final Color mutedText;
  final bool compact;
  final bool animate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (activeBg, activeFg, regularIcon, filledIcon) = switch (status) {
      GiftStatus.idea => (
          AppColors.ideaContainer,
          AppColors.onSecondaryContainer,
          PhosphorIconsRegular.lightbulb,
          PhosphorIconsFill.lightbulb,
        ),
      GiftStatus.bought => (
          AppColors.boughtContainer,
          AppColors.onPrimaryContainer,
          PhosphorIconsRegular.shoppingBag,
          PhosphorIconsFill.shoppingBag,
        ),
      GiftStatus.given => (
          AppColors.givenContainer,
          AppColors.onTertiaryContainer,
          PhosphorIconsRegular.gift,
          PhosphorIconsFill.gift,
        ),
    };

    final bgColor = isActive
        ? activeBg
        : isCompleted
            ? activeBg.withValues(alpha: 0.45)
            : Colors.transparent;
    final fgColor = isActive
        ? activeFg
        : isCompleted
            ? activeFg.withValues(alpha: 0.85)
            : mutedText;

    return ScaleTap(
      onTap: onTap,
      scaleDown: 0.95,
      child: AnimatedContainer(
        duration: animate ? AppMotion.micro : Duration.zero,
        curve: AppMotion.easeOut,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 6 : 10,
          vertical: compact ? 6 : 7,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(999),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 1),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isActive || isCompleted ? filledIcon : regularIcon,
              size: compact ? 13 : 14,
              color: fgColor,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                status.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: compact ? 11 : 12,
                  fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                  color: fgColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
