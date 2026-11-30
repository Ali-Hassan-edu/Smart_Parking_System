import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/support/data/datasources/support_request_local_datasource.dart';
import 'package:smartpark/features/support/data/datasources/support_request_remote_datasource.dart';
import 'package:smartpark/features/support/data/repositories/support_request_repository_impl.dart';
import 'package:smartpark/features/support/domain/repositories/support_request_repository.dart';
import 'package:smartpark/features/support/presentation/states/support_request_state.dart';
import 'package:smartpark/features/support/domain/usecases/submit_support_request.dart';

final submitSupportRequestProvider = Provider<SubmitSupportRequest>((ref) {
  return SubmitSupportRequest(ref.watch(supportRequestRepositoryProvider));
});

final supportRequestRepositoryProvider = Provider<SupportRequestRepository>((
  ref,
) {
  return SupportRequestRepositoryImpl(
    remote: SupportRequestRemoteDataSource(ref.watch(apiClientProvider)),
    local: const SupportRequestLocalDataSource(),
  );
});

class SupportRequestController extends Notifier<SupportRequestState> {
  @override
  SupportRequestState build() => const SupportRequestState.initial();

  void markUnavailable() {
    state = const SupportRequestState(
      errorMessage: 'support is not implemented in Phase 1.',
    );
  }
}

final supportRequestControllerProvider =
    NotifierProvider<SupportRequestController, SupportRequestState>(
      SupportRequestController.new,
    );
