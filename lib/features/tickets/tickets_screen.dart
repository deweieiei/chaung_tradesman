import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/api.dart';
import '../../data/models/ticket.dart';
import '../../data/services/api_client.dart';
import '../../widgets/common/app_button.dart';

class TicketsScreen extends StatefulWidget {
  const TicketsScreen({super.key});
  @override State<TicketsScreen> createState() => _TicketsScreenState();
}

class _TicketsScreenState extends State<TicketsScreen> {
  int                    _balance      = 0;
  bool                   _isVerified   = false;
  List<TicketTransaction> _transactions = [];
  bool _loading = true;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await ApiClient.get(Api.tickets);
      final list = (data['transactions'] ?? []) as List;
      setState(() {
        _balance    = data['balance'] ?? 0;
        _isVerified = data['isVerified'] ?? false;
        _transactions = list.map((t) => TicketTransaction.fromJson(t)).toList();
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally { setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('nav_tickets'.tr()),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _load),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(padding: const EdgeInsets.all(16), children: [
                // Balance card
                Card(
                  color: AppColors.primary,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(children: [
                      const Icon(Icons.confirmation_number, size: 48,
                          color: Colors.white),
                      const SizedBox(height: 12),
                      Text('$_balance',
                          style: const TextStyle(fontFamily: 'Sarabun',
                              fontSize: 48, fontWeight: FontWeight.w700,
                              color: Colors.white)),
                      Text('nav_tickets'.tr(),
                          style: const TextStyle(fontFamily: 'Sarabun',
                              fontSize: 16, color: Colors.white70)),
                      if (_isVerified) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withAlpha(50),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('✓ ${'verified_badge'.tr()}',
                              style: const TextStyle(fontFamily: 'Sarabun',
                                  fontSize: 13, color: Colors.white)),
                        ),
                      ],
                    ]),
                  ),
                ),
                const SizedBox(height: 16),

                // Buy button
                AppButton(
                  label: 'btn_buy_tickets'.tr(),
                  icon: Icons.add_circle_outline,
                  onPressed: () => context.push('/tickets/packages'),
                ),
                const SizedBox(height: 24),

                // Transaction history
                Text('ticket_history'.tr(),
                    style: const TextStyle(fontFamily: 'Sarabun',
                        fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),

                if (_transactions.isEmpty)
                  Center(child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text('no_data'.tr(),
                        style: const TextStyle(fontFamily: 'Sarabun',
                            color: AppColors.textSecondary)),
                  ))
                else
                  ..._transactions.map((t) => _TxRow(tx: t)),
              ]),
            ),
    );
  }
}

class _TxRow extends StatelessWidget {
  final TicketTransaction tx;
  const _TxRow({required this.tx});

  @override
  Widget build(BuildContext context) {
    final isAdd = tx.amount > 0;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: isAdd ? AppColors.successLight : AppColors.errorLight,
            shape: BoxShape.circle,
          ),
          child: Icon(
            isAdd ? Icons.add : Icons.remove,
            color: isAdd ? AppColors.success : AppColors.error,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(tx.note, style: const TextStyle(fontFamily: 'Sarabun', fontSize: 14),
                maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(tx.createdAt.substring(0, 10),
                style: const TextStyle(fontFamily: 'Sarabun', fontSize: 12,
                    color: AppColors.textSecondary)),
          ],
        )),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${isAdd ? '+' : ''}${tx.amount}',
              style: TextStyle(fontFamily: 'Sarabun', fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: isAdd ? AppColors.success : AppColors.error)),
          Text('${tx.balanceAfter}',
              style: const TextStyle(fontFamily: 'Sarabun', fontSize: 12,
                  color: AppColors.textSecondary)),
        ]),
      ]),
    );
  }
}
