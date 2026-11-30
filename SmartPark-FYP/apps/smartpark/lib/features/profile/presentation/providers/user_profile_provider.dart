import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/profile/data/datasources/user_profile_local_datasource.dart';
import 'package:smartpark/features/profile/data/datasources/user_profile_remote_datasource.dart';
import 'package:smartpark/features/profile/data/repositories/user_profile_repository_impl.dart';
import 'package:smartpark/features/profile/domain/repositories/user_profile_repository.dart';
import 'package:smartpark/features/profile/presentation/states/user_profile_state.dart';
import 'package:smartpark/features/profile/domain/usecases/get_profile.dart';
import 'package:smartpark/features/profile/domain/usecases/update_profile.dart';

final getProfileProvider = Provider<GetProfile>((ref) {
  return GetProfile(ref.watch(userProfileRepositoryProvider));
});

final updateProfileProvider = Provider<UpdateProfile>((ref) {
  return UpdateProfile(ref.watch(userProfileRepositoryProvider));
});

final userProfileRepositoryProvider = Provider<UserProfileRepository>((ref) {
  return UserProfileRepositoryImpl(
    remote: UserProfileRemoteDataSource(ref.watch(apiClientProvider)),
    local: const UserProfileLocalDataSource(),
  );
});

class UserProfileController extends Notifier<UserProfileState> {
  @override
  UserProfileState build() => const UserProfileState.initial();

  void markUnavailable() {
    state = const UserProfileState(
      errorMessage: 'profile is not implemented in Phase 1.',
    );
  }
}

final userProfileControllerProvider =
    NotifierProvider<UserProfileController, UserProfileState>(
      UserProfileController.new,
    );
