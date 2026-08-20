/// Candidate model mirrors the CrossCheck backend candidate JSON shape.
/// A backing map is used (like the original React form state) so every
/// field the backend returns/accepts round-trips without being lost.
class Candidate {
  final Map<String, dynamic> data;

  Candidate(this.data);

  factory Candidate.fromJson(Map<String, dynamic> json) => Candidate(Map<String, dynamic>.from(json));

  factory Candidate.empty() => Candidate({
        'name': '',
        'photoData': '',
        'photoFileName': '',
        'email': '',
        'mobileNumber': '',
        'position': '',
        'experienceYears': 0,
        'skills': '',
        'education': '',
        'currentCompany': '',
        'previousCompany': '',
        'noticePeriodDays': 30,
        'expectedSalary': 0,
        'currentSalary': 0,
        'degree': '',
        'university': '',
        'graduationYear': '',
        'marks': '',
        'joiningDate': '',
        'relievingDate': '',
        'candidateInterest': 80,
        'interviewFeedback': 80,
        'previousAcceptanceRate': 75,
        'aadhaarNumber': '',
        'panNumber': '',
        'passportNumber': '',
        'aadhaarDocumentData': '',
        'aadhaarDocumentName': '',
        'panDocumentData': '',
        'panDocumentName': '',
        'passportDocumentData': '',
        'passportDocumentName': '',
        'identityStatus': 'PENDING',
        'offerCompanyName': '',
        'offerCandidateName': '',
        'offerPosition': '',
        'offerReferenceNumber': '',
        'offerSalary': '',
        'offerDate': '',
        'proposedJoiningDate': '',
        'offerLetterData': '',
        'offerLetterName': '',
        'offerLetterStatus': 'PENDING',
        'offerVerificationRemarks': '',
      });

  Map<String, dynamic> toJson() => data;

  dynamic operator [](String key) => data[key];
  void operator []=(String key, dynamic value) => data[key] = value;

  static num _asNum(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v;
    if (v is String) return num.tryParse(v) ?? 0;
    return 0;
  }

  int? get id => data['id'] is int ? data['id'] : int.tryParse('${data['id'] ?? ''}');
  String get name => data['name']?.toString() ?? '';
  String get email => data['email']?.toString() ?? '';
  String get mobileNumber => data['mobileNumber']?.toString() ?? '';
  String get position => data['position']?.toString() ?? '';
  String get currentCompany => data['currentCompany']?.toString() ?? '';
  String get photoData => data['photoData']?.toString() ?? '';
  num get experienceYears => _asNum(data['experienceYears']);
  num get noticePeriodDays => _asNum(data['noticePeriodDays']);
  num get riskScore => _asNum(data['riskScore']);
  String get riskLevel => data['riskLevel']?.toString() ?? 'LOW';
  num get joiningProbability => _asNum(data['joiningProbability']);
  String get hiringStatus => data['hiringStatus']?.toString() ?? 'NOT HIRED';
  String get verificationStatus => data['verificationStatus']?.toString() ?? 'PENDING';
  String get employmentStatus => data['employmentStatus']?.toString() ?? 'PENDING';
  String get educationStatus => data['educationStatus']?.toString() ?? 'PENDING';
  String get identityStatus => data['identityStatus']?.toString() ?? 'PENDING';
  String get offerLetterStatus => data['offerLetterStatus']?.toString() ?? 'PENDING';
  num get activeOffers => _asNum(data['activeOffers']);
  num get employmentGapMonths => _asNum(data['employmentGapMonths']);
  num get candidateInterest => _asNum(data['candidateInterest']);
  String? get aiRecommendation => data['aiRecommendation']?.toString();
  String? get aiReason => data['aiReason']?.toString();
  int? get createdByUserId => data['createdByUserId'] is int
      ? data['createdByUserId']
      : int.tryParse('${data['createdByUserId'] ?? ''}');

  List<Map<String, dynamic>> get documents =>
      (data['documents'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
  List<Map<String, dynamic>> get activities =>
      (data['activities'] as List? ?? []).map((e) => Map<String, dynamic>.from(e)).toList();
}
