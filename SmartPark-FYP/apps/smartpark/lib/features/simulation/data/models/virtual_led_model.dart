class VirtualLedModel {
  const VirtualLedModel({required this.id});

  final String id;

  Map<String, dynamic> toJson() => {'id': id};
}
