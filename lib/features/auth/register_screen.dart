import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _firstCtrl    = TextEditingController();
  final _lastCtrl     = TextEditingController();
  final _emailCtrl    = TextEditingController();
  final _phoneCtrl    = TextEditingController();
  final _passCtrl     = TextEditingController();
  final _confirmCtrl  = TextEditingController();
  bool  _acceptTerms  = false;
  bool  _loading      = false;

  @override
  void dispose() {
    _firstCtrl.dispose(); _lastCtrl.dispose();
    _emailCtrl.dispose(); _phoneCtrl.dispose();
    _passCtrl.dispose();  _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('accept_terms_required'.tr()),
            backgroundColor: AppColors.error),
      );
      return;
    }
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    final ok = await context.read<AuthProvider>().register(
      firstName:       _firstCtrl.text.trim(),
      lastName:        _lastCtrl.text.trim(),
      email:           _emailCtrl.text.trim(),
      phone:           _phoneCtrl.text.trim(),
      password:        _passCtrl.text,
      passwordConfirm: _confirmCtrl.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);
    if (!ok) {
      final msg = context.read<AuthProvider>().errorMessage ?? 'register_error'.tr();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('register_title'.tr())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('register_title'.tr(), style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text('register_subtitle'.tr(),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: AppColors.textSecondary)),
              const SizedBox(height: 28),

              Row(children: [
                Expanded(child: AppTextField(label: 'field_firstname'.tr(), controller: _firstCtrl,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'field_firstname'.tr() : null)),
                const SizedBox(width: 12),
                Expanded(child: AppTextField(label: 'field_lastname'.tr(), controller: _lastCtrl,
                    validator: (v) => (v == null || v.trim().isEmpty) ? 'field_lastname'.tr() : null)),
              ]),
              const SizedBox(height: 16),
              AppTextField(label: 'field_email'.tr(), hint: 'hint_email'.tr(),
                  controller: _emailCtrl, keyboardType: TextInputType.emailAddress,
                  prefixIcon: const Icon(Icons.email_outlined),
                  validator: (v) => (v == null || !v.contains('@')) ? 'field_email'.tr() : null),
              const SizedBox(height: 16),
              AppTextField(label: 'field_phone'.tr(), hint: 'hint_phone'.tr(),
                  controller: _phoneCtrl, keyboardType: TextInputType.phone,
                  prefixIcon: const Icon(Icons.phone_outlined),
                  validator: (v) => (v == null || v.trim().length < 9) ? 'field_phone'.tr() : null),
              const SizedBox(height: 16),
              AppTextField(label: 'field_password'.tr(), controller: _passCtrl,
                  obscureText: true, prefixIcon: const Icon(Icons.lock_outline),
                  validator: (v) => (v == null || v.length < 8) ? 'password_too_short'.tr() : null),
              const SizedBox(height: 16),
              AppTextField(label: 'field_confirm_password'.tr(), controller: _confirmCtrl,
                  obscureText: true, prefixIcon: const Icon(Icons.lock_outline),
                  validator: (v) => v != _passCtrl.text ? 'passwords_not_match'.tr() : null),
              const SizedBox(height: 20),

              Row(children: [
                Checkbox(
                  value: _acceptTerms,
                  onChanged: (v) => setState(() => _acceptTerms = v ?? false),
                  activeColor: AppColors.primary,
                ),
                Expanded(
                  child: Text.rich(TextSpan(children: [
                    TextSpan(text: 'accept_terms_prefix'.tr()),
                    TextSpan(text: ' ${'terms_link'.tr()} ',
                        style: const TextStyle(color: AppColors.primary,
                            fontWeight: FontWeight.w600)),
                    TextSpan(text: 'accept_terms_suffix'.tr()),
                  ]), style: const TextStyle(fontFamily: 'Sarabun', fontSize: 13)),
                ),
              ]),
              const SizedBox(height: 24),

              AppButton(label: 'btn_register'.tr(), isLoading: _loading, onPressed: _submit),
              const SizedBox(height: 16),
              Center(
                child: TextButton(
                  onPressed: () => context.go('/login'),
                  child: Text('already_have_account'.tr(),
                      style: const TextStyle(fontFamily: 'Sarabun', fontSize: 14)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
