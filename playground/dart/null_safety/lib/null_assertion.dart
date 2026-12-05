int unsafeLength(String? s) {
  return s!.length;
}

int safeLength(String? s) {
  if (s == null) return 0;
  return s.length;
}

List<String> withDefaultTags(List<String>? extra) {
  // TODO: pakai ...?
  return ['applied', ...?extra];
}
