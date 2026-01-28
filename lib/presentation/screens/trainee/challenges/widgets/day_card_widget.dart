import 'package:flutter/material.dart';
import 'package:app/core/constants/app_text.dart';

class DayCardWidget extends StatelessWidget {
  final int dayNumber;
  final bool isCompleted;
  final bool isToday;
  final bool isFuture;
  final bool isSubmitting;
  final ColorScheme colorScheme;
  final VoidCallback? onTap;

  const DayCardWidget({
    super.key,
    required this.dayNumber,
    required this.isCompleted,
    required this.isToday,
    required this.isFuture,
    required this.isSubmitting,
    required this.colorScheme,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final lockedColor = colorScheme.surfaceBright;
    final highlight = colorScheme.primaryContainer;
    final completedColor = colorScheme.primary;

    // Modern replacement for withOpacity
    Color cardColor;
    if (isCompleted) {
      cardColor = Color.alphaBlend(
        completedColor.withAlpha((255 * 0.2).toInt()), // 20% opacity
        colorScheme.surface,
      );
    } else if (isToday) {
      cardColor = highlight;
    } else {
      cardColor = lockedColor;
    }

    IconData? icon;
    Color? iconColor;

    if (isCompleted) {
      icon = Icons.check_circle_rounded;
      iconColor = completedColor;
    } else if (isFuture) {
      icon = Icons.lock;
      iconColor = colorScheme.onSurfaceVariant;
    } else if (!isToday && !isCompleted) {
      icon = Icons.lock_clock;
      iconColor = colorScheme.onSurfaceVariant;
    }

    String subtitleText = isCompleted
        ? "تم الإنجاز"
        : isToday
        ? "اضغط لإكمال مهام اليوم"
        : isFuture
        ? "اليوم غير متاح بعد"
        : "انتهى هذا اليوم";

    return Card(
      color: cardColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isToday
            ? BorderSide(color: completedColor, width: 2)
            : BorderSide.none,
      ),
      child: ListTile(
        enabled: isToday && !isSubmitting && !isCompleted,
        leading: CircleAvatar(
          backgroundColor: highlight,
          child: Text(
            "$dayNumber",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        title: Text(
          "اليوم $dayNumber",
          style: TextStyle(
            fontSize: AppText.medium,
            fontWeight: FontWeight.w600,
            color: colorScheme.onSurface,
          ),
        ),
        subtitle: Text(
          subtitleText,
          style: TextStyle(color: colorScheme.onSurfaceVariant),
        ),
        trailing: icon != null ? Icon(icon, color: iconColor, size: 28) : null,
        onTap: onTap,
      ),
    );
  }
}
