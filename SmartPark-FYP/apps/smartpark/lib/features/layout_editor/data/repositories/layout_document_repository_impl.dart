import 'package:smartpark/features/layout_editor/data/datasources/layout_document_local_datasource.dart';
import 'package:smartpark/features/layout_editor/data/datasources/layout_document_remote_datasource.dart';
import 'package:smartpark/features/layout_editor/domain/entities/layout_document.dart';
import 'package:smartpark/features/layout_editor/domain/repositories/layout_document_repository.dart';

class LayoutDocumentRepositoryImpl implements LayoutDocumentRepository {
  const LayoutDocumentRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final LayoutDocumentRemoteDataSource remote;
  final LayoutDocumentLocalDataSource local;

  @override
  Future<LayoutDocument> getLayoutDocument(String facilityId) {
    throw UnimplementedError(
      'LayoutDocumentRepository.getLayoutDocument is not implemented in Phase 1.',
    );
  }
}
