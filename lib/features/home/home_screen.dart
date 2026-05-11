import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../core/theme/app_theme.dart';
import '../../data/models/job.dart';
import '../../data/services/api_client.dart';
import '../../core/constants/api.dart';
import '../../providers/auth_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Job>  _jobs    = [];
  bool       _loading = true;
  String?    _error;

  @override
  void initState() {
    super.initState();
    _loadJobs();
  }

  Future<void> _loadJobs() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await ApiClient.get(Api.jobs, params: {'status': 'open'});
      final list  = (data['jobs'] ?? data) as List;
      setState(() { _jobs = list.map((j) => Job.fromJson(j)).toList(); });
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    return Scaffold(
      appBar: AppBar(
        title: Text('home_title'.tr()),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadJobs),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadJobs,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(child: Text(_error!))
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (user != null)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                          child: Text(
                            '${'home_greeting'.tr()} ${user.firstName} 👷',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ),
                      Expanded(
                        child: _jobs.isEmpty
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.work_off_outlined, size: 64,
                                        color: AppColors.textSecondary),
                                    const SizedBox(height: 16),
                                    Text('no_jobs'.tr(),
                                        style: const TextStyle(fontFamily: 'Sarabun',
                                            fontSize: 16, color: AppColors.textSecondary)),
                                    const SizedBox(height: 8),
                                    Text('no_jobs_hint_worker'.tr(),
                                        style: const TextStyle(fontFamily: 'Sarabun',
                                            fontSize: 13, color: AppColors.textSecondary)),
                                  ],
                                ),
                              )
                            : ListView.builder(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                itemCount: _jobs.length,
                                itemBuilder: (_, i) =>
                                    _JobCard(job: _jobs[i]),
                              ),
                      ),
                    ],
                  ),
      ),
    );
  }
}

class _JobCard extends StatelessWidget {
  final Job job;
  const _JobCard({required this.job});

  @override
  Widget build(BuildContext context) {
    final hasApplied = job.myApplication != null;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/jobs/${job.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text('Lv.${job.jobLevel}',
                      style: const TextStyle(fontFamily: 'Sarabun', fontSize: 11,
                          color: AppColors.primary, fontWeight: FontWeight.w600)),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(job.title,
                    style: const TextStyle(fontFamily: 'Sarabun', fontSize: 15,
                        fontWeight: FontWeight.w600),
                    maxLines: 1, overflow: TextOverflow.ellipsis)),
                if (hasApplied)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.successLight,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text('applied'.tr(),
                        style: const TextStyle(fontFamily: 'Sarabun', fontSize: 11,
                            color: AppColors.success, fontWeight: FontWeight.w600)),
                  ),
              ]),
              const SizedBox(height: 8),
              Text(job.description,
                  style: const TextStyle(fontFamily: 'Sarabun', fontSize: 13,
                      color: AppColors.textSecondary),
                  maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 4, children: [
                _Info(icon: Icons.location_on_outlined, label: job.provinceName),
                _Info(
                  icon: Icons.attach_money,
                  label: job.budgetType == 'open'
                      ? 'budget_open'.tr()
                      : '฿${job.budgetAmount?.toStringAsFixed(0) ?? '-'}',
                ),
                _Info(
                  icon: Icons.access_time,
                  label: job.expiresAt != null
                      ? timeago.format(DateTime.parse(job.expiresAt!), locale: 'th')
                      : '-',
                ),
                _Info(icon: Icons.people_outline, label: '${job.applicationCount}'),
              ]),
              if (job.skills.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(spacing: 6, runSpacing: 4,
                  children: job.skills.take(4).map((s) => Chip(
                    label: Text(s,
                        style: const TextStyle(fontFamily: 'Sarabun', fontSize: 11)),
                    padding: EdgeInsets.zero,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  )).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String   label;
  const _Info({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 14, color: AppColors.textSecondary),
    const SizedBox(width: 3),
    Text(label, style: const TextStyle(fontFamily: 'Sarabun', fontSize: 12,
        color: AppColors.textSecondary)),
  ]);
}
