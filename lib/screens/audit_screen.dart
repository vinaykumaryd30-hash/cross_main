import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../widgets/common_widgets.dart';

class AuditScreen extends StatefulWidget {
  const AuditScreen({super.key});
  @override
  State<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends State<AuditScreen> {
  final _api = ApiService();
  List<dynamic>? _rows;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final data = await _api.audits();
      setState(() => _rows = data);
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
            title: 'Audit logs',
            subtitle: 'A secure history of important user and candidate actions.',
          ),
          if (_rows!.isEmpty) const EmptyWidget(),
          ..._rows!.map((a) => Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: ListTile(
                  title: Text('${a['action'] ?? ''}'.replaceAll('_', ' '),
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${a['userName'] ?? ''} • ${a['entityType'] ?? ''}\n${a['details'] ?? ''}'),
                  isThreeLine: true,
                  trailing: Text('${a['createdAt'] ?? ''}'.split('T').first,
                      style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                ),
              )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
