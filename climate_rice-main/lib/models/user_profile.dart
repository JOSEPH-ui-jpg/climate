class UserProfile {
  final String displayName;
  final String municipality;
  final String province;

  const UserProfile({
    required this.displayName,
    required this.municipality,
    required this.province,
  });

  String get locationLabel => '📍 $municipality, $province';

  Map<String, dynamic> toJson() => {
        'displayName': displayName,
        'municipality': municipality,
        'province': province,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        displayName: json['displayName'] as String,
        municipality: json['municipality'] as String,
        province: json['province'] as String,
      );

  static const defaults = UserProfile(
    displayName: 'Farmer',
    municipality: 'Tacloban City',
    province: 'Leyte',
  );
}
