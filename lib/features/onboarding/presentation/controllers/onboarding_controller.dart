import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../services/supabase/supabase_service.dart';
import '../../../stores/providers/store_context_providers.dart';
import '../../data/onboarding_repository.dart';
import '../../domain/onboarding_models.dart';

final onboardingRepositoryProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepository(ref.watch(supabaseServiceProvider)),
);

final onboardingControllerProvider =
    NotifierProvider<OnboardingController, AsyncValue<String?>>(
      OnboardingController.new,
    );

final class OnboardingController extends Notifier<AsyncValue<String?>> {
  @override
  AsyncValue<String?> build() => const AsyncData(null);

  Future<void> complete(StoreOnboardingRequest request) async {
    state = const AsyncLoading();
    final result = await ref
        .read(onboardingRepositoryProvider)
        .complete(request);
    state = result.when(
      success: (storeId) {
        ref.invalidate(availableStoresProvider);
        ref.read(selectedStoreIdProvider.notifier).select(storeId);
        return AsyncData(storeId);
      },
      failure: (failure) => AsyncError(failure, StackTrace.current),
    );
  }
}
