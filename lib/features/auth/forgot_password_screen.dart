import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/api_client.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _ctrl    = TextEditingController();
  bool  _loading = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final identifier = _ctrl.text.trim();
    if (identifier.isEmpty) return;

    setState(() => _loading = true);
    try {
      await AuthService.forgotPassword(identifier: identifier);

      if (!mounted) return;
      // Anti-enumeration: แสดง success เสมอ แล้วไปหน้า OTP
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('forgot_sent_hint'.tr()),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 3),
        ),
      );

      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return;

      context.push('/otp', extra: {
        'purpose':    'reset_password',
        'identifier': identifier,
      });
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('forgot_title'.tr())),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: AppColors.warningLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.lock_reset, color: AppColors.warning, size: 32),
            ),
            const SizedBox(height: 24),

            Text('forgot_title'.tr(),
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('forgot_desc'.tr(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary, height: 1.5,
                )),

            const SizedBox(height: 32),

            AppTextField(
              label:       'field_email_or_phone'.tr(),
              hint:        'hint_email_or_phone'.tr(),
              controller:  _ctrl,
              keyboardType: TextInputType.emailAddress,
              prefixIcon:  const Icon(Icons.alternate_email),
              textInputAction: TextInputAction.done,
              onEditingComplete: _submit,
            ),

            const SizedBox(height: 28),

            AppButton(
              label:     'btn_send_otp'.tr(),
              isLoading: _loading,
              onPressed: _submit,
              icon:      Icons.send_outlined,
            ),

            const SizedBox(height: 16),

            AppButton(
              label:    'btn_back'.tr(),
              outlined: true,
              onPressed: () => context.pop(),
            ),
          ],
        ),
      ),
    );
  }
}
