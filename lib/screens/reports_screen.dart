import 'dart:io';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../models/candidate.dart';
import '../services/api_service.dart';
import '../widgets/common_widgets.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});
  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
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

  Future<void> _download(Candidate c) async {
    try {
      final bytes = await _api.report(c.id!);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/CrossCheck-${c.name.replaceAll(' ', '-')}.pdf');
      await file.writeAsBytes(bytes);
      await OpenFilex.open(file.path);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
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
            title: 'Reports',
            subtitle: 'Generate and download complete candidate risk reports.',
          ),
          if (_rows!.isEmpty) const EmptyWidget(),
          ..._rows!.map((c) => Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  title: Text(c.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      '${c.position} • Risk ${c.riskScore}/100 • Joining ${c.joiningProbability}%\n${c.aiRecommendation ?? ''}'),
                  isThreeLine: true,
                  trailing: IconButton(
                    icon: const Icon(Icons.download_outlined),
                    onPressed: () => _download(c),
                  ),
                ),
              )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
