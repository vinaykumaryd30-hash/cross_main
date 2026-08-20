import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import '../../models/candidate.dart';
import '../../services/api_service.dart';
import 'candidate_details_screen.dart';

/// Equivalent of pages/CandidateForm.jsx. Pass a [candidateId] to edit an
/// existing candidate, or leave it null to add a new one.
class CandidateFormScreen extends StatefulWidget {
  final int? candidateId;
  const CandidateFormScreen({super.key, this.candidateId});

  @override
  State<CandidateFormScreen> createState() => _CandidateFormScreenState();
}

class _CandidateFormScreenState extends State<CandidateFormScreen> {
  final _api = ApiService();
  final _formKey = GlobalKey<FormState>();

  Candidate _c = Candidate();
  bool _loading = false;
  bool _saving = false;
  String? _error;

  // Text controllers for every editable field, named exactly like the
  // backend/JSON field they represent so it's easy to trace.
  late final _name = TextEditingController();
  late final _email = TextEditingController();
  late final _mobileNumber = TextEditingController();
  late final _position = TextEditingController();
  late final _experienceYears = TextEditingController();
  late final _skills = TextEditingController();
  late final _education = TextEditingController();
  late final _noticePeriodDays = TextEditingController();
  late final _currentSalary = TextEditingController();
  late final _expectedSalary = TextEditingController();
  late final _currentCompany = TextEditingController();
  late final _previousCompany = TextEditingController();
  late final _joiningDate = TextEditingController();
  late final _relievingDate = TextEditingController();
  late final _degree = TextEditingController();
  late final _university = TextEditingController();
  late final _graduationYear = TextEditingController();
  late final _marks = TextEditingController();
  late final _offerCompanyName = TextEditingController();
  late final _offerCandidateName = TextEditingController();
  late final _offerPosition = TextEditingController();
  late final _offerReferenceNumber = TextEditingController();
  late final _offerSalary = TextEditingController();
  late final _offerDate = TextEditingController();
  late final _proposedJoiningDate = TextEditingController();
  late final _aadhaarNumber = TextEditingController();
  late final _panNumber = TextEditingController();
  late final _passportNumber = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.candidateId != null) {
      _loadExisting();
    }
  }

  Future<void> _loadExisting() async {
    setState(() => _loading = true);
    try {
      final json = await _api.candidate(widget.candidateId!);
      _c = Candidate.fromJson(json);
      _fillControllers();
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _fillControllers() {
    _name.text = _c.name;
    _email.text = _c.email;
    _mobileNumber.text = _c.mobileNumber;
    _position.text = _c.position;
    _experienceYears.text = _c.experienceYears == 0 ? '' : '${_c.experienceYears}';
    _skills.text = _c.skills;
    _education.text = _c.education;
    _noticePeriodDays.text = _c.noticePeriodDays == 0 ? '' : '${_c.noticePeriodDays}';
    _currentSalary.text = _c.currentSalary == 0 ? '' : '${_c.currentSalary}';
    _expectedSalary.text = _c.expectedSalary == 0 ? '' : '${_c.expectedSalary}';
    _currentCompany.text = _c.currentCompany;
    _previousCompany.text = _c.previousCompany;
    _joiningDate.text = _c.joiningDate ?? '';
    _relievingDate.text = _c.relievingDate ?? '';
    _degree.text = _c.degree;
    _university.text = _c.university;
    _graduationYear.text = _c.graduationYear;
    _marks.text = _c.marks;
    _offerCompanyName.text = _c.offerCompanyName;
    _offerCandidateName.text = _c.offerCandidateName;
    _offerPosition.text = _c.offerPosition;
    _offerReferenceNumber.text = _c.offerReferenceNumber;
    _offerSalary.text = _c.offerSalary;
    _offerDate.text = _c.offerDate ?? '';
    _proposedJoiningDate.text = _c.proposedJoiningDate ?? '';
    _aadhaarNumber.text = _c.aadhaarNumber;
    _panNumber.text = _c.panNumber;
    _passportNumber.text = _c.passportNumber;
  }

  String _titleCase(String v) =>
      v.split(' ').map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}').join(' ');

  String? _dataUrl(Uint8List bytes, String filename) {
    final ext = filename.split('.').last.toLowerCase();
    String mime;
    switch (ext) {
      case 'png':
        mime = 'image/png';
        break;
      case 'webp':
        mime = 'image/webp';
        break;
      case 'pdf':
        mime = 'application/pdf';
        break;
      default:
        mime = 'image/jpeg';
    }
    return 'data:$mime;base64,${base64Encode(bytes)}';
  }

  Future<void> _pickPhoto() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    final bytes = await picked.readAsBytes();
    if (bytes.lengthInBytes > 3 * 1024 * 1024) {
      _showSnack('Candidate photo must be 3 MB or smaller.');
      return;
    }
    setState(() {
      _c.photoData = _dataUrl(bytes, picked.name);
      _c.photoFileName = picked.name;
    });
  }

  Future<void> _pickDocument({
    required int maxMb,
    required void Function(String dataUrl, String name) onPicked,
  }) async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.bytes == null) return;
    if (file.bytes!.lengthInBytes > maxMb * 1024 * 1024) {
      _showSnack('File must be $maxMb MB or smaller.');
      return;
    }
    final url = _dataUrl(file.bytes!, file.name);
    if (url != null) onPicked(url, file.name);
    setState(() {});
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    if (_aadhaarNumber.text.isNotEmpty && !RegExp(r'^\d{12}$').hasMatch(_aadhaarNumber.text)) {
      _showSnack('Aadhaar number must contain exactly 12 digits.');
      return;
    }
    if (_panNumber.text.isNotEmpty && !RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]$').hasMatch(_panNumber.text)) {
      _showSnack('PAN must use the format ABCDE1234F.');
      return;
    }

    _c
      ..name = _titleCase(_name.text.trim())
      ..email = _email.text.trim()
      ..mobileNumber = _mobileNumber.text.trim()
      ..position = _titleCase(_position.text.trim())
      ..experienceYears = double.tryParse(_experienceYears.text) ?? 0
      ..skills = _titleCase(_skills.text.trim())
      ..education = _titleCase(_education.text.trim())
      ..noticePeriodDays = int.tryParse(_noticePeriodDays.text) ?? 0
      ..currentSalary = double.tryParse(_currentSalary.text) ?? 0
      ..expectedSalary = double.tryParse(_expectedSalary.text) ?? 0
      ..currentCompany = _titleCase(_currentCompany.text.trim())
      ..previousCompany = _titleCase(_previousCompany.text.trim())
      ..joiningDate = _joiningDate.text.isEmpty ? null : _joiningDate.text
      ..relievingDate = _relievingDate.text.isEmpty ? null : _relievingDate.text
      ..degree = _titleCase(_degree.text.trim())
      ..university = _titleCase(_university.text.trim())
      ..graduationYear = _graduationYear.text.trim()
      ..marks = _marks.text.trim()
      ..offerCompanyName = _titleCase(_offerCompanyName.text.trim())
      ..offerCandidateName = _titleCase(_offerCandidateName.text.trim())
      ..offerPosition = _titleCase(_offerPosition.text.trim())
      ..offerReferenceNumber = _offerReferenceNumber.text.trim()
      ..offerSalary = _offerSalary.text.trim()
      ..offerDate = _offerDate.text.isEmpty ? null : _offerDate.text
      ..proposedJoiningDate = _proposedJoiningDate.text.isEmpty ? null : _proposedJoiningDate.text
      ..aadhaarNumber = _aadhaarNumber.text.trim()
      ..panNumber = _panNumber.text.trim().toUpperCase()
      ..passportNumber = _passportNumber.text.trim();

    setState(() => _saving = true);
    try {
      final result = widget.candidateId != null
          ? await _api.updateCandidate(widget.candidateId!, _c.toJson())
          : await _api.createCandidate(_c.toJson());
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => CandidateDetailsScreen(candidateId: result['id'])),
      );
    } catch (e) {
      _showSnack(e.toString());
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDate(TextEditingController controller) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(1970),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      controller.text =
          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      setState(() {});
    }
  }

  Widget _text(TextEditingController c, String label,
      {TextInputType? type, bool required = false, int? maxLength}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        keyboardType: type,
        maxLength: maxLength,
        decoration: InputDecoration(labelText: label, counterText: ''),
        validator: required ? (v) => (v == null || v.isEmpty) ? '$label is required' : null : null,
      ),
    );
  }

  Widget _dateField(TextEditingController c, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: c,
        readOnly: true,
        decoration: InputDecoration(labelText: label, suffixIcon: const Icon(Icons.calendar_today, size: 18)),
        onTap: () => _pickDate(c),
      ),
    );
  }

  Widget _sectionHeader(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(subtitle, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _uploadRow(String label, String? fileName, VoidCallback onPick, VoidCallback? onClear) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.upload_file, size: 18),
              label: Text(label, overflow: TextOverflow.ellipsis),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(fileName ?? 'No file selected',
                style: const TextStyle(fontSize: 12, color: Colors.grey), overflow: TextOverflow.ellipsis),
          ),
          if (fileName != null && onClear != null)
            IconButton(icon: const Icon(Icons.close, size: 18), onPressed: onClear),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.candidateId != null;
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit candidate' : 'Add candidate')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(_error!, style: const TextStyle(color: Colors.red)),
              ),

            // ---- Candidate photo ----
            Center(
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickPhoto,
                    child: CircleAvatar(
                      radius: 44,
                      backgroundColor: Colors.grey[200],
                      backgroundImage: (_c.photoData != null && _c.photoData!.startsWith('data:'))
                          ? MemoryImage(base64Decode(_c.photoData!.split(',').last))
                          : null,
                      child: _c.photoData == null
                          ? const Icon(Icons.camera_alt_outlined, size: 32, color: Colors.grey)
                          : null,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(onPressed: _pickPhoto, child: Text(_c.photoData == null ? 'Upload photo' : 'Change photo')),
                ],
              ),
            ),
            const Divider(height: 32),

            _sectionHeader(Icons.person_outline, 'Candidate information',
                'Complete all applicable details for accurate verification.'),
            _text(_name, 'Full name', required: true),
            _text(_email, 'Email address', type: TextInputType.emailAddress, required: true),
            _text(_mobileNumber, 'Mobile number', type: TextInputType.phone, required: true),
            _text(_position, 'Position / role', required: true),
            _text(_experienceYears, 'Experience (years)', type: TextInputType.number),
            _text(_skills, 'Skills (comma separated)'),
            _text(_education, 'Highest education'),
            _text(_noticePeriodDays, 'Notice period (days)', type: TextInputType.number),
            _text(_currentSalary, 'Current salary', type: TextInputType.number),
            _text(_expectedSalary, 'Expected salary', type: TextInputType.number),

            const Divider(height: 32),
            _sectionHeader(
                Icons.business_center_outlined, 'Employment verification', 'Current & previous company details.'),
            _text(_currentCompany, 'Current company'),
            _text(_previousCompany, 'Previous company'),
            _dateField(_joiningDate, 'Current joining date'),
            _dateField(_relievingDate, 'Previous relieving date'),

            const Divider(height: 32),
            _sectionHeader(Icons.school_outlined, 'Education verification', 'Degree, university, marks.'),
            _text(_degree, 'Degree'),
            _text(_university, 'University'),
            _text(_graduationYear, 'Year'),
            _text(_marks, 'Marks / CGPA'),

            const Divider(height: 32),
            _sectionHeader(Icons.fact_check_outlined, 'Offer letter verification',
                'Upload the offer letter and enter the details printed on it.'),
            _text(_offerCompanyName, 'Company name on offer'),
            _text(_offerCandidateName, 'Candidate name on offer'),
            _text(_offerPosition, 'Position on offer'),
            _text(_offerReferenceNumber, 'Offer reference number'),
            _text(_offerSalary, 'Offered salary'),
            _dateField(_offerDate, 'Offer date'),
            _dateField(_proposedJoiningDate, 'Proposed joining date'),
            _uploadRow(
              'Upload offer letter',
              _c.offerLetterName,
              () => _pickDocument(
                maxMb: 5,
                onPicked: (url, name) => setState(() {
                  _c.offerLetterData = url;
                  _c.offerLetterName = name;
                  _c.offerLetterStatus = 'PENDING';
                }),
              ),
              () => setState(() {
                _c.offerLetterData = null;
                _c.offerLetterName = null;
              }),
            ),

            const Divider(height: 32),
            _sectionHeader(Icons.badge_outlined, 'Identity verification',
                "Enter the candidate's identity numbers and upload supporting documents."),
            _text(_aadhaarNumber, 'Aadhaar number (12 digits)', type: TextInputType.number, maxLength: 12),
            _text(_panNumber, 'PAN number (ABCDE1234F)', maxLength: 10),
            _text(_passportNumber, 'Passport number', maxLength: 12),
            _uploadRow(
              'Upload Aadhaar card',
              _c.aadhaarDocumentName,
              () => _pickDocument(
                maxMb: 4,
                onPicked: (url, name) => setState(() {
                  _c.aadhaarDocumentData = url;
                  _c.aadhaarDocumentName = name;
                  _c.identityStatus = 'PENDING';
                }),
              ),
              () => setState(() {
                _c.aadhaarDocumentData = null;
                _c.aadhaarDocumentName = null;
              }),
            ),
            _uploadRow(
              'Upload PAN card',
              _c.panDocumentName,
              () => _pickDocument(
                maxMb: 4,
                onPicked: (url, name) => setState(() {
                  _c.panDocumentData = url;
                  _c.panDocumentName = name;
                  _c.identityStatus = 'PENDING';
                }),
              ),
              () => setState(() {
                _c.panDocumentData = null;
                _c.panDocumentName = null;
              }),
            ),
            _uploadRow(
              'Upload passport',
              _c.passportDocumentName,
              () => _pickDocument(
                maxMb: 4,
                onPicked: (url, name) => setState(() {
                  _c.passportDocumentData = url;
                  _c.passportDocumentName = name;
                  _c.identityStatus = 'PENDING';
                }),
              ),
              () => setState(() {
                _c.passportDocumentData = null;
                _c.passportDocumentName = null;
              }),
            ),

            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving…' : 'Save candidate'),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
