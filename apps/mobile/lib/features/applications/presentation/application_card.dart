import 'package:material_ui/material_ui.dart';

class ApplicationCard extends StatelessWidget {
  const ApplicationCard({
    super.key,
    required this.companyName,
    required this.jobTitle,
    this.location,
  });

  final String companyName;
  final String jobTitle;
  final String? location;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: Colors.white,
      elevation: 0,
      margin: .zero,
      shape: const RoundedRectangleBorder(
        borderRadius: .all(Radius.circular(18)),
        side: BorderSide(color: Color(0xFFD5DDE3)),
      ),
      child: Padding(
        padding: const .all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 42,
              height: 42,
              alignment: .center,
              decoration: const BoxDecoration(
                color: Color(0xFFDDEFEC),
                borderRadius: .all(Radius.circular(12)),
              ),
              child: Icon(Icons.work_outline, color: colorScheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: .min,
                children: [
                  Text(
                    jobTitle,
                    style: textTheme.titleMedium?.copyWith(fontWeight: .w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    companyName,
                    style: textTheme.bodyMedium?.copyWith(fontWeight: .w500),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    location ?? 'Lokasi belum diisi',
                    style: textTheme.bodyMedium?.copyWith(
                      fontStyle: location == null ? .italic : .normal,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
