import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import '../auth/login_screen.dart';
import 'dashboard_screen.dart';
import '../candidates/candidates_list_screen.dart';
import '../verifications_screen.dart';
import '../reports_screen.dart';
import '../notifications_screen.dart';
import '../audit_screen.dart';
import '../profile_screen.dart';
import '../admin_screen.dart';

/// Equivalent of components/Layout.jsx: a drawer (the web sidebar) plus a
/// body area that swaps between the different pages, exactly like the
/// <Outlet/> in the React Router layout.
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _NavItem {
  final IconData icon;
  final String label;
  final Widget page;
  final bool adminOnly;
  const _NavItem(this.icon, this.label, this.page, {this.adminOnly = false});
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _items = const [
    _NavItem(Icons.dashboard_outlined, 'Dashboard', DashboardScreen()),
    _NavItem(Icons.people_outline, 'Candidates', CandidatesListScreen()),
    _NavItem(Icons.verified_outlined, 'Verifications', VerificationsScreen()),
    _NavItem(Icons.description_outlined, 'Reports', ReportsScreen()),
    _NavItem(Icons.notifications_outlined, 'Notifications', NotificationsScreen()),
    _NavItem(Icons.history, 'Audit Logs', AuditScreen()),
    _NavItem(Icons.person_outline, 'My Profile', ProfileScreen()),
    _NavItem(Icons.admin_panel_settings_outlined, 'Admin Panel', AdminScreen(), adminOnly: true),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final visibleItems = _items.where((i) => !i.adminOnly || user?.role == 'ADMIN').toList();
    if (_index >= visibleItems.length) _index = 0;

    return Scaffold(
      appBar: AppBar(
        title: Text(visibleItems[_index].label),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: CircleAvatar(
                backgroundColor: AppColors.primary,
                child: Text(
                  (user?.roleLabel ?? 'U').substring(0, 1),
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    const Icon(Icons.verified_user, color: AppColors.primary, size: 28),
                    const SizedBox(width: 8),
                    const Text('CrossCheck',
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: visibleItems.length,
                  itemBuilder: (context, i) {
                    final item = visibleItems[i];
                    final selected = i == _index;
                    return ListTile(
                      leading: Icon(item.icon, color: selected ? AppColors.primary : null),
                      title: Text(item.label,
                          style: TextStyle(
                              color: selected ? AppColors.primary : null,
                              fontWeight: selected ? FontWeight.w600 : FontWeight.normal)),
                      selected: selected,
                      onTap: () {
                        setState(() => _index = i);
                        Navigator.of(context).pop();
                      },
                    );
                  },
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.redAccent),
                title: const Text('Logout', style: TextStyle(color: Colors.redAccent)),
                onTap: () async {
                  await context.read<AuthProvider>().logout();
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      body: visibleItems[_index].page,
    );
  }
}
