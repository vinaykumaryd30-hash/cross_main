import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:provider/provider.dart';
import '../models/candidate.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

/// Mirrors pages/CandidateForm.jsx — captures candidate info, offer letter,
/// employment, education and identity details in one scrollable form.
class CandidateFormScreen extends StatefulWidget {
  final String? id;
  const CandidateFormScreen({super.key, this.id});

  @override
  State<CandidateFormScreen> createState() => _CandidateFormScreenState();
}

class _CandidateFormScreenState extends State<CandidateFormScreen> {
  Candidate _c = Candidate.empty();
  bool _loading = false;
  bool _busy = false;
  String? _photoError;
  String? _docError;

  final _controllers = <String, TextEditingController>{};

  TextEditingController _ctrl(String key) {
    return _controllers.putIfAbsent(key, () => TextEditingController(text: '${_c[key] ?? ''}'));
  }

  @override
  void initState() {
    super.initState();
    if (widget.id != null) _fetchExisting();
  }

  Future<void> _fetchExisting() async {
    setState(() => _loading = true);
    try {
      final data = await ApiService.instance.candidate(widget.id!);
      final user = context.read<AuthProvider>().user;
      final candidate = Candidate.fromJson(data);
      final allowed = user?.role == 'ADMIN' || candidate.createdByUserId == user?.id;
      if (!allowed) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Only the user who added this candidate or an admin can edit it.')));
          context.pop();
        }
        return;
      }
      setState(() {
        _c = candidate;
        _controllers.clear();
      });
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Unable to load candidate: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<String?> _fileToDataUrl(String path, String mime) async {
    final bytes = await File(path).readAsBytes();
    return 'data:$mime;base64,${base64Encode(bytes)}';
  }

  Future<void> _choosePhoto() async {
    setState(() => _photoError = null);
    final picker = ImagePicker();
    final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (img == null) return;
    final bytes = await img.length();
    if (bytes > 3 * 1024 * 1024) {
      setState(() => _photoError = 'Candidate photo must be 3 MB or smaller.');
      return;
    }
    final ext = img.path.split('.').last.toLowerCase();
    final mime = ext == 'png' ? 'image/png' : (ext == 'webp' ? 'image/webp' : 'image/jpeg');
    final dataUrl = await _fileToDataUrl(img.path, mime);
    setState(() {
      _c['photoData'] = dataUrl;
      _c['photoFileName'] = img.name;
    });
  }

  void _removePhoto() => setState(() {
        _c['photoData'] = '';
        _c['photoFileName'] = '';
      });

  Future<void> _chooseDoc(String dataKey, String nameKey, {int maxMb = 4}) async {
    setState(() => _docError = null);
    final result = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp']);
    if (result == null || result.files.single.path == null) return;
    final file = result.files.single;
    if ((file.size) > maxMb * 1024 * 1024) {
      setState(() => _docError = 'Each document must be $maxMb MB or smaller.');
      return;
    }
    final ext = (file.extension ?? '').toLowerCase();
    final mime = ext == 'pdf'
        ? 'application/pdf'
        : ext == 'png'
            ? 'image/png'
            : ext == 'webp'
                ? 'image/webp'
                : 'image/jpeg';
    final dataUrl = await _fileToDataUrl(file.path!, mime);
    setState(() {
      _c[dataKey] = dataUrl;
      _c[nameKey] = file.name;
      if (dataKey.contains('offerLetter')) {
        _c['offerLetterStatus'] = 'PENDING';
      } else {
        _c['identityStatus'] = 'PENDING';
      }
    });
  }

  /// Fields the user types as text but that the backend (and the Candidate
  /// model's `num` getters) expect as JSON numbers, not strings.
  static const _numericKeys = {
    'experienceYears',
    'noticePeriodDays',
    'currentSalary',
    'expectedSalary',
  };

  void _syncControllers() {
    for (final entry in _controllers.entries) {
      final key = entry.key;
      final text = entry.value.text;
      if (_numericKeys.contains(key)) {
        _c[key] = num.tryParse(text) ?? 0;
      } else {
        _c[key] = text;
      }
    }
  }

