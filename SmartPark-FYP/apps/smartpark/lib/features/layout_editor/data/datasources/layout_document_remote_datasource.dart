import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/layout_editor/data/models/layout_document_model.dart';

class LayoutDocumentRemoteDataSource {
  const LayoutDocumentRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<LayoutDocumentModel>> fetchAll() {
    throw UnimplementedError(
      'LayoutDocumentRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
