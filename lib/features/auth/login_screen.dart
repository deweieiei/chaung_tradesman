import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey    = GlobalKey<FormState>();
  final _identCtrl  = TextEditingController();
  final _passCtrl   = TextEditingController();
  bool  _loading    = false;

  @override
  void dispose() {
    _identCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final ok = await context.read<AuthProvider>().login(
      identifier: _identCtrl.text.trim(),
      password:   _passCtrl.text,
    );

    if (mounted) {
      setState(() => _loading = false);
      if (!ok) {
        final msg = context.read<AuthProvider>().errorMessage ?? 'login_error'.tr();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(msg), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 24),

                // Logo / Brand
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 72, height: 72,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(Icons.handyman, color: Colors.white, size: 40),
                      ),
                      const SizedBox(height: 16),
                      Text('ChaungThai',
                          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          )),
                      const SizedBox(height: 4),
                      Text('app_tagline'.tr(),
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          )),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                Text('login_title'.tr(),
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text('login_subtitle'.tr(),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    )),

                const SizedBox(height: 28),

                // Email / Phone
                AppTextField(
                  label:       'field_email_or_phone'.tr(),
                  hint:        'hint_email_or_phone'.tr(),
                  controller:  _identCtrl,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon:  const Icon(Icons.person_outline),
                  textInputAction: TextInputAction.next,
                ),

                const SizedBox(height: 16),

                // Password
                AppTextField(
                  label:          'field_password'.tr(),
                  controller:     _passCtrl,
                  obscureText:    true,
                  prefixIcon:     const Icon(Icons.lock_outline),
                  textInputAction: TextInputAction.done,
                  onEditingComplete: _submit,
                ),

                const SizedBox(height: 8),

                // Forgot password
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.push('/forgot-password'),
                    child: Text('forgot_password'.tr()),
                  ),
                ),

                const SizedBox(height: 16),

                AppButton(
                  label:     'btn_login'.tr(),
                  onPressed: _submit,
                  isLoading: _loading,
                ),

                const SizedBox(height: 24),

                // Divider
                Row(children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text('or'.tr(),
                        style: Theme.of(context).textTheme.bodySmall),
                  ),
                  const Expanded(child: Divider()),
                ]),

                const SizedBox(height: 24),

                // Register
                AppButton(
                  label:    'btn_register'.tr(),
                  outlined: true,
                  onPressed: () => context.push('/register'),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
