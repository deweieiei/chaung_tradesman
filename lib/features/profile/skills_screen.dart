import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/api.dart';
import '../../data/services/api_client.dart';
import '../../widgets/common/app_button.dart';

class _SkillItem {
  final int    id;
  final String name;
  bool    selected;
  int     level; // 1-5
  String  priceType; // hourly / fixed / negotiable
  double  price;

  _SkillItem({
    required this.id, required this.name,
    this.selected = false, this.level = 3,
    this.priceType = 'negotiable', this.price = 0,
  });
}

class SkillsScreen extends StatefulWidget {
  const SkillsScreen({super.key});
  @override State<SkillsScreen> createState() => _SkillsScreenState();
}

class _SkillsScreenState extends State<SkillsScreen> {
  List<_SkillItem> _items   = [];
  bool _loading = true;
  bool _saving  = false;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      // Load all available skills and worker's current skills in parallel
      final results = await Future.wait([
        ApiClient.get(Api.skills),
        ApiClient.get(Api.workerSkills),
      ]);
      final allSkills = (results[0] as List?) ?? [];
      final mySkills  = (results[1] as List?) ?? [];

      final myMap = <int, Map<String, dynamic>>{};
      for (final s in mySkills) {
        myMap[s['skillId'] ?? s['id']] = s;
      }

      setState(() {
        _items = allSkills.map((s) {
          final id   = s['id'] as int;
          final mine = myMap[id];
          return _SkillItem(
            id:        id,
            name:      s['name'] ?? '',
            selected:  mine != null,
            level:     mine?['level'] ?? 3,
            priceType: mine?['priceType'] ?? 'negotiable',
            price:     (mine?['price'] as num?)?.toDouble() ?? 0,
          );
        }).toList();
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally { setState(() => _loading = false); }
  }

  Future<void> _save() async {
    final selected = _items.where((s) => s.selected).map((s) => {
      'skillId':   s.id,
      'level':     s.level,
      'priceType': s.priceType,
      'price':     s.price,
    }).toList();

    setState(() => _saving = true);
    try {
      await ApiClient.put(Api.workerSkills, data: selected);
      if (mounted) {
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
      appBar: AppBar(title: Text('btn_manage_skills'.tr())),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _items.length,
                  itemBuilder: (_, i) => _SkillTile(
                    item: _items[i],
                    onChanged: () => setState(() {}),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: AppButton(
                  label: 'btn_save'.tr(),
                  isLoading: _saving,
                  onPressed: _save,
                ),
              ),
            ]),
    );
  }
}

class _SkillTile extends StatelessWidget {
  final _SkillItem  item;
  final VoidCallback onChanged;
  const _SkillTile({required this.item, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Column(children: [
        CheckboxListTile(
          value: item.selected,
          activeColor: AppColors.primary,
          title: Text(item.name,
              style: const TextStyle(fontFamily: 'Sarabun',
                  fontSize: 15, fontWeight: FontWeight.w600)),
          onChanged: (v) {
            item.selected = v ?? false;
            onChanged();
          },
        ),
        if (item.selected) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Level slider
                Text('skill_level'.tr(namedArgs: {'n': '${item.level}'}),
                    style: const TextStyle(fontFamily: 'Sarabun', fontSize: 13,
                        color: AppColors.textSecondary)),
                Slider(
                  value: item.level.toDouble(),
                  min: 1, max: 5, divisions: 4,
                  activeColor: AppColors.primary,
                  label: '${item.level}',
                  onChanged: (v) {
                    item.level = v.round();
                    onChanged();
                  },
                ),
                const SizedBox(height: 8),
                // Price type
                Text('price_type_label'.tr(),
                    style: const TextStyle(fontFamily: 'Sarabun', fontSize: 13,
                        color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Row(children: [
                  for (final t in ['hourly', 'fixed', 'negotiable'])
                    Expanded(child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: ChoiceChip(
                        label: Text('price_$t'.tr(),
                            style: const TextStyle(
                                fontFamily: 'Sarabun', fontSize: 12)),
                        selected: item.priceType == t,
                        selectedColor: AppColors.primaryLight,
                        onSelected: (_) {
                          item.priceType = t;
                          onChanged();
                        },
                      ),
                    )),
                ]),
                if (item.priceType != 'negotiable') ...[
                  const SizedBox(height: 8),
                  TextField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'price_amount_label'.tr(),
                      labelStyle: const TextStyle(fontFamily: 'Sarabun',
                          fontSize: 13, color: AppColors.textSecondary),
                      prefixText: '฿ ',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8)),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                    ),
                    style: const TextStyle(fontFamily: 'Sarabun', fontSize: 14),
                    onChanged: (v) => item.price = double.tryParse(v) ?? 0,
                    controller: TextEditingController(
                        text: item.price > 0 ? '${item.price.toStringAsFixed(0)}' : ''),
                  ),
                ],
              ],
            ),
          ),
        ],
      ]),
    );
  }
}
