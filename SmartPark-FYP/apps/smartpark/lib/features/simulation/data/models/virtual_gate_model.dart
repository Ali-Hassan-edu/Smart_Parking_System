class VirtualGateModel {
  const VirtualGateModel({required this.id});

  final String id;

  Map<String, dynamic> toJson() => {'id': id};
}
