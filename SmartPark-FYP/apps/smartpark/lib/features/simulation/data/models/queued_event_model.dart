class QueuedEventModel {
  const QueuedEventModel({required this.id});

  final String id;

  Map<String, dynamic> toJson() => {'id': id};
}
