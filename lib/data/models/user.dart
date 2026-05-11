class WorkerProfile {
  final String? bio;
  final String? avatarUrl;
  final double  ratingAvg;
  final int     ratingCount;
  final int     ticketsBalance;
  final bool    isVerified;
  final String? verifiedAt;

  WorkerProfile({
    this.bio, this.avatarUrl,
    required this.ratingAvg,
    required this.ratingCount,
    required this.ticketsBalance,
    required this.isVerified,
    this.verifiedAt,
  });

  factory WorkerProfile.fromJson(Map<String, dynamic> j) => WorkerProfile(
    bio:            j['bio'],
    avatarUrl:      j['avatarUrl'],
    ratingAvg:      (j['ratingAvg'] as num?)?.toDouble() ?? 0.0,
    ratingCount:    j['ratingCount'] ?? 0,
    ticketsBalance: j['ticketsBalance'] ?? 0,
    isVerified:     j['isVerified'] ?? false,
    verifiedAt:     j['verifiedAt'],
  );
}

class AppUser {
  final int    id;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String role;
  final bool   emailVerified;
  final bool   phoneVerified;
  final WorkerProfile? workerProfile;

  AppUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.role,
    required this.emailVerified,
    required this.phoneVerified,
    this.workerProfile,
  });

  String get fullName => '$firstName $lastName';

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    id:            j['id'],
    firstName:     j['firstName'] ?? '',
    lastName:      j['lastName']  ?? '',
    email:         j['email']     ?? '',
    phone:         j['phone']     ?? '',
    role:          j['role']      ?? 'worker',
    emailVerified: j['emailVerifiedAt'] != null,
    phoneVerified: j['phoneVerifiedAt'] != null,
    workerProfile: j['workerProfile'] != null
        ? WorkerProfile.fromJson(j['workerProfile'])
        : null,
  );
}
