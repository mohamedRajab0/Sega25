class PlayerAccount {
  String name;
  String email;
  int age;
  String? profilePath;
  Map<String, dynamic> stats;

  PlayerAccount({
    required this.name,
    required this.email,
    required this.age,
    this.profilePath,
    Map<String, dynamic>? stats,
  }) : stats = stats ?? {};

  factory PlayerAccount.fromJson(Map<String, dynamic> json) => PlayerAccount(
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        age: (json['age'] as num?)?.toInt() ?? 0,
        profilePath: json['profilePath'] as String?,
        stats: Map<String, dynamic>.from(json['stats'] as Map? ?? {}),
      );

  Map<String, dynamic> toJson() => {
        'name': name,
        'email': email,
        'age': age,
        'profilePath': profilePath,
        'stats': stats,
      };
}
