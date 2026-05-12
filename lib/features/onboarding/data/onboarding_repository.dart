import '../../../core/error/result.dart';
import '../../../services/supabase/supabase_exception_mapper.dart';
import '../../../services/supabase/supabase_service.dart';
import '../domain/onboarding_models.dart';

final class OnboardingRepository {
  const OnboardingRepository(this._supabase);

  final SupabaseService _supabase;

  Future<Result<String>> complete(StoreOnboardingRequest request) async {
    try {
      final storeId = await _supabase.requireClient().rpc<String>(
        'complete_store_onboarding',
        params: {
          'p_name': request.storeName,
          'p_business_type': request.businessType,
          'p_opening_cash_amount': request.openingCashMinor / 100,
          'p_products': [
            for (final product in request.products) product.toJson(),
          ],
        },
      );
      return Success(storeId);
    } on Object catch (error) {
      return Failure(
        SupabaseExceptionMapper.toFailure(
          error,
          fallbackMessage: 'تعذر إكمال إعداد المتجر.',
        ),
      );
    }
  }
}