  Future<void> _submit() async {
    _syncControllers();
    final aadhaar = '${_c['aadhaarNumber'] ?? ''}';
    final pan = '${_c['panNumber'] ?? ''}';
    if (aadhaar.isNotEmpty && !RegExp(r'^\d{12}$').hasMatch(aadhaar)) {
      _alert('Aadhaar number must contain exactly 12 digits.');
      return;
    }
    if (pan.isNotEmpty && !RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(pan)) {
      _alert('PAN must use the format ABCDE1234F.');
      return;
    }
    setState(() => _busy = true);
    try {
      final saved = widget.id != null
          ? await ApiService.instance.updateCandidate(widget.id!, _c.toJson())
          : await ApiService.instance.createCandidate(_c.toJson());
      if (mounted) context.pushReplacement('/app/candidates/${saved['id']}');
    } catch (e) {
      _alert('Unable to save candidate: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _alert(String msg) => showDialog(
        context: context,
        builder: (ctx) => AlertDialog(content: Text(msg), actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))]),
      );

  Widget _field(String key, String label, {TextInputType? type, int? maxLength, bool numeric = false, String? hint}) {
    final ctrl = _ctrl(key);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        keyboardType: numeric ? const TextInputType.numberWithOptions(decimal: true) : type,
        maxLength: maxLength,
        decoration: InputDecoration(labelText: label, hintText: hint, counterText: ''),
      ),
    );
  }

  Widget _dateField(String key, String label) {
    final ctrl = _ctrl(key);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        readOnly: true,
        decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.calendar_today, size: 18)),
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            initialDate: DateTime.tryParse(ctrl.text) ?? DateTime.now(),
            firstDate: DateTime(1970),
            lastDate: DateTime(2100),
          );
          if (picked != null) {
            ctrl.text = picked.toIso8601String().split('T').first;
          }
        },
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title, String subtitle) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                  Text(subtitle, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                ],
              ),
            ),
          ],
        ),
      );

  Widget _docUploadRow(String title, String dataKey, String nameKey, {int maxMb = 4}) {
    final hasFile = ('${_c[dataKey] ?? ''}').isNotEmpty;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _chooseDoc(dataKey, nameKey, maxMb: maxMb),
              icon: const Icon(Icons.upload_file, size: 18),
              label: Text(hasFile ? 'Change $title' : 'Upload $title', overflow: TextOverflow.ellipsis),
            ),
          ),
          if (hasFile)
            IconButton(
              icon: const Icon(Icons.close, color: AppColors.danger),
              onPressed: () => setState(() {
                _c[dataKey] = '';
                _c[nameKey] = '';
              }),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: AppLoader());

    return Scaffold(
      appBar: AppBar(title: Text(widget.id != null ? 'Edit Candidate' : 'Add Candidate')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Photo
          SectionCard(
            child: Row(
              children: [
                DataUrlAvatar(dataUrl: '${_c['photoData'] ?? ''}', fallbackText: '${_c['name'] ?? 'C'}', size: 64),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Candidate Photo', style: TextStyle(fontWeight: FontWeight.w700)),
                      const Text('JPG, PNG or WEBP up to 3 MB.', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                      const SizedBox(height: 8),
                      Wrap(spacing: 8, children: [
                        OutlinedButton(onPressed: _choosePhoto, child: Text(('${_c['photoData'] ?? ''}').isEmpty ? 'Upload Photo' : 'Change Photo')),
                        if (('${_c['photoData'] ?? ''}').isNotEmpty)
                          TextButton(onPressed: _removePhoto, child: const Text('Remove', style: TextStyle(color: AppColors.danger))),
                      ]),
                      if (_photoError != null) Text(_photoError!, style: const TextStyle(color: AppColors.danger, fontSize: 11)),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Candidate info
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(Icons.person_outline, 'Candidate Information', 'Complete all applicable details for accurate verification.'),
                _field('name', 'Full Name'),
                _field('email', 'Email Address', type: TextInputType.emailAddress),
                _field('mobileNumber', 'Mobile Number', type: TextInputType.phone),
                _field('position', 'Position / Role'),
                _field('experienceYears', 'Experience (Years)', numeric: true),
                _field('skills', 'Skills (Comma Separated)'),
                _field('education', 'Highest Education'),
                _field('noticePeriodDays', 'Notice Period (Days)', numeric: true),
                _field('currentSalary', 'Current Salary', numeric: true),
                _field('expectedSalary', 'Expected Salary', numeric: true),
              ],
            ),
          ),

          // Offer letter
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(Icons.fact_check_outlined, 'Offer Letter Verification',
                    'Upload the offer letter and enter the details printed on it.'),
                _field('offerCompanyName', 'Company Name On Offer'),
                _field('offerCandidateName', 'Candidate Name On Offer'),
                _field('offerPosition', 'Position On Offer'),
                _field('offerReferenceNumber', 'Offer Reference Number'),
                _field('offerSalary', 'Offered Salary'),
                _dateField('offerDate', 'Offer Date'),
                _dateField('proposedJoiningDate', 'Proposed Joining Date'),
                _docUploadRow('Offer Letter', 'offerLetterData', 'offerLetterName', maxMb: 5),
                if (_docError != null) Text(_docError!, style: const TextStyle(color: AppColors.danger, fontSize: 11)),
                const Text('The backend stores the document and review result only; it is not verified automatically.',
                    style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
              ],
            ),
          ),

          // Employment
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(Icons.business_center_outlined, 'Employment Verification Details', 'Current and previous employer information.'),
                _field('currentCompany', 'Current Company'),
                _field('previousCompany', 'Previous Company'),
                _dateField('joiningDate', 'Current Joining Date'),
                _dateField('relievingDate', 'Previous Relieving Date'),
              ],
            ),
          ),

          // Education
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(Icons.school_outlined, 'Education Verification Details', 'Degree and institution information.'),
                _field('degree', 'Degree'),
                _field('university', 'University'),
                _field('graduationYear', 'Year'),
                _field('marks', 'Marks / CGPA'),
              ],
            ),
          ),

          // Identity
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _sectionTitle(Icons.badge_outlined, 'Identity Verification',
                    'Identity details are stored only after HR enters them; status stays Pending until reviewed.'),
                _field('aadhaarNumber', 'Aadhaar Number', maxLength: 12, numeric: true, hint: '12-digit Aadhaar number'),
                _field('panNumber', 'PAN Number', maxLength: 10, hint: 'ABCDE1234F'),
                _field('passportNumber', 'Passport Number', maxLength: 12),
                _docUploadRow('Aadhaar Card', 'aadhaarDocumentData', 'aadhaarDocumentName'),
                _docUploadRow('PAN Card', 'panDocumentData', 'panDocumentName'),
                _docUploadRow('Passport', 'passportDocumentData', 'passportDocumentName'),
              ],
            ),
          ),

          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () => context.pop(), child: const Text('Cancel'))),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _busy ? null : _submit,
                    child: Text(_busy ? 'Saving…' : 'Save Candidate'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
