import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/api.dart';
import '../../data/models/job.dart';
import '../../data/services/api_client.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/common/app_button.dart';

class JobDetailScreen extends StatefulWidget {
  final int jobId;
  const JobDetailScreen({super.key, required this.jobId});
  @override State<JobDetailScreen> createState() => _JobDetailScreenState();
}

class _JobDetailScreenState extends State<JobDetailScreen> {
  Job?  _job;
  bool  _loading = true;
  bool  _acting  = false;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; });
    try {
      final data = await ApiClient.get(Api.jobDetail(widget.jobId));
      setState(() => _job = Job.fromJson(data));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally { setState(() => _loading = false); }
  }

  Future<void> _showApplySheet() async {
    final user = context.read<AuthProvider>().user;
    final balance = user?.workerProfile?.ticketsBalance ?? 0;
    final level   = _job!.jobLevel;

    if (balance < level) {
      // ตั๋วไม่พอ → ไปซื้อ
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('tickets_not_enough'.tr(namedArgs: {'n': '$level'})),
            backgroundColor: AppColors.warning,
            action: SnackBarAction(
              label: 'btn_buy_tickets'.tr(),
              onPressed: () => context.push('/tickets/packages'),
            )));
      return;
    }

    final priceCtrl = TextEditingController();
    final msgCtrl   = TextEditingController();

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 24, right: 24, top: 24,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('apply_title'.tr(),
              style: const TextStyle(fontFamily: 'Sarabun', fontSize: 18,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.warningLight,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              'apply_ticket_cost'.tr(namedArgs: {'n': '$level', 'b': '$balance'}),
              style: const TextStyle(fontFamily: 'Sarabun', fontSize: 13,
                  color: AppColors.warning),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: priceCtrl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'field_proposed_price'.tr(),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              prefixText: '฿ ',
            ),
            style: const TextStyle(fontFamily: 'Sarabun'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: msgCtrl,
            maxLines: 3,
            maxLength: 500,
            decoration: InputDecoration(
              labelText: 'field_apply_message'.tr(),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            style: const TextStyle(fontFamily: 'Sarabun'),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await _applyJob(
                  double.tryParse(priceCtrl.text) ?? 0,
                  msgCtrl.text.trim(),
                );
              },
              child: Text('btn_apply'.tr(),
                  style: const TextStyle(fontFamily: 'Sarabun')),
            ),
          ),
        ]),
      ),
    );
  }

  Future<void> _applyJob(double price, String message) async {
    setState(() => _acting = true);
    try {
      await ApiClient.post(Api.applyJob(widget.jobId), data: {
        'proposedPrice': price,
        if (message.isNotEmpty) 'message': message,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('apply_success'.tr()),
              backgroundColor: AppColors.success));
        context.read<AuthProvider>().refreshUser();
        _load();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally { setState(() => _acting = false); }
  }

  Future<void> _withdrawApplication() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('withdraw_title'.tr()),
        content: Text('withdraw_body'.tr()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: Text('btn_cancel'.tr())),
          TextButton(onPressed: () => Navigator.pop(context, true),
              child: Text('btn_confirm'.tr(),
                  style: const TextStyle(color: AppColors.error))),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _acting = true);
    try {
      await ApiClient.delete(Api.applyJob(widget.jobId));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('withdraw_success'.tr()),
              backgroundColor: AppColors.success));
        context.read<AuthProvider>().refreshUser();
        _load();
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally { setState(() => _acting = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_job?.title ?? 'loading'.tr())),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _job == null
              ? Center(child: Text('no_data'.tr()))
              : _buildBody(),
    );
  }

  Widget _buildBody() {
    final job = _job!;
    final app = job.myApplication;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('Lv.${job.jobLevel}',
                style: const TextStyle(fontFamily: 'Sarabun', fontSize: 12,
                    color: AppColors.primary, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(job.title,
              style: const TextStyle(fontFamily: 'Sarabun', fontSize: 18,
                  fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 16),

        // Info chips
        Wrap(spacing: 12, runSpacing: 8, children: [
          _Chip(icon: Icons.location_on_outlined, label: job.provinceName),
          _Chip(icon: Icons.attach_money,
              label: job.budgetType == 'open'
                  ? 'budget_open'.tr()
                  : '฿${job.budgetAmount?.toStringAsFixed(0)}'),
          _Chip(icon: Icons.confirmation_number_outlined,
              label: 'ticket_cost'.tr(namedArgs: {'n': '${job.jobLevel}'})),
          _Chip(icon: Icons.people_outline,
              label: 'applications_count'.tr(namedArgs: {'n': '${job.applicationCount}'})),
        ]),
        const SizedBox(height: 20),

        // Description
        Text('field_description'.tr(),
            style: const TextStyle(fontFamily: 'Sarabun', fontSize: 14,
                fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
        const SizedBox(height: 6),
        Text(job.description,
            style: const TextStyle(fontFamily: 'Sarabun', fontSize: 14,
                height: 1.5)),

        if (job.skills.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('field_select_skills'.tr(),
              style: const TextStyle(fontFamily: 'Sarabun', fontSize: 14,
                  fontWeight: FontWeight.w600, color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 6,
            children: job.skills.map((s) => Chip(
              label: Text(s, style: const TextStyle(fontFamily: 'Sarabun', fontSize: 12)),
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            )).toList(),
          ),
        ],

        const SizedBox(height: 32),

        // Action button
        if (app == null)
          AppButton(label: 'btn_apply'.tr(), isLoading: _acting, onPressed: _showApplySheet)
        else if (app.status == 'pending')
          Column(children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.warningLight,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text('apply_pending'.tr(
                  namedArgs: {'price': app.proposedPrice.toStringAsFixed(0)}),
                  style: const TextStyle(fontFamily: 'Sarabun', fontSize: 14,
                      color: AppColors.warning),
                  textAlign: TextAlign.center),
            ),
            const SizedBox(height: 12),
            AppButton(label: 'btn_withdraw'.tr(), isLoading: _acting,
                outlined: true, onPressed: _withdrawApplication),
          ])
        else if (app.status == 'accepted')
          Container(
            width: double.infinity, padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.successLight, borderRadius: BorderRadius.circular(12)),
            child: Text('apply_accepted'.tr(),
                style: const TextStyle(fontFamily: 'Sarabun', fontSize: 15,
                    color: AppColors.success, fontWeight: FontWeight.w700),
                textAlign: TextAlign.center),
          )
        else
          Container(
            width: double.infinity, padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.errorLight, borderRadius: BorderRadius.circular(12)),
            child: Text('apply_rejected'.tr(),
                style: const TextStyle(fontFamily: 'Sarabun', fontSize: 15,
                    color: AppColors.error),
                textAlign: TextAlign.center),
          ),
      ]),
    );
  }
}

class _Chip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Chip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 16, color: AppColors.textSecondary),
    const SizedBox(width: 4),
    Text(label, style: const TextStyle(fontFamily: 'Sarabun', fontSize: 13,
        color: AppColors.textSecondary)),
  ]);
}
