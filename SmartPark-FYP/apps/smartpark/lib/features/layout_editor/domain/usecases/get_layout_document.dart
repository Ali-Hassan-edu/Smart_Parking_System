import 'package:smartpark/features/layout_editor/domain/entities/layout_document.dart';
import 'package:smartpark/features/layout_editor/domain/repositories/layout_document_repository.dart';

class GetLayoutDocument {
  const GetLayoutDocument(this.repository);

  final LayoutDocumentRepository repository;

  Future<LayoutDocument> call(String facilityId) {
    throw UnimplementedError(
      'GetLayoutDocument.call is not implemented in Phase 1.',
    );
  }
}
