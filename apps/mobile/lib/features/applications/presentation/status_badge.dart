import 'package:jobtrack/features/applications/domain/application_status.dart';
import 'package:material_ui/material_ui.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final ApplicationStatus status;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final bgColor = switch (status) {
      ApplicationStatus.applied => const Color(0xFFD8E6FA),
      ApplicationStatus.screening => const Color(0xFFE6E0F7),
      ApplicationStatus.interviewing => const Color(0xFFFFE1A8),
      ApplicationStatus.offer => const Color(0xFF0B5D57),
      ApplicationStatus.accepted => const Color(0xFFD3F0DC),
      ApplicationStatus.rejected => const Color(0xFFFBDADA),
      ApplicationStatus.wishlist ||
      ApplicationStatus.withdrawn ||
      ApplicationStatus.ghosted => const Color(0xFFE9EDF0),
    };
    final textColor = switch (status) {
      ApplicationStatus.applied => const Color(0xFF153E75),
      ApplicationStatus.screening => const Color(0xFF40307A),
      ApplicationStatus.interviewing => const Color(0xFF5C3B00),
      ApplicationStatus.offer => const Color(0xFFFFFFFF),
      ApplicationStatus.accepted => const Color(0xFF14532D),
      ApplicationStatus.rejected => const Color(0xFF7A1C1C),
      ApplicationStatus.wishlist ||
      ApplicationStatus.withdrawn ||
      ApplicationStatus.ghosted => const Color(0xFF4D5C68),
    };

    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.all(Radius.circular(999)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      child: Text(
        status.label,
        style: textTheme.labelMedium?.copyWith(
          color: textColor,
          fontWeight: .w600,
        ),
      ),
    );
  }
}
