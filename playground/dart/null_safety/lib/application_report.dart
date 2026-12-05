class ApplicationReport {
  int buildCount = 0;
  late final String startedAt;
  late final String summary = _buildSummary();

  String _buildSummary() {
    buildCount++;
    return 'Report ready';
  }

  void start(String time) {
    startedAt = time;
  }
}
