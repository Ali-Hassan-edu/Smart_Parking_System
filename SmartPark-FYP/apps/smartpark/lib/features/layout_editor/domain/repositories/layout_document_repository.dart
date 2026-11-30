import 'package:smartpark/features/layout_editor/domain/entities/layout_document.dart';

abstract interface class LayoutDocumentRepository {
  Future<LayoutDocument> getLayoutDocument(String facilityId);
}
