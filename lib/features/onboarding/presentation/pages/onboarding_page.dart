import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../design_system/foundations/app_spacing.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../../../design_system/widgets/app_text_field.dart';
import '../../../../routing/app_routes.dart';
import '../../domain/onboarding_models.dart';
import '../controllers/onboarding_controller.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _pageController = PageController();
  final _storeNameController = TextEditingController();
  final _openingCashController = TextEditingController();
  final _productNameController = TextEditingController();
  final _productPriceController = TextEditingController();
  String _businessType = 'supermarket';
  int _step = 0;
  final _products = <OnboardingProductDraft>[];

  @override
  void dispose() {
    _pageController.dispose();
    _storeNameController.dispose();
    _openingCashController.dispose();
    _productNameController.dispose();
    _productPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    ref.listen(onboardingControllerProvider, (previous, next) {
      final storeId = next.when(
        data: (value) => value,
        error: (_, _) => null,
        loading: () => null,
      );
      if (storeId != null) {
        context.go(AppRoute.dashboard.path);
      }
    });

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'إعداد المتجر',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    LinearProgressIndicator(value: (_step + 1) / 4),
                    const SizedBox(height: AppSpacing.lg),
                    Expanded(
                      child: PageView(
                        controller: _pageController,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _StoreStep(controller: _storeNameController),
                          _BusinessStep(
                            value: _businessType,
                            onChanged: (value) =>
                                setState(() => _businessType = value),
                          ),
                          _TreasuryStep(controller: _openingCashController),
                          _ProductsStep(
                            nameController: _productNameController,
                            priceController: _productPriceController,
                            products: _products,
                            onAdd: _addProduct,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        if (_step > 0)
                          AppButton(
                            label: 'السابق',
                            variant: AppButtonVariant.secondary,
                            onPressed: _previous,
                          ),
                        const Spacer(),
                        AppButton(
                          label: _step == 3 ? 'إنهاء الإعداد' : 'التالي',
                          isLoading: state.isLoading,
                          onPressed: _step == 3 ? _complete : _next,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _next() {
    setState(() => _step = (_step + 1).clamp(0, 3));
    _pageController.animateToPage(
      _step,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  void _previous() {
    setState(() => _step = (_step - 1).clamp(0, 3));
    _pageController.animateToPage(
      _step,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  void _addProduct() {
    final name = _productNameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    setState(() {
      _products.add(
        OnboardingProductDraft(
          name: name,
          salePriceMinor: _parseMoney(_productPriceController.text),
          costPriceMinor: 0,
          quantityOnHand: 0,
        ),
      );
      _productNameController.clear();
      _productPriceController.clear();
    });
  }

  Future<void> _complete() async {
    final name = _storeNameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    await ref
        .read(onboardingControllerProvider.notifier)
        .complete(
          StoreOnboardingRequest(
            storeName: name,
            businessType: _businessType,
            openingCashMinor: _parseMoney(_openingCashController.text),
            products: _products,
          ),
        );
  }

  int _parseMoney(String value) {
    return ((double.tryParse(value.trim().replaceAll(',', '.')) ?? 0) * 100)
        .round();
  }
}

class _StoreStep extends StatelessWidget {
  const _StoreStep({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('اسم المتجر', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: AppSpacing.md),
        AppTextField(label: 'مثال: ماركت النور', controller: controller),
      ],
    );
  }
}

class _BusinessStep extends StatelessWidget {
  const _BusinessStep({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final item in const ['supermarket', 'mini_market', 'grocery'])
          ChoiceChip(
            label: Text(_label(item)),
            selected: value == item,
            onSelected: (_) => onChanged(item),
          ),
      ],
    );
  }

  String _label(String item) {
    return switch (item) {
      'supermarket' => 'سوبر ماركت',
      'mini_market' => 'ميني ماركت',
      _ => 'بقالة',
    };
  }
}

class _TreasuryStep extends StatelessWidget {
  const _TreasuryStep({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      label: 'رصيد الصندوق الافتتاحي',
      controller: controller,
      keyboardType: TextInputType.number,
    );
  }
}

class _ProductsStep extends StatelessWidget {
  const _ProductsStep({
    required this.nameController,
    required this.priceController,
    required this.products,
    required this.onAdd,
  });

  final TextEditingController nameController;
  final TextEditingController priceController;
  final List<OnboardingProductDraft> products;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: AppTextField(
                label: 'منتج سريع',
                controller: nameController,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            SizedBox(
              width: 140,
              child: AppTextField(
                label: 'السعر',
                controller: priceController,
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppButton(label: 'إضافة', onPressed: onAdd),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Expanded(
          child: ListView(
            children: [
              for (final product in products)
                ListTile(
                  title: Text(product.name),
                  subtitle: Text('${product.salePriceMinor / 100}'),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
