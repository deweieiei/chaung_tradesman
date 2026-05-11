import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/api_client.dart';
import '../../widgets/common/app_button.dart';

/// ใช้ได้ทั้ง:
///   purpose = 'reset_password'  → verify OTP แล้วไปหน้าตั้งรหัสใหม่
///   purpose = 'verify_email'    → verify แล้วกลับ
///   purpose = 'verify_phone'    → verify แล้วกลับ

class OtpScreen extends StatefulWidget {
  final String purpose;
  final String identifier;

  const OtpScreen({
    super.key,
    required this.purpose,
    required this.identifier,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _controllers = List.generate(6, (_) => TextEditingController());
  final _focusNodes  = List.generate(6, (_) => FocusNode());

  bool  _verifying  = false;
  bool  _resending  = false;
  int   _resendSec  = 60;
  Timer? _timer;

  // สำหรับ reset_password: เก็บ OTP ไว้แล้วไปหน้าใส่รหัสใหม่
  String get _otpCode => _controllers.map((c) => c.text).join();

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _controllers) c.dispose();
    for (final f in _focusNodes) f.dispose();
    super.dispose();
  }

  void _startResendTimer() {
    _resendSec = 60;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendSec <= 0) {
        t.cancel();
      } else {
        setState(() => _resendSec--);
      }
    });
  }

  void _onDigitChanged(int index, String value) {
    if (value.length == 1 && index < 5) {
      _focusNodes[index + 1].requestFocus();
    }
    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }
    // auto-verify when all 6 digits entered
    if (_otpCode.length == 6) _verify();
  }

  Future<void> _verify() async {
    if (_otpCode.length != 6 || _verifying) return;
    setState(() => _verifying = true);

    try {
      switch (widget.purpose) {
        case 'reset_password':
          // ไม่ verify ที่นี่ — ส่ง code ไปหน้า reset_password แทน
          if (!mounted) return;
          context.push('/reset-password', extra: {
            'identifier': widget.identifier,
            'code':       _otpCode,
          });
          return;
        case 'verify_email':
          await AuthService.verifyOtp(
            identifier: widget.identifier,
            code: _otpCode,
            purpose: 'verify_email',
          );
          break;
        case 'verify_phone':
          await AuthService.verifyOtp(
            identifier: widget.identifier,
            code: _otpCode,
            purpose: 'verify_phone',
          );
          break;
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('otp_verified'.tr()),
          backgroundColor: AppColors.success,
        ),
      );
      context.pop(true); // return true = success
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
      );
      // clear digits
      for (final c in _controllers) c.clear();
      _focusNodes[0].requestFocus();
    } finally {
      if (mounted) setState(() => _verifying = false);
    }
  }

  Future<void> _resend() async {
    if (_resendSec > 0 || _resending) return;
    setState(() => _resending = true);
    try {
      switch (widget.purpose) {
        case 'verify_email':
          await AuthService.resendOtp(
            identifier: widget.identifier,
            purpose: 'verify_email',
          );
          break;
        case 'verify_phone':
          await AuthService.resendOtp(
            identifier: widget.identifier,
            purpose: 'verify_phone',
          );
          break;
        case 'reset_password':
          await AuthService.forgotPassword(identifier: widget.identifier);
          break;
      }
      _startResendTimer();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('otp_resent'.tr()),
          backgroundColor: AppColors.success,
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _resending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final maskedTarget = widget.identifier.contains('@')
        ? _maskEmail(widget.identifier)
        : _maskPhone(widget.identifier);

    return Scaffold(
      appBar: AppBar(title: Text('otp_title'.tr())),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: AppColors.infoLight,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(Icons.sms_outlined, color: AppColors.info, size: 32),
            ),
            const SizedBox(height: 24),
            Text('otp_title'.tr(),
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            RichText(
              text: TextSpan(
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary, height: 1.5,
                ),
                children: [
                  TextSpan(text: 'otp_sent_to'.tr()),
                  TextSpan(
                    text: ' $maskedTarget',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 36),

            // OTP boxes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(6, (i) => _OtpBox(
                controller: _controllers[i],
                focusNode:  _focusNodes[i],
                onChanged:  (v) => _onDigitChanged(i, v),
                autofocus:  i == 0,
              )),
            ),

            const SizedBox(height: 32),

            AppButton(
              label:     'btn_confirm'.tr(),
              isLoading: _verifying,
              onPressed: _otpCode.length == 6 ? _verify : null,
            ),

            const SizedBox(height: 20),

            // Resend
            Center(
              child: _resendSec > 0
                  ? Text(
                      'otp_resend_wait'.tr(namedArgs: {'sec': '$_resendSec'}),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    )
                  : TextButton(
                      onPressed: _resending ? null : _resend,
                      child: _resending
                          ? const SizedBox(
                              width: 18, height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2))
                          : Text('otp_resend'.tr()),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _maskEmail(String email) {
    final parts = email.split('@');
    if (parts.length != 2) return email;
    return '${parts[0].substring(0, 2)}***@${parts[1]}';
  }

  String _maskPhone(String phone) {
    if (phone.length < 5) return phone;
    return '${phone.substring(0, 3)}***${phone.substring(phone.length - 2)}';
  }
}

class _OtpBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode             focusNode;
  final ValueChanged<String>  onChanged;
  final bool                  autofocus;

  const _OtpBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    this.autofocus = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 46, height: 54,
      child: TextField(
        controller:     controller,
        focusNode:      focusNode,
        autofocus:      autofocus,
        textAlign:      TextAlign.center,
        maxLength:      1,
        keyboardType:   TextInputType.number,
        inputFormatters:[FilteringTextInputFormatter.digitsOnly],
        onChanged:      onChanged,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          counterText: '',
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.primary, width: 2),
          ),
        ),
      ),
    );
  }
}
