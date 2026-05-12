import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../design_system/foundations/app_spacing.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../../../design_system/widgets/app_text_field.dart';
import '../controllers/auth_form_controller.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(authModeProvider);
    final formState = ref.watch(authFormControllerProvider);
    final error = ref.read(authFormControllerProvider.notifier).errorMessage();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: AppCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Dukkan AI',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _subtitle(mode),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (mode == AuthMode.signup) ...[
                      AppTextField(label: 'الاسم', controller: _nameController),
                      const SizedBox(height: AppSpacing.md),
                    ],
                    AppTextField(
                      label: 'البريد الإلكتروني',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    if (mode != AuthMode.forgotPassword) ...[
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: 'كلمة المرور',
                        controller: _passwordController,
                        obscureText: true,
                      ),
                    ],
                    if (error != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        error,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    AppButton(
                      label: _primaryLabel(mode),
                      isLoading: formState.isLoading,
                      onPressed: () => _submit(mode),
                      fullWidth: true,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSpacing.sm,
                      children: [
                        TextButton(
                          onPressed: () => ref
                              .read(authModeProvider.notifier)
                              .setMode(AuthMode.login),
                          child: const Text('دخول'),
                        ),
                        TextButton(
                          onPressed: () => ref
                              .read(authModeProvider.notifier)
                              .setMode(AuthMode.signup),
                          child: const Text('حساب جديد'),
                        ),
                        TextButton(
                          onPressed: () => ref
                              .read(authModeProvider.notifier)
                              .setMode(AuthMode.forgotPassword),
                          child: const Text('نسيت كلمة المرور'),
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

  Future<void> _submit(AuthMode mode) async {
    final controller = ref.read(authFormControllerProvider.notifier);
    switch (mode) {
      case AuthMode.login:
        await controller.login(
          email: _emailController.text,
          password: _passwordController.text,
        );
      case AuthMode.signup:
        await controller.signup(
          email: _emailController.text,
          password: _passwordController.text,
          fullName: _nameController.text,
        );
      case AuthMode.forgotPassword:
        await controller.resetPassword(_emailController.text);
    }
  }

  String _subtitle(AuthMode mode) {
    return switch (mode) {
      AuthMode.login => 'سجل دخولك لإدارة المتجر.',
      AuthMode.signup => 'أنشئ حسابا جديدا وابدأ الإعداد.',
      AuthMode.forgotPassword => 'سنرسل رابط استعادة كلمة المرور.',
    };
  }

  String _primaryLabel(AuthMode mode) {
    return switch (mode) {
      AuthMode.login => 'تسجيل الدخول',
      AuthMode.signup => 'إنشاء الحساب',
      AuthMode.forgotPassword => 'إرسال الرابط',
    };
  }
}
