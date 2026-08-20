import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});
  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  String? _message;
  bool _busy = false;

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      final r = await ApiService.instance.forgot({'email': _email.text.trim()});
      setState(() => _message = r['message']?.toString() ?? 'Reset request recorded.');
    } catch (_) {
      setState(() => _message = 'Reset request recorded.');
    } finally {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navyDark,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Forgot Password', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.navyDark)),
                const SizedBox(height: 4),
                const Text('Enter your registered work email.', style: TextStyle(color: AppColors.textMuted)),
                const SizedBox(height: 20),
                const Text('Email', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                const SizedBox(height: 6),
                TextField(controller: _email, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _busy ? null : _submit,
                  child: Text(_busy ? 'Sending…' : 'Send Reset Instructions'),
                ),
                if (_message != null) ...[
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
                    child: Text(_message!, style: const TextStyle(color: AppColors.successDark, fontSize: 13)),
                  ),
                ],
                const SizedBox(height: 14),
                Center(
                  child: TextButton(onPressed: () => context.go('/login'), child: const Text('Back to Login')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
