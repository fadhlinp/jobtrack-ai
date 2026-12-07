import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jobtrack/features/applications/domain/job_application.dart';
import 'package:jobtrack/features/applications/presentation/application_detail_provider.dart';
import 'package:jobtrack/features/applications/presentation/status_badge.dart';
import 'package:material_ui/material_ui.dart';

class ApplicationDetailPage extends ConsumerWidget {
  const ApplicationDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applicationAsync = ref.watch(applicationDetailProvider(id));

    return Scaffold(
      appBar: AppBar(title: const Text('Detail')),
      body: applicationAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => Center(child: Text('Error: $error')),
        data: (application) => _DetailBody(application: application),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.application});

  final JobApplication application;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final appliedAt = application.appliedAt;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          application.jobTitle,
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(application.companyName, style: textTheme.titleMedium),
        const SizedBox(height: 12),
        // ListView stretches children to full width; Align keeps the badge
        // as wide as its text.
        Align(
          alignment: Alignment.centerLeft,
          child: StatusBadge(status: application.status),
        ),
        const SizedBox(height: 24),
        _DetailRow(label: 'Lokasi', value: application.location),
        _DetailRow(
          label: 'Tanggal melamar',
          value: appliedAt == null ? null : _formatDate(appliedAt),
        ),
        _DetailRow(label: 'Link lowongan', value: application.jobUrl),
        _DetailRow(label: 'Deskripsi', value: application.jobDescription),
        _DetailRow(label: 'Catatan', value: application.notes),
      ],
    );
  }
}

/// A label with its value under it, or "Belum diisi" when the value is null.
class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final value = this.value;

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value ?? 'Belum diisi',
            style: textTheme.bodyLarge?.copyWith(
              fontStyle: value == null ? FontStyle.italic : FontStyle.normal,
              color: value == null ? colorScheme.onSurfaceVariant : null,
            ),
          ),
        ],
      ),
    );
  }
}

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', //
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// 2026-12-05 → "5 Des 2026".
String _formatDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1]} ${date.year}';
