import 'package:jobtrack/features/applications/domain/application_status.dart';

class JobApplication {
  const JobApplication({
    required this.id,
    required this.companyName,
    required this.jobTitle,
    this.jobUrl,
    this.location,
    this.jobDescription,
    this.notes,
    required this.status,
    this.appliedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String companyName;
  final String jobTitle;
  final String? jobUrl;
  final String? location;
  final String? jobDescription;
  final String? notes;
  final ApplicationStatus status;
  final DateTime? appliedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    final rawAppliedAt = json['applied_at'] as String?;

    return JobApplication(
      id: json['id'] as String,
      companyName: json['company_name'] as String,
      jobTitle: json['job_title'] as String,
      jobUrl: json['job_url'] as String?,
      location: json['location'] as String?,
      jobDescription: json['job_description'] as String?,
      notes: json['notes'] as String?,
      status: ApplicationStatus.fromJson(json['status'] as String),
      appliedAt: rawAppliedAt == null ? null : DateTime.parse(rawAppliedAt),
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}
