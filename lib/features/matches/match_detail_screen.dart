import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/api.dart';
import '../../data/models/match.dart';
import '../../data/services/api_client.dart';
import '../../widgets/common/app_button.dart';

class MatchDetailScreen extends StatefulWidget {
  final int matchId;
  const MatchDetailScreen({super.key, required this.matchId});
  @override State<MatchDetailScreen> createState() => _MatchDetailScreenState();
}

class _MatchDetailScreenState extends State<MatchDetailScreen> {
  WorkerMatch? _match;
  bool _loading = true;
  bool _acting  = false;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ApiClient.get(Api.matchDetail(widget.matchId));
      setState(() => _match = WorkerMatch.fromJson(data));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally { setState(() => _loading = false); }
  }

  Future<void> _startJob() async {
    final ok = await showDialog<bool>(context: context,
      builder: (_) => AlertDialog(
        title: Text('start_job_title'.tr()),
        content: Text('start_job_body'.tr()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text('btn_cancel'.tr())),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: Text('btn_confirm'.tr(),
                  style: const TextStyle(color: AppColors.success))),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _acting = true);
    try {
      await ApiClient.patch(Api.startMatch(widget.matchId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('start_job_success'.tr()),
              backgroundColor: AppColors.success));
        _load();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally { setState(() => _acting = false); }
  }

  Future<void> _cancelJob() async {
    final reasonCtrl = TextEditingController();
    final ok = await showDialog<bool>(context: context,
      builder: (_) => AlertDialog(
        title: Text('btn_cancel_job'.tr()),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('cancel_confirm_body'.tr()),
          const SizedBox(height: 12),
          TextField(controller: reasonCtrl, maxLines: 2,
            decoration: InputDecoration(hintText: 'cancel_reason_hint'.tr(),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
            style: const TextStyle(fontFamily: 'Sarabun'),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text('btn_cancel'.tr())),
          TextButton(onPressed: () {
            if (reasonCtrl.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('cancel_reason_required'.tr()),
                    backgroundColor: AppColors.error));
              return;
            }
            Navigator.pop(context, true);
          }, child: Text('btn_confirm'.tr(),
              style: const TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _acting = true);
    try {
      await ApiClient.patch(Api.cancelMatch(widget.matchId),
          data: {'reason': reasonCtrl.text.trim()});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('tab_cancelled'.tr()),
              backgroundColor: AppColors.error));
        _load();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally { setState(() => _acting = false); }
  }

  String _statusLabel(String s) => switch(s) {
    'matched'     => 'status_matched'.tr(),
    'in_progress' => 'tab_in_progress'.tr(),
    'completed'   => 'tab_completed'.tr(),
    'cancelled'   => 'tab_cancelled'.tr(),
    _             => s,
  };

  Color _statusColor(String s) => switch(s) {
    'matched'     => AppColors.info,
    'in_progress' => AppColors.warning,
    'completed'   => AppColors.success,
    'cancelled'   => AppColors.error,
    _             => AppColors.textSecondary,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_match?.jobTitle ?? 'loading'.tr())),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _match == null
              ? Center(child: Text('no_data'.tr()))
              : _buildBody(),
    );
  }

  Widget _buildBody() {
    final m = _match!;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Status badge
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _statusColor(m.status).withAlpha(30),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(_statusLabel(m.status),
                style: TextStyle(fontFamily: 'Sarabun', fontSize: 13,
                    color: _statusColor(m.status), fontWeight: FontWeight.w600)),
          ),
        ]),
        const SizedBox(height: 16),

        // Job title
        Text(m.jobTitle, style: const TextStyle(fontFamily: 'Sarabun',
            fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 20),

        // Details
        _DetailRow('field_agreed_price'.tr(),
            '฿${m.agreedPrice.toStringAsFixed(0)}'),
        _DetailRow('contractor_name'.tr(), m.contractorName),
        if (m.contractorPhone != null)
          _DetailRow('field_phone'.tr(), m.contractorPhone!),
        if (m.scheduledAt != null)
          _DetailRow('field_schedule'.tr(),
              DateTime.parse(m.scheduledAt!).toLocal().toString().substring(0, 16)),
        if (m.startedAt != null)
          _DetailRow('started_at'.tr(),
              DateTime.parse(m.startedAt!).toLocal().toString().substring(0, 16)),
        if (m.completedAt != null)
          _DetailRow('completed_at'.tr(),
              DateTime.parse(m.completedAt!).toLocal().toString().substring(0, 16)),
        if (m.cancelReason != null)
          _DetailRow('cancel_reason_hint'.tr(), m.cancelReason!),

        const SizedBox(height: 32),

        // Action buttons
        if (m.chatRoomId != null)
          AppButton(
            label: 'btn_start_chat'.tr(),
            icon: Icons.chat_bubble_outline,
            onPressed: () => context.push('/chat/${m.chatRoomId}',
                extra: {'otherName': m.contractorName}),
          ),
        const SizedBox(height: 12),

        if (m.status == 'matched')
          AppButton(label: 'btn_start_job'.tr(), isLoading: _acting,
              icon: Icons.play_arrow_outlined,
              backgroundColor: AppColors.success, onPressed: _startJob),

        if (m.status == 'matched' || m.status == 'in_progress') ...[
          const SizedBox(height: 12),
          AppButton(label: 'btn_cancel_job'.tr(), isLoading: _acting,
              outlined: true, onPressed: _cancelJob),
        ],
      ]),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label, value;
  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 140,
        child: Text(label, style: const TextStyle(fontFamily: 'Sarabun',
            fontSize: 13, color: AppColors.textSecondary))),
      Expanded(child: Text(value, style: const TextStyle(fontFamily: 'Sarabun',
          fontSize: 14, fontWeight: FontWeight.w500))),
    ]),
  );
}
