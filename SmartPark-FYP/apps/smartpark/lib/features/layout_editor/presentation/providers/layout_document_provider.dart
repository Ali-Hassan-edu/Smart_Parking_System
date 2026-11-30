import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/layout_editor/data/datasources/layout_document_local_datasource.dart';
import 'package:smartpark/features/layout_editor/data/datasources/layout_document_remote_datasource.dart';
import 'package:smartpark/features/layout_editor/data/repositories/layout_document_repository_impl.dart';
import 'package:smartpark/features/layout_editor/domain/repositories/layout_document_repository.dart';
import 'package:smartpark/features/layout_editor/presentation/states/layout_document_state.dart';
import 'package:smartpark/features/layout_editor/domain/usecases/get_layout_document.dart';

final getLayoutDocumentProvider = Provider<GetLayoutDocument>((ref) {
  return GetLayoutDocument(ref.watch(layoutDocumentRepositoryProvider));
});

final layoutDocumentRepositoryProvider = Provider<LayoutDocumentRepository>((
  ref,
) {
  return LayoutDocumentRepositoryImpl(
    remote: LayoutDocumentRemoteDataSource(ref.watch(apiClientProvider)),
    local: const LayoutDocumentLocalDataSource(),
  );
});

class LayoutDocumentController extends Notifier<LayoutDocumentState> {
  @override
  LayoutDocumentState build() => const LayoutDocumentState.initial();

  void markUnavailable() {
    state = const LayoutDocumentState(
      errorMessage: 'layout_editor is not implemented in Phase 1.',
    );
  }
}

final layoutDocumentControllerProvider =
    NotifierProvider<LayoutDocumentController, LayoutDocumentState>(
      LayoutDocumentController.new,
    );
