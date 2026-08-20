import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _designation = TextEditingController();
  String? _photoDataUrl;
  bool _busy = false;
  String? _message;
  bool _success = false;

  @override
  void initState() {
    super.initState();
    _loadRemote();
  }

  Future<void> _loadRemote() async {
    final auth = context.read<AuthProvider>();
    _fillFrom(auth.user);
    try {
      final data = await ApiService.instance.profile();
      final u = AppUser.fromJson(data);
      _fillFrom(u);
      auth.updateUser(u);
    } catch (_) {
      // keep local values if profile endpoint fails
    }
  }

  void _fillFrom(AppUser? u) {
    if (u == null) return;
    _name.text = u.name;
    _phone.text = u.phone ?? '';
    _designation.text = u.designation ?? '';
    _photoDataUrl = u.photoDataUrl;
    if (mounted) setState(() {});
  }

  Future<void> _choosePhoto() async {
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (img == null) return;
    final bytes = await img.length();
    if (bytes > 3 * 1024 * 1024) {
      setState(() {
        _message = 'Please choose an image smaller than 3 MB.';
        _success = false;
      });
      return;
    }
    final raw = await File(img.path).readAsBytes();
    final ext = img.path.split('.').last.toLowerCase();
    final mime = ext == 'png' ? 'image/png' : (ext == 'webp' ? 'image/webp' : 'image/jpeg');
    setState(() => _photoDataUrl = 'data:$mime;base64,${base64Encode(raw)}');
  }

  Future<void> _save() async {
    setState(() {
      _busy = true;
      _message = null;
    });
    final auth = context.read<AuthProvider>();
    final next = (auth.user ?? AppUser(name: '', email: '', role: 'RECRUITER')).copyWith(
      name: _name.text,
      phone: _phone.text,
      designation: _designation.text,
      photoDataUrl: _photoDataUrl,
    );
    try {
      final saved = await ApiService.instance.updateProfile(next.toJson());
      final u = AppUser.fromJson(saved);
      await auth.updateUser(u);
      _fillFrom(u);
      setState(() {
        _message = 'Profile updated successfully.';
        _success = true;
      });
    } catch (e) {
      setState(() {
        _message = 'Unable to update profile: $e';
        _success = false;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        const PageTitleHeader(title: 'My Profile', subtitle: 'Manage your account information and profile photo.'),
        SectionCard(
          child: Column(
            children: [
              DataUrlAvatar(dataUrl: _photoDataUrl, fallbackText: _name.text.isEmpty ? (user?.name ?? 'U') : _name.text, size: 84),
              const SizedBox(height: 10),
              Text(_name.text.isEmpty ? (user?.name ?? '') : _name.text, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              Text('${user?.role ?? ''} Account', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
              const SizedBox(height: 12),
              Wrap(spacing: 10, children: [
                OutlinedButton.icon(onPressed: _choosePhoto, icon: const Icon(Icons.camera_alt_outlined, size: 18), label: const Text('Upload Photo')),
                if (_photoDataUrl != null && _photoDataUrl!.isNotEmpty)
                  TextButton.icon(
                    onPressed: () => setState(() => _photoDataUrl = null),
                    icon: const Icon(Icons.delete_outline, size: 18, color: AppColors.danger),
                    label: const Text('Remove', style: TextStyle(color: AppColors.danger)),
                  ),
              ]),
              const SizedBox(height: 4),
              const Text('JPG, PNG or WEBP. Maximum size 3 MB.', style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
            ],
          ),
        ),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Full Name', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(controller: _name),
              const SizedBox(height: 14),
              const Text('Email', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(enabled: false, controller: TextEditingController(text: user?.email ?? '')),
              const SizedBox(height: 14),
              const Text('Phone Number', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(controller: _phone, decoration: const InputDecoration(hintText: 'Enter phone number')),
              const SizedBox(height: 14),
              const Text('Designation', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(controller: _designation, decoration: const InputDecoration(hintText: 'Example: HR Manager')),
              const SizedBox(height: 14),
              const Text('Role', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 6),
              TextField(enabled: false, controller: TextEditingController(text: user?.role ?? '')),
              if (_message != null) ...[
                const SizedBox(height: 14),
                Text(_message!, style: TextStyle(color: _success ? AppColors.successDark : AppColors.dangerDark, fontSize: 12.5)),
              ],
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _busy ? null : _save,
                  icon: const Icon(Icons.save_outlined, size: 18),
                  label: Text(_busy ? 'Saving…' : 'Save Profile'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
