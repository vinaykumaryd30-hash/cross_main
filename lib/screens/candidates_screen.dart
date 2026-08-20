import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/candidate.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class CandidatesScreen extends StatefulWidget {
  const CandidatesScreen({super.key});
  @override
  State<CandidatesScreen> createState() => _CandidatesScreenState();
}

class _CandidatesScreenState extends State<CandidatesScreen> {
  List<Candidate>? _rows;
  final _search = TextEditingController();
  String _risk = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await ApiService.instance.candidates(search: _search.text, risk: _risk);
      if (mounted) setState(() => _rows = data.map((e) => Candidate.fromJson(Map<String, dynamic>.from(e))).toList());
    } catch (e) {
      if (mounted) {
        setState(() => _rows = []);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Unable to load candidates: $e')));
      }
    }
  }

  Future<void> _delete(Candidate c) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Candidate'),
        content: Text('Delete ${c.name} permanently?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed == true && c.id != null) {
      await ApiService.instance.deleteCandidate('${c.id}');
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    bool canModify(Candidate c) => user?.role == 'ADMIN' || c.createdByUserId == user?.id;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/app/candidates/new').then((_) => _load()),
        icon: const Icon(Icons.add),
        label: const Text('Add Candidate'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 120),
          children: [
            const PageTitleHeader(title: 'Candidates', subtitle: 'Add, search, filter and manage candidate profiles.'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  TextField(
                    controller: _search,
                    decoration: const InputDecoration(hintText: 'Search by name, email, role or skill', prefixIcon: Icon(Icons.search)),
                    onSubmitted: (_) => _load(),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _risk,
                          decoration: const InputDecoration(prefixIcon: Icon(Icons.filter_alt_outlined)),
                          items: const [
                            DropdownMenuItem(value: '', child: Text('All Risk Levels')),
                            DropdownMenuItem(value: 'LOW', child: Text('LOW')),
                            DropdownMenuItem(value: 'MEDIUM', child: Text('MEDIUM')),
                            DropdownMenuItem(value: 'HIGH', child: Text('HIGH')),
                          ],
                          onChanged: (v) => setState(() => _risk = v ?? ''),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(onPressed: _load, child: const Text('Apply')),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            if (_rows == null)
              const AppLoader()
            else if (_rows!.isEmpty)
              const EmptyState()
            else
              ..._rows!.map((c) => _CandidateTile(
                    candidate: c,
                    canDelete: canModify(c),
                    onTap: () => context.push('/app/candidates/${c.id}').then((_) => _load()),
                    onDelete: () => _delete(c),
                  )),
          ],
        ),
      ),
    );
  }
}

class _CandidateTile extends StatelessWidget {
  final Candidate candidate;
  final bool canDelete;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  const _CandidateTile({required this.candidate, required this.canDelete, required this.onTap, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final c = candidate;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              DataUrlAvatar(dataUrl: c.photoData, fallbackText: c.name, size: 46),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14.5)),
                    Text(c.position, style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      children: [
                        Text('${c.experienceYears} yrs', style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                        Text('•', style: const TextStyle(color: AppColors.textMuted)),
                        Text('Risk ${c.riskScore}/100', style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                        Text('•', style: const TextStyle(color: AppColors.textMuted)),
                        Text('Joining ${c.joiningProbability}%', style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusBadge(value: '${c.riskLevel} RISK'),
                  const SizedBox(height: 6),
                  StatusBadge(value: c.hiringStatus),
                  if (canDelete)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.delete_outline, size: 20, color: AppColors.danger),
                      onPressed: onDelete,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
