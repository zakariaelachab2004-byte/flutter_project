class ClassificationResult {
  final String category;
  final String label;
  final double score;

  const ClassificationResult({
    required this.category,
    required this.label,
    required this.score,
  });
}
