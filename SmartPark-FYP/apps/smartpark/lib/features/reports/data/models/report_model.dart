import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/reports/domain/entities/report.dart';

class ReportModel {
  const ReportModel({
    required this.id,
    required this.name,
    required this.status,
    required this.generatedAt,
  });

  final String id;
  final String name;
  final String status;
  final DateTime generatedAt;

  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      id: Json.string(json, 'id'),
      name: Json.string(json, 'name'),
      status: Json.string(json, 'status'),
      generatedAt: Json.utc(json, 'generatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'status': status,
    'generatedAt': generatedAt.toUtc().toIso8601String(),
  };

  Report toEntity() {
    return Report(id: id, name: name, status: status, generatedAt: generatedAt);
  }
}
