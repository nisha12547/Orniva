/// Local user profile and app preferences persisted via SharedPreferences.
class UserPreferences {
  const UserPreferences({
    this.displayName = 'ORNIVA Artisan',
    this.bio = 'Offline Heritage Learner & Designer',
    this.preferredRegion = 'Rajasthan',
    this.profileImagePath,
    this.fontScale = 1.0,
    this.useClassicSerif = true,
    this.notifyDailyTip = true,
    this.notifyQuizReminder = false,
    this.notifyCollectionNotes = true,
  });

  final String displayName;
  final String bio;
  final String preferredRegion;
  final String? profileImagePath;
  final double fontScale;
  final bool useClassicSerif;
  final bool notifyDailyTip;
  final bool notifyQuizReminder;
  final bool notifyCollectionNotes;

  UserPreferences copyWith({
    String? displayName,
    String? bio,
    String? preferredRegion,
    String? profileImagePath,
    bool clearProfileImage = false,
    double? fontScale,
    bool? useClassicSerif,
    bool? notifyDailyTip,
    bool? notifyQuizReminder,
    bool? notifyCollectionNotes,
  }) {
    return UserPreferences(
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      preferredRegion: preferredRegion ?? this.preferredRegion,
      profileImagePath:
          clearProfileImage ? null : (profileImagePath ?? this.profileImagePath),
      fontScale: (fontScale ?? this.fontScale).clamp(0.85, 1.3),
      useClassicSerif: useClassicSerif ?? this.useClassicSerif,
      notifyDailyTip: notifyDailyTip ?? this.notifyDailyTip,
      notifyQuizReminder: notifyQuizReminder ?? this.notifyQuizReminder,
      notifyCollectionNotes: notifyCollectionNotes ?? this.notifyCollectionNotes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'displayName': displayName,
      'bio': bio,
      'preferredRegion': preferredRegion,
      'profileImagePath': profileImagePath,
      'fontScale': fontScale,
      'useClassicSerif': useClassicSerif,
      'notifyDailyTip': notifyDailyTip,
      'notifyQuizReminder': notifyQuizReminder,
      'notifyCollectionNotes': notifyCollectionNotes,
    };
  }

  factory UserPreferences.fromJson(Map<String, dynamic> json) {
    return UserPreferences(
      displayName: json['displayName'] as String? ?? 'ORNIVA Artisan',
      bio: json['bio'] as String? ?? 'Offline Heritage Learner & Designer',
      preferredRegion: json['preferredRegion'] as String? ?? 'Rajasthan',
      profileImagePath: json['profileImagePath'] as String?,
      fontScale: ((json['fontScale'] as num?)?.toDouble() ?? 1.0).clamp(0.85, 1.3),
      useClassicSerif: json['useClassicSerif'] as bool? ?? true,
      notifyDailyTip: json['notifyDailyTip'] as bool? ?? true,
      notifyQuizReminder: json['notifyQuizReminder'] as bool? ?? false,
      notifyCollectionNotes: json['notifyCollectionNotes'] as bool? ?? true,
    );
  }
}
