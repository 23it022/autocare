import 'package:flutter/material.dart';
import '../models/reminder.dart';
import '../utils/date_utils.dart';
import '../utils/theme.dart';

/// Tile widget for displaying a reminder with toggle switch.
class ReminderTile extends StatelessWidget {
  final Reminder reminder;
  final String? vehicleName;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const ReminderTile({
    super.key,
    required this.reminder,
    this.vehicleName,
    this.onToggle,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isOverdue = reminder.isOverdue && reminder.isActive;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Type emoji
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: (isOverdue
                          ? AppTheme.errorRed
                          : AppTheme.primaryPurple)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: Text(
                    reminder.type.icon,
                    style: const TextStyle(fontSize: 20),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Reminder info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      reminder.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        decoration: !reminder.isActive
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        if (vehicleName != null) ...[
                          Icon(
                            Icons.directions_car_rounded,
                            size: 12,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.5),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            vehicleName!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.5),
                            ),
                          ),
                          const SizedBox(width: 8),
                        ],
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: isOverdue
                                ? AppTheme.errorRed.withValues(alpha: 0.15)
                                : AppTheme.accentTeal.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            isOverdue
                                ? 'Overdue'
                                : AppDateUtils.getRelativeTime(
                                    reminder.dueDate),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color:
                                  isOverdue ? AppTheme.errorRed : AppTheme.accentTeal,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Toggle switch
              if (onToggle != null)
                Switch(
                  value: reminder.isActive,
                  onChanged: onToggle,
                  activeColor: AppTheme.primaryPurple,
                ),
              if (onDelete != null)
                IconButton(
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.4),
                  ),
                  onPressed: onDelete,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
