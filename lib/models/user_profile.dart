class UserProfile {
  final String uid;
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String? classId;
  final bool isRegistered;
  final bool emailVerified;
  final int quizCompletedCount;
  final DateTime createdAt;

  const UserProfile({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    this.classId,
    required this.isRegistered,
    required this.emailVerified,
    required this.quizCompletedCount,
    required this.createdAt,
  });

  UserProfile copyWith({
    String? classId,
    bool? isRegistered,
    bool? emailVerified,
    int? quizCompletedCount,
  }) =>
      UserProfile(
        uid: uid,
        firstName: firstName,
        lastName: lastName,
        email: email,
        phone: phone,
        classId: classId ?? this.classId,
        isRegistered: isRegistered ?? this.isRegistered,
        emailVerified: emailVerified ?? this.emailVerified,
        quizCompletedCount: quizCompletedCount ?? this.quizCompletedCount,
        createdAt: createdAt,
      );

  Map<String, dynamic> toMap() => {
        'uid': uid,
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
        'phone': phone,
        'classId': classId,
        'isRegistered': isRegistered,
        'emailVerified': emailVerified,
        'quizCompletedCount': quizCompletedCount,
        'createdAt': createdAt.millisecondsSinceEpoch,
      };

  factory UserProfile.fromMap(Map<String, dynamic> m) => UserProfile(
        uid: m['uid'] as String,
        firstName: m['firstName'] as String? ?? '',
        lastName: m['lastName'] as String? ?? '',
        email: m['email'] as String? ?? '',
        phone: m['phone'] as String? ?? '',
        classId: m['classId'] as String?,
        isRegistered: m['isRegistered'] as bool? ?? false,
        emailVerified: m['emailVerified'] as bool? ?? false,
        quizCompletedCount: m['quizCompletedCount'] as int? ?? 0,
        createdAt: DateTime.fromMillisecondsSinceEpoch(
            m['createdAt'] as int? ?? 0),
      );
}
