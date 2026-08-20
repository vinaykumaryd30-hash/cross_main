import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/candidate.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'candidate_form_screen.dart';
import 'candidate_details_screen.dart';

class CandidatesListScreen extends StatefulWidget {
  const CandidatesListScreen({super.key});
  @override
  State<CandidatesListScreen> createState() => _CandidatesListScreenState();
}

class _CandidatesListScreenState extends State<CandidatesListScreen> {
  final _api = ApiService();
  final _searchController = TextEditingController();
  List<Candidate>? _rows;
  String? _error;
  String _risk = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final data = await _api.candidates(search: _searchController.text.trim(), risk: _risk);
      setState(() => _rows = data.map((e) => Candidate.fromJson(e)).toList());
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  Future<void> _delete(Candidate c) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete candidate'),
        content: Text('Delete ${c.name} permanently?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirmed == true) {
      await _api.deleteCandidate(c.id!);
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    bool canModify(Candidate c) => user?.role == 'ADMIN' || c.createdByUserId == user?.id;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const CandidateFormScreen()));
          _load();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add candidate'),
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: Column(
          children: [
            const PageTitleBar(
              title: 'Candidates',
              subtitle: 'Add, search, filter and manage candidate profiles.',
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search by name, email, role or skill',
                      ),
                      onSubmitted: (_) => _load(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  DropdownButton<String>(
                    value: _risk.isEmpty ? null : _risk,
                    hint: const Text('Risk'),
                    items: const [
                      DropdownMenuItem(value: 'LOW', child: Text('Low')),
                      DropdownMenuItem(value: 'MEDIUM', child: Text('Medium')),
                      DropdownMenuItem(value: 'HIGH', child: Text('High')),
                    ],
                    onChanged: (v) {
                      setState(() => _risk = v ?? '');
                      _load();
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(child: _buildList(canModify)),
          ],
        ),
      ),
    );
  }

  Widget _buildList(bool Function(Candidate) canModify) {
    if (_error != null) return ErrorRetry(message: _error!, onRetry: _load);
    if (_rows == null) return const LoaderWidget();
    if (_rows!.isEmpty) return const EmptyWidget(text: 'No candidates found');

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      itemCount: _rows!.length,
      itemBuilder: (context, i) {
        final c = _rows![i];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            onTap: () async {
              await Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => CandidateDetailsScreen(candidateId: c.id!)));
              _load();
            },
            leading: CircleAvatar(
              backgroundColor: AppColors.primary.withOpacity(0.15),
              child: Text(c.name.isNotEmpty ? c.name[0].toUpperCase() : '?',
                  style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold)),
            ),
            title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${c.position} • ${c.experienceYears.toStringAsFixed(0)} yrs • ${c.email}'),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('${c.riskScore}/100', style: const TextStyle(fontWeight: FontWeight.bold)),
                StatusBadge(value: '${c.riskLevel} RISK'),
                if (canModify(c))
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20, color: Colors.redAccent),
                    onPressed: () => _delete(c),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
