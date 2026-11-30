import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/layout_editor/domain/entities/layout_document.dart';

class LayoutDocumentModel {
  const LayoutDocumentModel({
    required this.id,
    required this.facilityId,
    required this.name,
    required this.updatedAt,
  });

  final String id;
  final String facilityId;
  final String name;
  final DateTime updatedAt;

  factory LayoutDocumentModel.fromJson(Map<String, dynamic> json) {
    return LayoutDocumentModel(
      id: Json.string(json, 'id'),
      facilityId: Json.string(json, 'facilityId'),
      name: Json.string(json, 'name'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'facilityId': facilityId,
    'name': name,
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  LayoutDocument toEntity() {
    return LayoutDocument(
      id: id,
      facilityId: facilityId,
      name: name,
      updatedAt: updatedAt,
    );
  }
}
