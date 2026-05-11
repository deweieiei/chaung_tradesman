import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/api.dart';
import '../../data/models/ticket.dart';
import '../../data/services/api_client.dart';
import '../../widgets/common/app_button.dart';

class PackagesScreen extends StatefulWidget {
  const PackagesScreen({super.key});
  @override State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  List<TicketPackage> _packages = [];
  bool _loading  = true;
  int? _buying;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ApiClient.get(Api.ticketPackages);
      final list = (data as List?) ?? [];
      setState(() => _packages = list.map((p) => TicketPackage.fromJson(p)).toList());
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally { setState(() => _loading = false); }
  }

  Future<void> _buy(TicketPackage pkg) async {
    // เลือกวิธีชำระ
    final methods = ['promptpay', 'credit_card', 'bank_transfer', 'other'];
    String selected = 'promptpay';

    final confirmed = await showDialog<bool>(context: context,
      builder: (_) => StatefulBuilder(builder: (ctx, setS) => AlertDialog(
        title: Text('buy_tickets_title'.tr()),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${pkg.name} — ${pkg.ticketCount} ${'nav_tickets'.tr()}',
              style: const TextStyle(fontFamily: 'Sarabun',
                  fontSize: 16, fontWeight: FontWeight.w700)),
          Text('฿${pkg.price.toStringAsFixed(0)}',
              style: const TextStyle(fontFamily: 'Sarabun',
                  fontSize: 24, color: AppColors.primary)),
          const Divider(height: 24),
          Text('payment_method'.tr(),
              style: const TextStyle(fontFamily: 'Sarabun', fontSize: 13,
                  color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          ...methods.map((m) => RadioListTile<String>(
            title: Text(m, style: const TextStyle(fontFamily: 'Sarabun', fontSize: 14)),
            value: m, groupValue: selected, activeColor: AppColors.primary,
            contentPadding: EdgeInsets.zero,
            onChanged: (v) => setS(() => selected = v!),
          )),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false),
              child: Text('btn_cancel'.tr())),
          TextButton(onPressed: () => Navigator.pop(ctx, true),
              child: Text('btn_confirm'.tr())),
        ],
      )),
    );
    if (confirmed != true) return;

    setState(() => _buying = pkg.id);
    try {
      await ApiClient.post(Api.ticketPurchase, data: {
        'packageId':     pkg.id,
        'paymentMethod': selected,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('buy_success'.tr(namedArgs: {'n': '${pkg.ticketCount}'})),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally { setState(() => _buying = null); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('ticket_packages'.tr())),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _packages.length,
              itemBuilder: (_, i) {
                final pkg = _packages[i];
                final perTicket = pkg.ticketCount > 0
                    ? (pkg.price / pkg.ticketCount).toStringAsFixed(1)
                    : '-';
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.confirmation_number,
                              color: AppColors.primary),
                          const SizedBox(width: 8),
                          Text(pkg.name,
                              style: const TextStyle(fontFamily: 'Sarabun',
                                  fontSize: 16, fontWeight: FontWeight.w700)),
                        ]),
                        const SizedBox(height: 8),
                        Text(pkg.description,
                            style: const TextStyle(fontFamily: 'Sarabun',
                                fontSize: 13, color: AppColors.textSecondary)),
                        const SizedBox(height: 12),
                        Row(children: [
                          Text('${pkg.ticketCount} ${'nav_tickets'.tr()}',
                              style: const TextStyle(fontFamily: 'Sarabun',
                                  fontSize: 22, fontWeight: FontWeight.w700,
                                  color: AppColors.primary)),
                          const Spacer(),
                          Column(crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('฿${pkg.price.toStringAsFixed(0)}',
                                  style: const TextStyle(fontFamily: 'Sarabun',
                                      fontSize: 20, fontWeight: FontWeight.w700)),
                              Text('฿$perTicket / ${'ticket_unit'.tr()}',
                                  style: const TextStyle(fontFamily: 'Sarabun',
                                      fontSize: 12, color: AppColors.textSecondary)),
                            ],
                          ),
                        ]),
                        const SizedBox(height: 4),
                        Text('validity_days'.tr(
                            namedArgs: {'n': '${pkg.validityDays}'}),
                            style: const TextStyle(fontFamily: 'Sarabun',
                                fontSize: 12, color: AppColors.textSecondary)),
                        const SizedBox(height: 16),
                        AppButton(
                          label: 'btn_buy_now'.tr(),
                          isLoading: _buying == pkg.id,
                          onPressed: () => _buy(pkg),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
