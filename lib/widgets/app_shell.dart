import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';
import 'ui.dart';

class NavItem {
  final String path;
  final IconData icon;
  final String label;
  const NavItem(this.path, this.icon, this.label);
}

const _navItems = [
  NavItem('/app', Icons.dashboard_outlined, 'Dashboard'),
  NavItem('/app/candidates', Icons.people_outline, 'Candidates'),
  NavItem('/app/verifications', Icons.verified_outlined, 'Verifications'),
  NavItem('/app/reports', Icons.description_outlined, 'Reports'),
  NavItem('/app/notifications', Icons.notifications_outlined, 'Notifications'),
  NavItem('/app/audit', Icons.history, 'Audit Logs'),
  NavItem('/app/profile', Icons.person_outline, 'My Profile'),
  NavItem('/app/admin', Icons.admin_panel_settings_outlined, 'Admin Panel'),
];

/// Mirrors components/Layout.jsx — sidebar becomes a Drawer on mobile,
/// topbar shows the workspace title and user chip.
class AppShell extends StatelessWidget {
  final Widget child;
  final String location;
  const AppShell({super.key, required this.child, required this.location});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final items = _navItems.where((n) => n.path != '/app/admin' || user?.role == 'ADMIN').toList();

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 64,
        titleSpacing: 4,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Hiring Intelligence Workspace', overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            Text('Make Confident, Verified Hiring Decisions.', overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, color: Colors.white70)),
          ],
        ),
        actions: [
          GestureDetector(
            onTap: () => context.go('/app/profile'),
            child: Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  DataUrlAvatar(dataUrl: user?.photoDataUrl, fallbackText: user?.name ?? 'U', size: 34),
                ],
              ),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: AppColors.sidebarBg,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
                child: Row(
                  children: [
                    Image.asset('assets/images/logo_icon.png', width: 30, height: 30),
                    const SizedBox(width: 10),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CrossCheck', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18)),
                        Text('Before You Hire', style: TextStyle(color: Colors.white54, fontSize: 11)),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: EdgeInsets.zero,
                  children: items.map((item) {
                    final active = location == item.path || (item.path != '/app' && location.startsWith(item.path));
                    return ListTile(
                      leading: Icon(item.icon, color: active ? Colors.white : Colors.white60),
                      title: Text(item.label, style: TextStyle(color: active ? Colors.white : Colors.white60, fontWeight: active ? FontWeight.w700 : FontWeight.w400)),
                      tileColor: active ? Colors.white.withOpacity(0.08) : null,
                      onTap: () {
                        Navigator.pop(context);
                        context.go(item.path);
                      },
                    );
                  }).toList(),
                ),
              ),
              const Divider(color: Colors.white24, height: 1),
              ListTile(
                leading: const Icon(Icons.logout, color: Colors.white70),
                title: const Text('Logout', style: TextStyle(color: Colors.white70)),
                onTap: () async {
                  await context.read<AuthProvider>().logout();
                  if (context.mounted) context.go('/');
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      body: child,
    );
  }
}
