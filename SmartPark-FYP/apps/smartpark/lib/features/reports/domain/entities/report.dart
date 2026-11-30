class Report {
  const Report({
    required this.id,
    required this.name,
    required this.status,
    required this.generatedAt,
  });

  final String id;
  final String name;
  final String status;
  final DateTime generatedAt;
}
