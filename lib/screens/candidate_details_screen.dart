import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../models/candidate.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ui.dart';

class CandidateDetailsScreen extends StatefulWidget {
  final String id;
  const CandidateDetailsScreen({super.key, required this.id});

  @override
  State<CandidateDetailsScreen> createState() => _CandidateDetailsScreenState();
}

class _CandidateDetailsScreenState extends State<CandidateDetailsScreen> with SingleTickerProviderStateMixin {
  Candidate? _c;
  String? _error;
  bool _hiring = false;
  late TabController _tabController;

  static const _tabs = ['Overview', 'Profile', 'Employment', 'Education', 'Identity', 'Offer', 'Documents', 'Activity'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _tabs.length, vsync: this);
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
      final data = await ApiService.instance.candidate(widget.id);
      if (mounted) setState(() => _c = Candidate.fromJson(data));
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = '$e';
          _c = null;
        });
      }
    }
  }

  Future<void> _hire() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hire Candidate'),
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
      await ApiService.instance.hire(widget.id);
      await _load();
    } catch (e) {
      _snack('Unable to hire candidate: $e');
    } finally {
      if (mounted) setState(() => _hiring = false);
    }
  }

  Future<void> _downloadReport() async {
    try {
      await ApiService.instance.report(widget.id);
      _snack('Report generated. Check your backend download endpoint / share flow.');
    } catch (e) {
      _snack('Unable to download report: $e');
    }
  }

  void _snack(String msg) {
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _verify(String target, String status) async {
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
    await ApiService.instance.verify(widget.id, body);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Candidate Details')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.error_outline, color: AppColors.danger, size: 40),
              const SizedBox(height: 10),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 14),
              ElevatedButton(onPressed: _load, child: const Text('Try Again')),
            ]),
          ),
        ),
      );
    }
    if (_c == null) return const Scaffold(body: AppLoader());

    final c = _c!;
    final user = context.watch<AuthProvider>().user;
    final canModify = user?.role == 'ADMIN' || c.createdByUserId == user?.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(c.name),
        actions: [
          IconButton(icon: const Icon(Icons.download_outlined), tooltip: 'Download Report', onPressed: _downloadReport),
          if (canModify)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              tooltip: 'Edit',
              onPressed: () => context.push('/app/candidates/${widget.id}/edit').then((_) => _load()),
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.white,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
        ),
      ),
      body: Column(
        children: [
          _headerCard(c),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _overviewTab(c),
                _profileTab(c),
                _verificationTab('Employment Verification', Icons.business_center_outlined, c.employmentStatus, {
                  'Current Company': c.data['currentCompany'],
                  'Previous Company': c.data['previousCompany'],
                  'Joining Date': c.data['joiningDate'],
                  'Relieving Date': c.data['relievingDate'],
                }, 'employment'),
                _verificationTab('Education Verification', Icons.school_outlined, c.educationStatus, {
                  'Degree': c.data['degree'],
                  'University': c.data['university'],
                  'Graduation Year': c.data['graduationYear'],
                  'Marks': c.data['marks'],
                }, 'education'),
                _identityTab(c),
                _offerTab(c),
                _documentsTab(c),
                _activityTab(c),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: c.hiringStatus == 'HIRED'
              ? Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: AppColors.success.withOpacity(0.12), borderRadius: BorderRadius.circular(10)),
                  child: const Text('✓ Hired', style: TextStyle(color: AppColors.successDark, fontWeight: FontWeight.w700)),
                )
              : ElevatedButton.icon(
                  onPressed: _hiring ? null : _hire,
                  icon: const Icon(Icons.how_to_reg_outlined),
                  label: Text(_hiring ? 'Hiring…' : 'Hire Candidate'),
                ),
        ),
      ),
    );
  }

  Widget _headerCard(Candidate c) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Row(
        children: [
          DataUrlAvatar(dataUrl: c.photoData, fallbackText: c.name, size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(child: Text(c.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
                  StatusBadge(value: '${c.riskLevel} RISK'),
                ]),
                Text(c.position, style: const TextStyle(color: AppColors.textMuted, fontSize: 13)),
                const SizedBox(height: 6),
                Wrap(spacing: 12, runSpacing: 4, children: [
                  _miniStat('Trust', '${100 - c.riskScore}/100'),
                  _miniStat('Joining', '${c.joiningProbability}%'),
                  StatusBadge(value: c.verificationStatus),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _miniStat(String label, String value) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        ],
      );

  Widget _overviewTab(Candidate c) {
    final checks = [
      ['Multiple Offers Check', c.activeOffers > 0 ? '${c.activeOffers} active offer(s)' : 'No active offers', c.activeOffers > 0 ? 'PENDING' : 'VERIFIED'],
      ['Employment Verification', 'Employment details review', c.employmentStatus],
      ['Education Verification', 'Education details review', c.educationStatus],
      ['Identity Verification', 'Identity details review', c.identityStatus],
      ['Offer Letter Verification', ('${c.data['offerLetterData'] ?? ''}').isEmpty ? 'Offer letter not uploaded' : 'Offer letter review', c.offerLetterStatus],
      ['Document Verification', '${c.documents.length} document(s) uploaded', c.verificationStatus],
    ];
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Hiring Trust Score', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('${100 - c.riskScore}/100', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.primary)),
              const SizedBox(height: 6),
              StatusBadge(value: '${c.riskLevel} RISK'),
              const SizedBox(height: 8),
              Text(c.aiReason ?? 'Candidate risk and verification summary.', style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
            ],
          ),
        ),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Joining Probability', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('${c.joiningProbability}%', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.success)),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(value: (c.joiningProbability / 100).clamp(0, 1).toDouble(), minHeight: 8, backgroundColor: AppColors.border, color: AppColors.success),
              ),
              const SizedBox(height: 10),
              Text('Notice Period: ${c.noticePeriodDays} days', style: const TextStyle(fontSize: 12.5)),
              Text(c.activeOffers > 0 ? 'Competing offers detected' : 'No active competing offers', style: const TextStyle(fontSize: 12.5)),
              Text(c.employmentGapMonths > 3 ? 'Employment gap needs review' : 'Stable employment history', style: const TextStyle(fontSize: 12.5)),
              Text('Candidate Interest: ${c.candidateInterest}%', style: const TextStyle(fontSize: 12.5)),
            ],
          ),
        ),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('CrossCheck Report', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
              const Text('Complete candidate verification summary', style: TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
              const SizedBox(height: 10),
              ...checks.map((row) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(row[0]!, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              Text(row[1]!, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                            ],
                          ),
                        ),
                        StatusBadge(value: row[2]),
                      ],
                    ),
                  )),
              const Divider(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.psychology_outlined, color: AppColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('AI Recommendation', style: TextStyle(fontWeight: FontWeight.w700)),
                        Text('${c.aiRecommendation ?? ''}. ${c.aiReason ?? ''}', style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _profileTab(Candidate c) {
    final hidden = {'photoData', 'photoFileName', 'aadhaarDocumentData', 'panDocumentData', 'passportDocumentData', 'offerLetterData', 'documents', 'activities'};
    final entries = c.data.entries.where((e) => !hidden.contains(e.key) && e.value != null && '${e.value}'.isNotEmpty).toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          child: Wrap(
            runSpacing: 12,
            children: entries.map((e) {
              return SizedBox(
                width: MediaQuery.of(context).size.width / 2 - 40,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_labelCase(e.key), style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
                    Text('${e.value}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  String _labelCase(String key) {
    final withSpaces = key.replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m[1]}');
    return withSpaces[0].toUpperCase() + withSpaces.substring(1);
  }

  Widget _verificationTab(String title, IconData icon, String status, Map<String, dynamic> info, String target) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [Icon(icon, color: AppColors.primary), const SizedBox(width: 8), Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15))]),
              const SizedBox(height: 12),
              ...info.entries.where((e) => e.value != null && '${e.value}'.isNotEmpty).map((e) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(children: [
                      SizedBox(width: 140, child: Text(e.key, style: const TextStyle(fontSize: 12.5, color: AppColors.textMuted))),
                      Expanded(child: Text('${e.value}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
                    ]),
                  )),
              const SizedBox(height: 14),
              _verifyButtons(target),
            ],
          ),
        ),
      ],
    );
  }

  Widget _verifyButtons(String target) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ElevatedButton(onPressed: () => _verify(target, 'VERIFIED'), child: const Text('Mark Verified')),
        OutlinedButton(onPressed: () => _verify(target, 'PENDING'), child: const Text('Mark Pending')),
        OutlinedButton(
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger)),
          onPressed: () => _verify(target, 'FAILED'),
          child: const Text('Mark Failed'),
        ),
      ],
    );
  }

  Widget _identityTab(Candidate c) {
    String mask(String? v, String type) {
      if (v == null || v.isEmpty) return 'Not Provided';
      if (type == 'aadhaar') return 'XXXX XXXX ${v.substring(v.length - 4)}';
      if (type == 'pan') return '${v.substring(0, 3)}****${v.substring(v.length - 3)}';
      return '${v.substring(0, 2)}*****${v.substring(v.length - 2)}';
    }

    Widget card(String title, String number, String? name) => SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text('Document Number', style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
              Text(number, style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              const Text('Uploaded Proof', style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
              Text(name?.isNotEmpty == true ? name! : 'Not Uploaded', style: const TextStyle(fontSize: 12.5)),
            ],
          ),
        );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [const Expanded(child: Text('Identity Verification', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15))), StatusBadge(value: c.identityStatus)]),
        const SizedBox(height: 8),
        card('Aadhaar Card', mask(c.data['aadhaarNumber'], 'aadhaar'), c.data['aadhaarDocumentName']),
        card('PAN Card', mask(c.data['panNumber'], 'pan'), c.data['panDocumentName']),
        card('Passport', mask(c.data['passportNumber'], 'passport'), c.data['passportDocumentName']),
        SectionCard(child: _verifyButtons('identity')),
      ],
    );
  }

  Widget _offerTab(Candidate c) {
    final remarks = TextEditingController(text: c.data['offerVerificationRemarks'] ?? '');
    final comparisons = [
      ['Candidate Name', c.data['name'], c.data['offerCandidateName']],
      ['Position', c.data['position'], c.data['offerPosition']],
      ['Company Name', c.data['currentCompany'], c.data['offerCompanyName']],
    ];

    Future<void> runOfferVerify(String status) async {
      try {
        await ApiService.instance.verifyOffer(widget.id, {'status': status, 'remarks': remarks.text});
        _load();
      } catch (e) {
        _snack('Unable to update offer verification: $e');
      }
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(children: [
          const Expanded(child: Text('Offer Letter Verification', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15))),
          StatusBadge(value: c.offerLetterStatus),
        ]),
        const SizedBox(height: 8),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('File Name', style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
              Text('${c.data['offerLetterName'] ?? 'Not Uploaded'}', style: const TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              const Text('Offer Reference', style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
              Text('${c.data['offerReferenceNumber'] ?? 'Not Provided'}'),
              const SizedBox(height: 8),
              const Text('Offer Date / Proposed Joining', style: TextStyle(fontSize: 10.5, color: AppColors.textMuted)),
              Text('${c.data['offerDate'] ?? '—'}  →  ${c.data['proposedJoiningDate'] ?? '—'}'),
            ],
          ),
        ),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Profile Comparison', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              ...comparisons.map((row) {
                final profile = '${row[1] ?? ''}';
                final offer = '${row[2] ?? ''}';
                final mismatch = profile.isNotEmpty && offer.isNotEmpty && profile.toLowerCase() != offer.toLowerCase();
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(row[0]!, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
                            Text('Profile: ${profile.isEmpty ? "Not Provided" : profile}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                            Text('Offer: ${offer.isEmpty ? "Not Provided" : offer}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                          ],
                        ),
                      ),
                      StatusBadge(value: mismatch ? 'MISMATCH' : 'MATCH'),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Verification Remarks', style: TextStyle(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              TextField(controller: remarks, maxLines: 3, decoration: const InputDecoration(hintText: 'Add review notes or mismatch details')),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                ElevatedButton(onPressed: () => runOfferVerify('VERIFIED'), child: const Text('Mark Verified')),
                OutlinedButton(onPressed: () => runOfferVerify('PENDING'), child: const Text('Mark Pending')),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger)),
                  onPressed: () => runOfferVerify('MISMATCH'),
                  child: const Text('Mismatch'),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.danger, side: const BorderSide(color: AppColors.danger)),
                  onPressed: () => runOfferVerify('FAILED'),
                  child: const Text('Failed'),
                ),
              ]),
            ],
          ),
        ),
      ],
    );
  }

  Widget _documentsTab(Candidate c) {
    String type = 'RESUME';
    File? file;
    return StatefulBuilder(builder: (context, setLocal) {
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Document Verification', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
          const SizedBox(height: 10),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<String>(
                  value: type,
                  items: const ['RESUME', 'AADHAAR', 'PAN', 'PASSPORT', 'EXPERIENCE_LETTER', 'SALARY_SLIP', 'OFFER_LETTER']
                      .map((t) => DropdownMenuItem(value: t, child: Text(t.replaceAll('_', ' '))))
                      .toList(),
                  onChanged: (v) => setLocal(() => type = v ?? 'RESUME'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  icon: const Icon(Icons.attach_file),
                  label: Text(file == null ? 'Choose File' : file!.path.split('/').last, overflow: TextOverflow.ellipsis),
                  onPressed: () async {
                    final result = await FilePicker.platform.pickFiles();
                    if (result?.files.single.path != null) setLocal(() => file = File(result!.files.single.path!));
                  },
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  icon: const Icon(Icons.upload),
                  label: const Text('Upload Document'),
                  onPressed: file == null
                      ? null
                      : () async {
                          try {
                            await ApiService.instance.uploadDocument(widget.id, type, file!);
                            setLocal(() => file = null);
                            _load();
                          } catch (e) {
                            _snack('Unable to upload: $e');
                          }
                        },
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          ...c.documents.map((d) => SectionCard(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${d['type'] ?? ''}'.replaceAll('_', ' '), style: const TextStyle(fontWeight: FontWeight.w700)),
                          Text('${d['fileName'] ?? ''}', style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                    StatusBadge(value: '${d['status'] ?? ''}'),
                  ],
                ),
              )),
          if (c.documents.isEmpty) const EmptyState(text: 'No Documents Uploaded'),
        ],
      );
    });
  }

  Widget _activityTab(Candidate c) {
    if (c.activities.isEmpty) return const EmptyState(text: 'No Activity Recorded');
    return ListView(
      padding: const EdgeInsets.all(16),
      children: c.activities
          .map((a) => SectionCard(
                child: Row(
                  children: [
                    Container(width: 8, height: 8, margin: const EdgeInsets.only(right: 12), decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle)),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_labelCase('${a['action'] ?? ''}'), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                          Text('${a['createdAt'] ?? ''}', style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                  ],
                ),
              ))
          .toList(),
    );
  }
}
