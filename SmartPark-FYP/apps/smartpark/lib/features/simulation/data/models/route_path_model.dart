class RoutePathModel {
  const RoutePathModel({required this.id});

  final String id;

  Map<String, dynamic> toJson() => {'id': id};
}
