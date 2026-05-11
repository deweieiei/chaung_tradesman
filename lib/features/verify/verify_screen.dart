import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:dio/dio.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/api.dart';
import '../../data/services/api_client.dart';
import '../../widgets/common/app_button.dart';

class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key});
  @override State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  // ข้อมูลสถานะปัจจุบัน
  bool    _isVerified     = false;
  String? _verifiedAt;
  String? _requestStatus; // pending / rejected / null
  String? _rejectReason;

  // ไฟล์ที่เลือก
  File? _frontImg;
  File? _backImg;
  File? _selfieImg;

  bool _loadingStatus = true;
  bool _submitting    = false;

  final _picker = ImagePicker();

  @override void initState() { super.initState(); _loadStatus(); }

  Future<void> _loadStatus() async {
    setState(() => _loadingStatus = true);
    try {
      final data = await ApiClient.get(Api.workerVerifyId);
      setState(() {
        _isVerified    = data['isVerified'] ?? false;
        _verifiedAt    = data['verifiedAt'];
        final req      = data['latestRequest'];
        _requestStatus = req?['status'];
        _rejectReason  = req?['rejectReason'];
      });
    } catch (_) {} finally { setState(() => _loadingStatus = false); }
  }

  Future<void> _pickImage(String slot) async {
    final src = await showDialog<ImageSource>(context: context,
      builder: (_) => SimpleDialog(
        title: Text('select_image_source'.tr()),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ImageSource.camera),
            child: Text('source_camera'.tr(),
                style: const TextStyle(fontFamily: 'Sarabun')),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
            child: Text('source_gallery'.tr(),
                style: const TextStyle(fontFamily: 'Sarabun')),
          ),
        ],
      ),
    );
    if (src == null) return;
    final picked = await _picker.pickImage(source: src, imageQuality: 80);
    if (picked == null) return;
    setState(() {
      if (slot == 'front')  _frontImg  = File(picked.path);
      if (slot == 'back')   _backImg   = File(picked.path);
      if (slot == 'selfie') _selfieImg = File(picked.path);
    });
  }

  Future<String?> _upload(File file) async {
    final form = FormData.fromMap({
      'image': await MultipartFile.fromFile(file.path,
          filename: file.path.split('/').last),
    });
    try {
      final data = await ApiClient.upload(
          '${Api.uploadImage}?purpose=verify_id', form);
      return data['url'] ?? data['imageUrl'];
    } catch (_) { return null; }
  }

  Future<void> _submit() async {
    if (_frontImg == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('verify_front_required'.tr()),
            backgroundColor: AppColors.error));
      return;
    }
    setState(() => _submitting = true);
    try {
      final frontUrl  = await _upload(_frontImg!);
      final backUrl   = _backImg  != null ? await _upload(_backImg!)  : null;
      final selfieUrl = _selfieImg != null ? await _upload(_selfieImg!): null;

      if (frontUrl == null) throw Exception('upload_failed'.tr());

      await ApiClient.post(Api.workerVerifyId, data: {
        'idCardFront': frontUrl,
        if (backUrl   != null) 'idCardBack': backUrl,
        if (selfieUrl != null) 'selfieUrl':  selfieUrl,
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('verify_submitted'.tr()),
              backgroundColor: AppColors.success));
        _loadStatus();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally { setState(() => _submitting = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('verify_title'.tr())),
      body: _loadingStatus
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: _isVerified
                  ? _buildVerified()
                  : _requestStatus == 'pending'
                      ? _buildPending()
                      : _buildForm(),
            ),
    );
  }

  Widget _buildVerified() => Column(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      const SizedBox(height: 40),
      Container(width: 80, height: 80,
        decoration: const BoxDecoration(color: AppColors.successLight, shape: BoxShape.circle),
        child: const Icon(Icons.verified, size: 48, color: AppColors.success)),
      const SizedBox(height: 20),
      Text('verify_approved_title'.tr(),
          style: const TextStyle(fontFamily: 'Sarabun', fontSize: 20,
              fontWeight: FontWeight.w700, color: AppColors.success)),
      const SizedBox(height: 8),
      if (_verifiedAt != null)
        Text('verify_date'.tr(namedArgs: {'date': _verifiedAt!.substring(0, 10)}),
            style: const TextStyle(fontFamily: 'Sarabun', fontSize: 14,
                color: AppColors.textSecondary)),
    ],
  );

  Widget _buildPending() => Column(
    children: [
      const SizedBox(height: 40),
      const Icon(Icons.hourglass_top, size: 64, color: AppColors.warning),
      const SizedBox(height: 20),
      Text('verify_pending_title'.tr(),
          style: const TextStyle(fontFamily: 'Sarabun', fontSize: 18,
              fontWeight: FontWeight.w700)),
      const SizedBox(height: 8),
      Text('verify_pending_body'.tr(),
          style: const TextStyle(fontFamily: 'Sarabun', fontSize: 14,
              color: AppColors.textSecondary), textAlign: TextAlign.center),
    ],
  );

  Widget _buildForm() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      if (_requestStatus == 'rejected') ...[
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.errorLight,
              borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('verify_rejected_title'.tr(),
                style: const TextStyle(fontFamily: 'Sarabun', fontWeight: FontWeight.w700,
                    color: AppColors.error)),
            if (_rejectReason != null) ...[
              const SizedBox(height: 4),
              Text(_rejectReason!, style: const TextStyle(fontFamily: 'Sarabun',
                  fontSize: 13, color: AppColors.error)),
            ],
          ]),
        ),
        const SizedBox(height: 20),
      ],

      Text('verify_desc'.tr(),
          style: const TextStyle(fontFamily: 'Sarabun', fontSize: 14,
              color: AppColors.textSecondary, height: 1.5)),
      const SizedBox(height: 24),

      _ImageSlot(label: 'verify_front'.tr(), file: _frontImg,
          required: true, onTap: () => _pickImage('front')),
      const SizedBox(height: 16),
      _ImageSlot(label: 'verify_back'.tr(), file: _backImg,
          required: false, onTap: () => _pickImage('back')),
      const SizedBox(height: 16),
      _ImageSlot(label: 'verify_selfie'.tr(), file: _selfieImg,
          required: false, onTap: () => _pickImage('selfie')),
      const SizedBox(height: 32),

      AppButton(label: 'btn_submit_verify'.tr(), isLoading: _submitting,
          onPressed: _submit),
    ],
  );
}

class _ImageSlot extends StatelessWidget {
  final String label;
  final File?  file;
  final bool   required;
  final VoidCallback onTap;

  const _ImageSlot({required this.label, required this.file,
    required this.required, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Text(label, style: const TextStyle(fontFamily: 'Sarabun',
            fontSize: 14, fontWeight: FontWeight.w600)),
        if (required)
          const Text(' *', style: TextStyle(color: AppColors.error)),
      ]),
      const SizedBox(height: 8),
      GestureDetector(
        onTap: onTap,
        child: Container(
          height: 160, width: double.infinity,
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
            image: file != null
                ? DecorationImage(image: FileImage(file!), fit: BoxFit.cover)
                : null,
          ),
          child: file == null
              ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.add_photo_alternate_outlined, size: 40,
                      color: AppColors.textSecondary),
                  const SizedBox(height: 8),
                  Text('tap_to_select'.tr(),
                      style: const TextStyle(fontFamily: 'Sarabun', fontSize: 13,
                          color: AppColors.textSecondary)),
                ])
              : const SizedBox.shrink(),
        ),
      ),
    ]);
  }
}
