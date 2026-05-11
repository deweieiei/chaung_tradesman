import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/api.dart';
import '../../data/services/api_client.dart';
import '../../widgets/common/app_button.dart';

class _Province {
  final int    id;
  final String name;
  bool expanded;
  List<_District> districts;

  _Province({required this.id, required this.name,
    this.expanded = false, this.districts = const []});
}

class _District {
  final int    id;
  final String name;
  bool selected;

  _District({required this.id, required this.name, this.selected = false});
}

class AreasScreen extends StatefulWidget {
  const AreasScreen({super.key});
  @override State<AreasScreen> createState() => _AreasScreenState();
}

class _AreasScreenState extends State<AreasScreen> {
  List<_Province> _provinces = [];
  bool _loading = true;
  bool _saving  = false;
  Set<int> _loadingProvinces = {};
  Set<int> _myDistrictIds   = {};

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final results = await Future.wait([
        ApiClient.get(Api.provinces),
        ApiClient.get(Api.workerAreas),
      ]);
      final provList   = (results[0] as List?) ?? [];
      final myAreaList = (results[1] as List?) ?? [];

      _myDistrictIds = myAreaList.map<int>((a) => a['districtId'] as int).toSet();

      setState(() {
        _provinces = provList.map((p) => _Province(
          id: p['id'] as int,
          name: p['name'] ?? '',
        )).toList();
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: AppColors.error));
    } finally { setState(() => _loading = false); }
  }

  Future<void> _expandProvince(_Province prov) async {
    if (prov.expanded) {
      setState(() => prov.expanded = false);
      return;
    }
    if (prov.districts.isNotEmpty) {
      setState(() => prov.expanded = true);
      return;
    }
    setState(() => _loadingProvinces.add(prov.id));
    try {
      final data = await ApiClient.get(Api.districts(prov.id));
      final list = (data as List?) ?? [];
      prov.districts = list.map((d) => _District(
        id:       d['id'] as int,
        name:     d['name'] ?? '',
        selected: _myDistrictIds.contains(d['id'] as int),
      )).toList();
      setState(() => prov.expanded = true);
    } catch (_) {} finally {
      setState(() => _loadingProvinces.remove(prov.id));
    }
  }

  Future<void> _save() async {
    final selectedIds = _provinces
        .expand((p) => p.districts)
        .where((d) => d.selected)
        .map((d) => d.id)
        .toList();

    setState(() => _saving = true);
    try {
      await ApiClient.put(Api.workerAreas,
          data: selectedIds.map((id) => {'districtId': id}).toList());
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

  int _countSelected(_Province p) =>
      p.districts.where((d) => d.selected).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('btn_manage_areas'.tr())),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _provinces.length,
                  itemBuilder: (_, i) {
                    final prov = _provinces[i];
                    final count = _countSelected(prov);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ListTile(
                          leading: Icon(
                            prov.expanded
                                ? Icons.keyboard_arrow_down
                                : Icons.keyboard_arrow_right,
                            color: AppColors.textSecondary,
                          ),
                          title: Text(prov.name,
                              style: const TextStyle(
                                  fontFamily: 'Sarabun',
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600)),
                          trailing: _loadingProvinces.contains(prov.id)
                              ? const SizedBox(width: 20, height: 20,
                                  child: CircularProgressIndicator(strokeWidth: 2))
                              : count > 0
                                  ? Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text('$count',
                                          style: const TextStyle(
                                              fontFamily: 'Sarabun',
                                              fontSize: 12,
                                              color: Colors.white)),
                                    )
                                  : null,
                          onTap: () => _expandProvince(prov),
                        ),
                        if (prov.expanded)
                          ...prov.districts.map((d) => CheckboxListTile(
                            value: d.selected,
                            activeColor: AppColors.primary,
                            contentPadding: const EdgeInsets.only(
                                left: 56, right: 16),
                            title: Text(d.name,
                                style: const TextStyle(
                                    fontFamily: 'Sarabun', fontSize: 14)),
                            onChanged: (v) =>
                                setState(() => d.selected = v ?? false),
                          )),
                        const Divider(height: 1),
                      ],
                    );
                  },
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
