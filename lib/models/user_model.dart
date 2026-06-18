class UserModel {
  final String uid;
  final String name;
  final String email;
  final String goal;
  final int streakCount;
  final DateTime? lastWorkoutDate;
  final String? profilePhotoUrl;
  final bool? notificationsEnabled;
  final int? notificationHour;
  final int? notificationMinute;

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.goal,
    required this.streakCount,
    this.lastWorkoutDate,
    this.profilePhotoUrl,
    this.notificationsEnabled,
    this.notificationHour,
    this.notificationMinute,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: (map['uid'] as String?) ?? '',
      name: (map['name'] as String?) ?? '',
      email: (map['email'] as String?) ?? '',
      goal: (map['goal'] as String?) ?? '',
      streakCount: (map['streakCount'] as int?) ?? 0,
      lastWorkoutDate: map['lastWorkoutDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastWorkoutDate'] as int)
          : null,
      profilePhotoUrl: map['profilePhotoUrl'] as String?,
      notificationsEnabled: map['notificationsEnabled'] as bool?,
      notificationHour: map['notificationHour'] as int?,
      notificationMinute: map['notificationMinute'] as int?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'goal': goal,
      'streakCount': streakCount,
      'lastWorkoutDate': lastWorkoutDate?.millisecondsSinceEpoch,
      'profilePhotoUrl': profilePhotoUrl,
      'notificationsEnabled': notificationsEnabled,
      'notificationHour': notificationHour,
      'notificationMinute': notificationMinute,
    };
  }

  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? goal,
    int? streakCount,
    DateTime? lastWorkoutDate,
    String? profilePhotoUrl,
    bool? notificationsEnabled,
    int? notificationHour,
    int? notificationMinute,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      goal: goal ?? this.goal,
      streakCount: streakCount ?? this.streakCount,
      lastWorkoutDate: lastWorkoutDate ?? this.lastWorkoutDate,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationHour: notificationHour ?? this.notificationHour,
      notificationMinute: notificationMinute ?? this.notificationMinute,
    );
  }
}
