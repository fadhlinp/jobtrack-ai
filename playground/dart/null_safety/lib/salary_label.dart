String salaryLabel({
  required String currency,
  int? min,
  int? max,
}) {
  if (max == null && min == null) {
    return 'Salary not specified';
  }
  if (max == null) {
    return '$currency >= $min';
  }
  if (min == null) {
    return '$currency <= $max';
  }
  return '$currency $min-$max';
}
