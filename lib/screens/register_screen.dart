import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../theme/app_theme.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  String _role = 'RECRUITER';
  bool _show = false, _showConfirm = false, _busy = false;
  String? _error;

  Future<void> _submit() async {
    setState(() => _error = null);
    if (_name.text.trim().length < 2) return setState(() => _error = 'Please enter a valid full name.');
    if (_password.text.length < 8) return setState(() => _error = 'Password must contain at least 8 characters.');
    final hasUpper = RegExp(r'[A-Z]').hasMatch(_password.text);
    final hasLower = RegExp(r'[a-z]').hasMatch(_password.text);
    final hasDigit = RegExp(r'[0-9]').hasMatch(_password.text);
    if (!hasUpper || !hasLower || !hasDigit) {
      return setState(() => _error = 'Password must include uppercase, lowercase and a number.');
    }
    if (_password.text != _confirm.text) return setState(() => _error = 'Passwords do not match.');

    setState(() => _busy = true);
    try {
      await context.read<AuthProvider>().register({
        'name': _name.text.trim(),
        'email': _email.text.trim(),
        'role': _role,
        'password': _password.text,
      });
      if (mounted) context.go('/app');
    } catch (e) {
      setState(() => _error = e.toString().replaceAll('"', ''));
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
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('Create account', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navyDark)),
                    const SizedBox(height: 4),
                    const Text('Enter your details to register.', style: TextStyle(color: AppColors.textMuted)),
                    const SizedBox(height: 20),
                    if (_error != null)
                      Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: AppColors.danger.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                        child: Text(_error!, style: const TextStyle(color: AppColors.dangerDark, fontSize: 13)),
                      ),
                    const Text('Full name', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(controller: _name, decoration: const InputDecoration(hintText: 'Enter your full name')),
                    const SizedBox(height: 14),
                    const Text('Email address', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(controller: _email, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'name@company.com')),
                    const SizedBox(height: 14),
                    const Text('Register as', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _role,
                      items: const [
                        DropdownMenuItem(value: 'RECRUITER', child: Text('Recruiter')),
                        DropdownMenuItem(value: 'HR', child: Text('HR')),
                        DropdownMenuItem(value: 'ADMIN', child: Text('Admin')),
                      ],
                      onChanged: (v) => setState(() => _role = v ?? 'RECRUITER'),
                    ),
                    const SizedBox(height: 14),
                    const Text('Password', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _password,
                      obscureText: !_show,
                      decoration: InputDecoration(
                        hintText: 'Minimum 8 characters',
                        suffixIcon: IconButton(icon: Icon(_show ? Icons.visibility_off : Icons.visibility, size: 20), onPressed: () => setState(() => _show = !_show)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Confirm password', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _confirm,
                      obscureText: !_showConfirm,
                      decoration: InputDecoration(
                        hintText: 'Re-enter your password',
                        suffixIcon: IconButton(icon: Icon(_showConfirm ? Icons.visibility_off : Icons.visibility, size: 20), onPressed: () => setState(() => _showConfirm = !_showConfirm)),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text('Use uppercase, lowercase and a number.', style: TextStyle(color: AppColors.textMuted, fontSize: 11.5)),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _busy ? null : _submit,
                      child: Text(_busy ? 'Creating account…' : 'Create Account'),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Wrap(
                        children: [
                          const Text('Already registered? ', style: TextStyle(color: AppColors.textMuted)),
                          GestureDetector(
                            onTap: () => context.go('/login'),
                            child: const Text('Login here', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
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
