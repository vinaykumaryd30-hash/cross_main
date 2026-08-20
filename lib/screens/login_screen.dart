import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController(text: 'admin@crosscheck.com');
  final _password = TextEditingController(text: 'Admin@123');
  bool _show = false;
  bool _busy = false;
  String? _error;

  static const _demoAccounts = [
    ['Admin', 'admin@crosscheck.com', 'Admin@123'],
    ['HR', 'hr@crosscheck.com', 'Hr@123'],
    ['Recruiter', 'recruiter@crosscheck.com', 'Recruiter@123'],
  ];

  void _fillDemo(String email, String password) {
    setState(() {
      _email.text = email;
      _password.text = password;
      _error = null;
    });
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<AuthProvider>().login(_email.text.trim(), _password.text.trim());
      if (mounted) context.go('/app');
    } catch (_) {
      setState(() => _error = 'Invalid credentials or backend is not running.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navyDark,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextButton.icon(
                onPressed: () => context.go('/'),
                icon: const Icon(Icons.arrow_back, color: Colors.white70, size: 16),
                label: const Text('Back to home', style: TextStyle(color: Colors.white70)),
                style: TextButton.styleFrom(alignment: Alignment.centerLeft),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Image.asset('assets/images/logo_icon.png', width: 40, height: 40),
                    const SizedBox(height: 12),
                    const Text('Welcome back', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navyDark)),
                    const SizedBox(height: 4),
                    const Text('Sign in to your CrossCheck workspace.', style: TextStyle(color: AppColors.textMuted)),
                    const SizedBox(height: 14),
                    const Text('DEMO ACCOUNTS — TAP TO FILL', style: TextStyle(color: AppColors.textMuted, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.6)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _demoAccounts.map((a) {
                        return OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          onPressed: () => _fillDemo(a[1], a[2]),
                          child: Text(a[0], style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    if (_error != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                        child: Text(_error!, style: const TextStyle(color: AppColors.dangerDark, fontSize: 13)),
                      ),
                    const Text('Email', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(controller: _email, keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 16),
                    const Text('Password', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _password,
                      obscureText: !_show,
                      decoration: InputDecoration(
                        suffixIcon: IconButton(
                          icon: Icon(_show ? Icons.visibility_off : Icons.visibility, size: 20),
                          onPressed: () => setState(() => _show = !_show),
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => context.go('/forgot-password'),
                        child: const Text('Forgot Password?'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _busy ? null : _submit,
                      child: Text(_busy ? 'Signing in…' : 'Login'),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Wrap(
                        children: [
                          const Text('New to CrossCheck? ', style: TextStyle(color: AppColors.textMuted)),
                          GestureDetector(
                            onTap: () => context.go('/register'),
                            child: const Text('Create an account', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
