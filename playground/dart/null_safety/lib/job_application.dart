class JobApplication {
  JobApplication({
    required this.company,
    this.interviewDate
  });

  final String company;
  String? interviewDate;

  String interviewSummary() {
    String? date = interviewDate;
    if (date == null) return '$company: no interview scheduled';
    return '$company: interview on $date';
  }
}