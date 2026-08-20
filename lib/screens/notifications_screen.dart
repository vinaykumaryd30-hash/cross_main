import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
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
      final data = await _api.notifications();
      setState(() => _rows = data);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  Color _dotColor(String? level) {
    switch ((level ?? '').toUpperCase()) {
      case 'HIGH':
      case 'DANGER':
        return AppColors.danger;
      case 'WARNING':
      case 'MEDIUM':
        return AppColors.warning;
      default:
        return AppColors.success;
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
            title: 'Notifications',
            subtitle: 'Candidate, verification, risk and report events.',
          ),
          if (_rows!.isEmpty) const EmptyWidget(),
          ..._rows!.map((n) => ListTile(
                leading: CircleAvatar(radius: 6, backgroundColor: _dotColor(n['level'])),
                title: Text('${n['title'] ?? ''}', style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text('${n['message'] ?? ''}'),
                trailing: Text('${n['createdAt'] ?? ''}'.split('T').first,
                    style: TextStyle(fontSize: 11, color: Colors.grey[600])),
              )),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
