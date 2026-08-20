import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../../models/candidate.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'candidate_form_screen.dart';

class CandidateDetailsScreen extends StatefulWidget {
  final int candidateId;
  const CandidateDetailsScreen({super.key, required this.candidateId});

  @override
  State<CandidateDetailsScreen> createState() => _CandidateDetailsScreenState();
}

class _CandidateDetailsScreenState extends State<CandidateDetailsScreen> with SingleTickerProviderStateMixin {
  final _api = ApiService();
  Candidate? _c;
  String? _error;
  bool _hiring = false;
  late final TabController _tabController = TabController(length: 8, vsync: this);

  static const _tabs = [
    'Overview', 'Profile', 'Employment', 'Education', 'Identity', 'Offer', 'Documents', 'Activity',
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final json = await _api.candidate(widget.candidateId);
      setState(() => _c = Candidate.fromJson(json));
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  Future<void> _hire() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hire candidate'),
        content: Text('Hire ${_c!.name} for ${_c!.position}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Hire')),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _hiring = true);
    try {
      await _api.hire(widget.candidateId);
      await _load();
    } catch (e) {
      _showSnack(e.toString());
    } finally {
      if (mounted) setState(() => _hiring = false);
    }
  }

  Future<void> _downloadReport() async {
    try {
      final bytes = await _api.report(widget.candidateId);
      final dir = await getTemporaryDirectory();
      final safeName = _c!.name.replaceAll(RegExp(r'\s+'), '-');
      final file = File('${dir.path}/CrossCheck-$safeName-Report.pdf');
      await file.writeAsBytes(bytes);
      await OpenFilex.open(file.path);
    } catch (e) {
      _showSnack(e.toString());
    }
  }

  Future<void> _openDataUrl(String? dataUrl, String? name) async {
    if (dataUrl == null || !dataUrl.contains(',')) {
      _showSnack('No file uploaded.');
      return;
    }
    try {
      final bytes = base64Decode(dataUrl.split(',').last);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/${name ?? 'document'}');
      await file.writeAsBytes(bytes);
      await OpenFilex.open(file.path);
    } catch (e) {
      _showSnack('Unable to open document.');
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _runVerify(String target, String status) async {
    final c = _c!;
    final body = {
      'employmentStatus': c.employmentStatus,
      'educationStatus': c.educationStatus,
      'identityStatus': c.identityStatus,
      'verificationStatus': c.verificationStatus,
    };
    body['${target}Status'] = status;
    final values = [body['employmentStatus'], body['educationStatus'], body['identityStatus']];
    body['verificationStatus'] = values.every((v) => v == 'VERIFIED')
        ? 'VERIFIED'
        : values.any((v) => v == 'FAILED')
            ? 'FAILED'
            : 'PENDING';
    try {
      await _api.verify(widget.candidateId, body);
      await _load();
    } catch (e) {
      _showSnack(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Candidate')),
        body: ErrorRetry(message: _error!, onRetry: _load),
      );
    }
    if (_c == null) {
      return const Scaffold(body: LoaderWidget());
    }
    final c = _c!;

    return Scaffold(
      appBar: AppBar(
        title: Text(c.name),
        actions: [
          IconButton(icon: const Icon(Icons.download_outlined), onPressed: _downloadReport),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () async {
              await Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => CandidateFormScreen(candidateId: c.id)));
              _load();
            },
          ),
        ],
        bottom: TabBar(controller: _tabController, isScrollable: true, tabs: _tabs.map((t) => Tab(text: t)).toList()),
      ),
      floatingActionButton: c.hiringStatus == 'HIRED'
          ? null
          : FloatingActionButton.extended(
              onPressed: _hiring ? null : _hire,
              icon: const Icon(Icons.check_circle_outline),
              label: Text(_hiring ? 'Hiring…' : 'Hire candidate'),
            ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: TabBarView(
          controller: _tabController,
          children: [
            _overviewTab(c),
            _infoTab({
              'Name': c.name, 'Email': c.email, 'Mobile': c.mobileNumber, 'Position': c.position,
              'Experience (yrs)': c.experienceYears, 'Skills': c.skills, 'Education': c.education,
              'Notice period (days)': c.noticePeriodDays, 'Current salary': c.currentSalary,
              'Expected salary': c.expectedSalary,
            }),
            _verificationTab('Employment', c.employmentStatus, {
              'Current company': c.currentCompany, 'Previous company': c.previousCompany,
              'Joining date': c.joiningDate ?? '—', 'Relieving date': c.relievingDate ?? '—',
              'Employment gap (months)': c.employmentGapMonths,
            }, 'employment'),
            _verificationTab('Education', c.educationStatus, {
              'Degree': c.degree, 'University': c.university, 'Graduation year': c.graduationYear,
              'Marks': c.marks,
            }, 'education'),
            _identityTab(c),
            _offerTab(c),
            _documentsTab(c),
            _activityTab(c),
          ],
        ),
      ),
    );
  }

  Widget _overviewTab(Candidate c) {
    final trust = c.displayTrustScore.toInt();
    final checks = [
      ('Multiple offers check', c.activeOffers > 0 ? '${c.activeOffers} active offer(s)' : 'No active offers',
          c.activeOffers > 0 ? 'PENDING' : 'VERIFIED'),
      ('Employment verification',
          c.employmentStatus == 'VERIFIED' ? 'Employment details verified' : 'Employment review required',
          c.employmentStatus),
      ('Education verification',
          c.educationStatus == 'VERIFIED' ? 'Education details verified' : 'Education review required',
          c.educationStatus),
      ('Identity verification',
          c.identityStatus == 'VERIFIED' ? 'Identity verified' : 'Identity review required', c.identityStatus),
      ('Offer letter verification',
          c.offerLetterData == null
              ? 'Offer letter not uploaded'
              : (c.offerLetterStatus == 'VERIFIED' ? 'Offer letter reviewed and verified' : 'Offer letter review required'),
          c.offerLetterStatus),
      ('Document verification',
          c.documents.isNotEmpty
              ? '${c.documents.where((d) => d.status == 'VERIFIED').length} of ${c.documents.length} verified'
              : 'No documents uploaded',
          c.verificationStatus),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.primary.withOpacity(0.15),
                      backgroundImage: (c.photoData != null && c.photoData!.contains(','))
                          ? MemoryImage(base64Decode(c.photoData!.split(',').last))
                          : null,
                      child: c.photoData == null
                          ? Text(c.name.isNotEmpty ? c.name[0].toUpperCase() : '?',
                              style: const TextStyle(fontSize: 22, color: AppColors.primary))
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Text(c.position, style: TextStyle(color: Colors.grey[700])),
                        ],
                      ),
                    ),
                    StatusBadge(value: '${c.riskLevel} RISK'),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _statCol('Trust score', '$trust/100'),
                    _statCol('Joining probability', '${c.joiningProbability}%'),
                    Column(children: [const Text('Verification', style: TextStyle(fontSize: 12, color: Colors.grey)), StatusBadge(value: c.verificationStatus)]),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('CrossCheck report', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 12),
                ...checks.map((check) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(check.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                                Text(check.$2, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                              ],
                            ),
                          ),
                          StatusBadge(value: check.$3),
                        ],
                      ),
                    )),
                if (c.aiRecommendation != null) ...[
                  const Divider(height: 24),
                  Row(
                    children: [
                      const Icon(Icons.psychology_outlined, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('AI recommendation', style: TextStyle(fontWeight: FontWeight.bold)),
                            Text('${c.aiRecommendation}. ${c.aiReason ?? ''}'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _statCol(String label, String value) => Column(
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      );

  Widget _infoTab(Map<String, dynamic> data) {
    final entries = data.entries.where((e) => e.value != null && '${e.value}'.isNotEmpty).toList();
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      separatorBuilder: (_, __) => const Divider(height: 20),
      itemBuilder: (context, i) {
        final e = entries[i];
        return Row(
          children: [
            Expanded(child: Text(e.key, style: TextStyle(color: Colors.grey[600]))),
            Expanded(child: Text('${e.value}', style: const TextStyle(fontWeight: FontWeight.w600), textAlign: TextAlign.end)),
          ],
        );
      },
    );
  }

  Widget _verificationTab(String title, String status, Map<String, dynamic> data, String target) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('$title verification', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            StatusBadge(value: status),
          ],
        ),
        const SizedBox(height: 12),
        ...data.entries.where((e) => '${e.value}'.isNotEmpty && e.value != null).map((e) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Expanded(child: Text(e.key, style: TextStyle(color: Colors.grey[600]))),
                  Expanded(child: Text('${e.value}', textAlign: TextAlign.end)),
                ],
              ),
            )),
        const SizedBox(height: 16),
        _verifyButtons(target),
      ],
    );
  }

  Widget _verifyButtons(String target) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ElevatedButton(onPressed: () => _runVerify(target, 'VERIFIED'), child: const Text('Mark verified')),
        OutlinedButton(onPressed: () => _runVerify(target, 'PENDING'), child: const Text('Mark pending')),
        OutlinedButton(
          onPressed: () => _runVerify(target, 'FAILED'),
          style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('Mark failed'),
        ),
      ],
    );
  }

  String _mask(String? v, String type) {
    if (v == null || v.isEmpty) return 'Not provided';
    if (type == 'aadhaar') return 'XXXX XXXX ${v.substring(v.length - 4)}';
    if (type == 'pan') return '${v.substring(0, 3)}****${v.substring(v.length - 3)}';
    return '${v.substring(0, 2)}*****${v.substring(v.length - 2)}';
  }

  Widget _identityCard(String title, String number, String? fileName, String? data) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Document number', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            Text(number, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 6),
            Text('Uploaded proof', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            Text(fileName ?? 'Not uploaded'),
            if (data != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => _openDataUrl(data, fileName),
                icon: const Icon(Icons.visibility_outlined, size: 16),
                label: const Text('View document'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _identityTab(Candidate c) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Identity verification', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            StatusBadge(value: c.identityStatus),
          ],
        ),
        const SizedBox(height: 12),
        _identityCard('Aadhaar card', _mask(c.aadhaarNumber, 'aadhaar'), c.aadhaarDocumentName, c.aadhaarDocumentData),
        const SizedBox(height: 10),
        _identityCard('PAN card', _mask(c.panNumber, 'pan'), c.panDocumentName, c.panDocumentData),
        const SizedBox(height: 10),
        _identityCard('Passport', _mask(c.passportNumber, 'passport'), c.passportDocumentName, c.passportDocumentData),
        const SizedBox(height: 16),
        _verifyButtons('identity'),
      ],
    );
  }

  Widget _offerTab(Candidate c) {
    final remarksController = TextEditingController(text: c.offerVerificationRemarks);
    final hasOffer = c.offerLetterData != null && c.offerLetterName != null;

    Future<void> run(String status) async {
      if (status != 'PENDING' && !hasOffer) {
        _showSnack('Upload and save the offer letter before selecting a verification result.');
        return;
      }
      try {
        await _api.verifyOffer(c.id!, {'status': status, 'remarks': remarksController.text.trim()});
        _showSnack('Offer letter status updated to $status.');
        await _load();
      } catch (e) {
        _showSnack(e.toString());
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Offer letter verification', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            StatusBadge(value: c.offerLetterStatus),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('File: ${c.offerLetterName ?? 'Not uploaded'}'),
                Text('Reference: ${c.offerReferenceNumber.isEmpty ? 'Not provided' : c.offerReferenceNumber}'),
                Text('Offer date: ${c.offerDate ?? 'Not provided'}'),
                Text('Proposed joining: ${c.proposedJoiningDate ?? 'Not provided'}'),
                Text('Offered salary: ${c.offerSalary.isEmpty ? 'Not provided' : c.offerSalary}'),
                if (hasOffer)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: OutlinedButton.icon(
                      onPressed: () => _openDataUrl(c.offerLetterData, c.offerLetterName),
                      icon: const Icon(Icons.visibility_outlined, size: 16),
                      label: const Text('View offer letter'),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('Profile comparison', style: const TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        ..._compareRows([
          ('Candidate name', c.name, c.offerCandidateName),
          ('Position', c.position, c.offerPosition),
          ('Company name', c.currentCompany, c.offerCompanyName),
        ]),
        const SizedBox(height: 12),
        TextField(
          controller: remarksController,
          maxLines: 3,
          decoration: const InputDecoration(
              labelText: 'Verification remarks', hintText: 'Add review notes or mismatch details'),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ElevatedButton(onPressed: hasOffer ? () => run('VERIFIED') : null, child: const Text('Mark verified')),
            OutlinedButton(onPressed: () => run('PENDING'), child: const Text('Mark pending')),
            OutlinedButton(
              onPressed: hasOffer ? () => run('MISMATCH') : null,
              style: OutlinedButton.styleFrom(foregroundColor: Colors.orange),
              child: const Text('Mark mismatch'),
            ),
            OutlinedButton(
              onPressed: hasOffer ? () => run('FAILED') : null,
              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Mark failed'),
            ),
          ],
        ),
        if (!hasOffer)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('Upload the offer letter in Edit candidate first.', style: TextStyle(color: Colors.grey[600])),
          ),
      ],
    );
  }

  List<Widget> _compareRows(List<(String, String, String)> rows) {
    return rows.map((r) {
      final mismatch = r.$2.isNotEmpty && r.$3.isNotEmpty && r.$2.trim().toLowerCase() != r.$3.trim().toLowerCase();
      return Card(
        margin: const EdgeInsets.only(bottom: 8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text('Profile: ${r.$2.isEmpty ? 'Not provided' : r.$2}', style: const TextStyle(fontSize: 12)),
                    Text('Offer: ${r.$3.isEmpty ? 'Not provided' : r.$3}', style: const TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              StatusBadge(value: mismatch ? 'MISMATCH' : 'MATCH'),
            ],
          ),
        ),
      );
    }).toList();
  }

  final List<String> _documentTypes = const [
    'RESUME', 'AADHAAR', 'PAN', 'PASSPORT', 'EXPERIENCE_LETTER', 'SALARY_SLIP', 'OFFER_LETTER',
  ];

  Widget _documentsTab(Candidate c) {
    String selectedType = _documentTypes.first;
    return StatefulBuilder(builder: (context, setLocalState) {
      Future<void> pickAndUpload() async {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png', 'webp'],
          withData: true,
        );
        if (result == null || result.files.isEmpty || result.files.first.bytes == null) return;
        final file = result.files.first;
        try {
          await _api.upload(c.id!, selectedType, file.bytes!, file.name);
          _showSnack('Document uploaded.');
          await _load();
        } catch (e) {
          _showSnack(e.toString());
        }
      }

      Future<void> verifyDoc(int? docId, String status) async {
        if (docId == null) return;
        try {
          await _api.verifyDocument(c.id!, docId, status);
          _showSnack('Document marked ${status.toLowerCase()}.');
          await _load();
        } catch (e) {
          _showSnack(e.toString());
        }
      }

      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Document verification', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          Text('Uploaded files remain pending until HR or Admin reviews them.',
              style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: selectedType,
                  items: _documentTypes
                      .map((t) => DropdownMenuItem(value: t, child: Text(t.replaceAll('_', ' '))))
                      .toList(),
                  onChanged: (v) => setLocalState(() => selectedType = v ?? selectedType),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: pickAndUpload,
                icon: const Icon(Icons.upload_file, size: 18),
                label: const Text('Upload'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (c.documents.isEmpty) const EmptyWidget(text: 'No documents uploaded yet'),
          ...c.documents.map((d) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(d.type.replaceAll('_', ' '), style: const TextStyle(fontWeight: FontWeight.w600)),
                          StatusBadge(value: d.status),
                        ],
                      ),
                      Text(d.fileName, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: [
                          OutlinedButton(onPressed: () => verifyDoc(d.id, 'VERIFIED'), child: const Text('Verify')),
                          OutlinedButton(
                              style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                              onPressed: () => verifyDoc(d.id, 'REJECTED'),
                              child: const Text('Reject')),
                          OutlinedButton(onPressed: () => verifyDoc(d.id, 'PENDING'), child: const Text('Pending')),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
        ],
      );
    });
  }

  Widget _activityTab(Candidate c) {
    if (c.activities.isEmpty) return const EmptyWidget(text: 'No activity recorded yet');
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: c.activities.length,
      itemBuilder: (context, i) {
        final a = c.activities[i];
        return ListTile(
          leading: const Icon(Icons.circle, size: 10, color: AppColors.primary),
          title: Text(a.action.replaceAll('_', ' ')),
          subtitle: Text(a.createdAt),
        );
      },
    );
  }
}
