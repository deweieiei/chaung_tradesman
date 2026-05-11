import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/api.dart';
import '../../data/services/api_client.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_text_field.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _firstCtrl = TextEditingController();
  final _lastCtrl  = TextEditingController();
  final _bioCtrl   = TextEditingController();

  File?   _avatarFile;
  String? _currentAvatarUrl;
  bool    _saving = false;
  final   _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _firstCtrl.text       = user?.firstName ?? '';
    _lastCtrl.text        = user?.lastName  ?? '';
    _bioCtrl.text         = user?.workerProfile?.bio ?? '';
    _currentAvatarUrl     = user?.workerProfile?.avatarUrl;
  }

  @override
  void dispose() {
    _firstCtrl.dispose(); _lastCtrl.dispose(); _bioCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickAvatar() async {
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
    if (picked != null) setState(() => _avatarFile = File(picked.path));
  }

  Future<String?> _uploadAvatar(File file) async {
    final form = FormData.fromMap({
      'image': await MultipartFile.fromFile(file.path,
          filename: file.path.split('/').last),
    });
    try {
      final data = await ApiClient.upload(
          '${Api.uploadImage}?purpose=avatar', form);
      return data['url'] ?? data['imageUrl'];
    } catch (_) { return null; }
  }

  Future<void> _save() async {
    if (_firstCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('field_first_name'.tr() + ' is required'),
            backgroundColor: AppColors.error));
      return;
    }
    setState(() => _saving = true);
    try {
      String? avatarUrl = _currentAvatarUrl;
      if (_avatarFile != null) {
        avatarUrl = await _uploadAvatar(_avatarFile!);
      }

      // Update basic user info
      await ApiClient.put(Api.me, data: {
        'firstName': _firstCtrl.text.trim(),
        'lastName':  _lastCtrl.text.trim(),
      });

      // Update worker profile (bio + avatar)
      await ApiClient.put(Api.workerProfile, data: {
        'bio': _bioCtrl.text.trim(),
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
      });

      if (mounted) {
        await context.read<AuthProvider>().refreshUser();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('save_success'.tr()),
              backgroundColor: AppColors.success));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally { setState(() => _saving = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('btn_edit_profile'.tr())),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          // Avatar picker
          Center(
            child: GestureDetector(
              onTap: _pickAvatar,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 56,
                    backgroundColor: AppColors.primaryLight,
                    backgroundImage: _avatarFile != null
                        ? FileImage(_avatarFile!)
                        : (_currentAvatarUrl != null
                            ? NetworkImage(_currentAvatarUrl!)
                            : null) as ImageProvider?,
                    child: (_avatarFile == null && _currentAvatarUrl == null)
                        ? Text(
                            (_firstCtrl.text.isNotEmpty
                                    ? _firstCtrl.text[0]
                                    : '?')
                                .toUpperCase(),
                            style: const TextStyle(
                                fontFamily: 'Sarabun',
                                fontSize: 32,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary))
                        : null,
                  ),
                  Positioned(
                    bottom: 0, right: 0,
                    child: Container(
                      width: 32, height: 32,
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt,
                          size: 18, color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text('tap_to_select'.tr(),
              style: const TextStyle(fontFamily: 'Sarabun', fontSize: 12,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 24),

          AppTextField(
            controller: _firstCtrl,
            label: 'field_first_name'.tr(),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),
          AppTextField(
            controller: _lastCtrl,
            label: 'field_last_name'.tr(),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 16),

          // Bio
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('bio_label'.tr(),
                style: const TextStyle(fontFamily: 'Sarabun', fontSize: 13,
                    color: AppColors.textSecondary, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _bioCtrl,
              maxLines: 4,
              maxLength: 300,
              decoration: InputDecoration(
                hintText: 'bio_hint'.tr(),
                hintStyle: const TextStyle(fontFamily: 'Sarabun',
                    color: AppColors.textSecondary),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: AppColors.border)),
                focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                        color: AppColors.primary, width: 2)),
                filled: true,
                fillColor: AppColors.surface,
              ),
              style: const TextStyle(fontFamily: 'Sarabun', fontSize: 14),
            ),
          ]),
          const SizedBox(height: 32),

          AppButton(
            label: 'btn_save'.tr(),
            isLoading: _saving,
            onPressed: _save,
          ),
          const SizedBox(height: 16),
        ]),
      ),
    );
  }
}
