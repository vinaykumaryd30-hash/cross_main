import 'package:flutter/material.dart';
import '../models/candidate.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';
import 'candidates/candidate_details_screen.dart';

class VerificationsScreen extends StatefulWidget {
  const VerificationsScreen({super.key});
  @override
  State<VerificationsScreen> createState() => _VerificationsScreenState();
}

class _VerificationsScreenState extends State<VerificationsScreen> {
  final _api = ApiService();
  List<Candidate>? _rows;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final data = await _api.candidates();
      setState(() => _rows = data.map((e) => Candidate.fromJson(e)).toList());
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) return ErrorRetry(message: _error!, onRetry: _load);
    if (_rows == null) return const LoaderWidget();

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        children: [
          const PageTitleBar(
            title: 'Verifications',
            subtitle: 'Track employment, education, identity and document verification.',
          ),
          if (_rows!.isEmpty) const EmptyWidget(),
          ..._rows!.map((c) => Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: AppColors.primary.withOpacity(0.15),
                            child: Text(c.name.isNotEmpty ? c.name[0].toUpperCase() : '?'),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(c.position, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 16,
                        runSpacing: 6,
                        children: [
                          _labelBadge('Employment', c.employmentStatus),
                          _labelBadge('Education', c.educationStatus),
                          _labelBadge('Identity', c.identityStatus),
                          _labelBadge('Overall', c.verificationStatus),
                        ],
                      ),
                      const SizedBox(height: 10),
                      OutlinedButton(
                        onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => CandidateDetailsScreen(candidateId: c.id!))),
                        child: const Text('Review Candidate'),
                      ),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _labelBadge(String label, String status) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [Text('$label '), StatusBadge(value: status)],
      );
}
