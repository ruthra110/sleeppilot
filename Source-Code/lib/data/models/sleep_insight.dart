enum InsightSeverity { good, info, warning }

class SleepInsight {
  final String title;
  final String message;
  final String recommendation;
  final InsightSeverity severity;
  final String category;

  const SleepInsight({
    required this.title,
    required this.message,
    required this.recommendation,
    required this.severity,
    required this.category,
  });
}
