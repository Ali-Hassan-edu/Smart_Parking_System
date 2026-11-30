import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/guidance/data/datasources/guidance_instruction_local_datasource.dart';
import 'package:smartpark/features/guidance/data/datasources/guidance_instruction_remote_datasource.dart';
import 'package:smartpark/features/guidance/data/repositories/guidance_instruction_repository_impl.dart';
import 'package:smartpark/features/guidance/domain/repositories/guidance_instruction_repository.dart';
import 'package:smartpark/features/guidance/presentation/states/guidance_instruction_state.dart';
import 'package:smartpark/features/guidance/domain/usecases/get_guidance.dart';

final getGuidanceProvider = Provider<GetGuidance>((ref) {
  return GetGuidance(ref.watch(guidanceInstructionRepositoryProvider));
});

final guidanceInstructionRepositoryProvider =
    Provider<GuidanceInstructionRepository>((ref) {
      return GuidanceInstructionRepositoryImpl(
        remote: GuidanceInstructionRemoteDataSource(
          ref.watch(apiClientProvider),
        ),
        local: const GuidanceInstructionLocalDataSource(),
      );
    });

class GuidanceInstructionController extends Notifier<GuidanceInstructionState> {
  @override
  GuidanceInstructionState build() => const GuidanceInstructionState.initial();

  void markUnavailable() {
    state = const GuidanceInstructionState(
      errorMessage: 'guidance is not implemented in Phase 1.',
    );
  }
}

final guidanceInstructionControllerProvider =
    NotifierProvider<GuidanceInstructionController, GuidanceInstructionState>(
      GuidanceInstructionController.new,
    );
