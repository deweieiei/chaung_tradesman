import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/api_client.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

class ResetPasswordScreen extends StatefulWidget {
  final String identifier;
  final String code;

  const ResetPasswordScreen({
    super.key,
    required this.identifier,
    required this.code,
  });

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _passCtrl    = TextEditingController();
  final _confirmCtrl = TextEditingController();
  bool  _loading     = false;

  @override
  void dispose() {
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final pass    = _passCtrl.text;
    final confirm = _confirmCtrl.text;

    if (pass.length < 8) {
      _showError('password_too_short'.tr());
      return;
    }
    if (pass != confirm) {
      _showError('passwords_not_match'.tr());
      return;
    }

    setState(() => _loading = true);
    try {
      await AuthService.resetPassword(
        identifier:  widget.identifier,
        code:        widget.code,
        newPassword: pass,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('reset_success'.tr()),
          backgroundColor: AppColors.success,
        ),
      );
      // ล้าง stack ทั้งหมด → ไปหน้า login
      context.go('/login');
    } on ApiException catch (e) {
      if (mounted) _showError(e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('reset_title'.tr())),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: AppColors.successLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.lock_open_outlined, color: AppColors.success, size: 32),
            ),
            const SizedBox(height: 24),
            Text('reset_title'.tr(),
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('reset_desc'.tr(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary, height: 1.5,
                )),
            const SizedBox(height: 32),

            AppTextField(
              label:       'field_new_password'.tr(),
              controller:  _passCtrl,
              obscureText: true,
              prefixIcon:  const Icon(Icons.lock_outline),
              textInputAction: TextInputAction.next,
            ),

            const SizedBox(height: 16),

            AppTextField(
              label:       'field_confirm_password'.tr(),
              controller:  _confirmCtrl,
              obscureText: true,
              prefixIcon:  const Icon(Icons.lock_outline),
              textInputAction: TextInputAction.done,
              onEditingComplete: _submit,
            ),

            const SizedBox(height: 28),

            AppButton(
              label:     'btn_confirm'.tr(),
              isLoading: _loading,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
