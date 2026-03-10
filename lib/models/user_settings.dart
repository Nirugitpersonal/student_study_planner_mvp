class UserSettings {
  final int dailyStudyTargetMinutes;
  final int preferredStudyStartHour;
  final int preferredStudyEndHour;
  final bool notificationsEnabled;

  const UserSettings({
    required this.dailyStudyTargetMinutes,
    required this.preferredStudyStartHour,
    required this.preferredStudyEndHour,
    required this.notificationsEnabled,
  });

  factory UserSettings.defaults() {
    return const UserSettings(
      dailyStudyTargetMinutes: 120,
      preferredStudyStartHour: 18,
      preferredStudyEndHour: 21,
      notificationsEnabled: true,
    );
  }

  factory UserSettings.fromMap(Map<String, dynamic> map) {
    return UserSettings(
      dailyStudyTargetMinutes: (map['dailyStudyTargetMinutes'] as num?)?.toInt() ?? 120,
      preferredStudyStartHour: (map['preferredStudyStartHour'] as num?)?.toInt() ?? 18,
      preferredStudyEndHour: (map['preferredStudyEndHour'] as num?)?.toInt() ?? 21,
      notificationsEnabled: map['notificationsEnabled'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'dailyStudyTargetMinutes': dailyStudyTargetMinutes,
      'preferredStudyStartHour': preferredStudyStartHour,
      'preferredStudyEndHour': preferredStudyEndHour,
      'notificationsEnabled': notificationsEnabled,
    };
  }
}
