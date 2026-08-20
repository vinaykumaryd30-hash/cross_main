class AppUser {
  final int? id;
  final String name;
  final String email;
  final String role; // ADMIN, HR, RECRUITER
  final String? phone;
  final String? designation;
  final String? photoDataUrl;

  AppUser({
    this.id,
    required this.name,
    required this.email,
    required this.role,
    this.phone,
    this.designation,
    this.photoDataUrl,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
        id: json['id'] is int ? json['id'] : int.tryParse('${json['id']}'),
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        role: json['role'] ?? 'RECRUITER',
        phone: json['phone'],
        designation: json['designation'],
        photoDataUrl: json['photoDataUrl'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'phone': phone,
        'designation': designation,
        'photoDataUrl': photoDataUrl,
      };

  AppUser copyWith({
    String? name,
    String? phone,
    String? designation,
    String? photoDataUrl,
  }) =>
      AppUser(
        id: id,
        name: name ?? this.name,
        email: email,
        role: role,
        phone: phone ?? this.phone,
        designation: designation ?? this.designation,
        photoDataUrl: photoDataUrl ?? this.photoDataUrl,
      );
}
