class Profile {
  final String name;
  final int age;
  final String bio;
  final String gender;
  final DateTime birthday;

  Profile({
    required this.name,
    required this.age,
    required this.gender,
    required this.birthday,
    required this.bio,
  });

  /// Convert Profile to a Map for storage
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'age': age,
      'gender': gender,
      'brithday': birthday.toIso8601String(),
      'bio': bio,
    };
  }

  /// Create Profile From a Map
  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      name: map['name'],
      age: map['age'],
      gender: map['gender'],
      birthday: DateTime.tryParse(map['birthday'] ?? '') ?? DateTime.now(),
      bio: map['bio'],
    );
  }
}
