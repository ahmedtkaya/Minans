class UserModel {
  final String uid; // backend: id
  final String firstName;
  final String lastName;
  final String email;

  const UserModel({
    required this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
  });

  String get fullName => '$firstName $lastName';

  factory UserModel.fromJson(Map<String, dynamic> j) {
    return UserModel(
      uid: j['id']?.toString() ?? '',
      firstName: j['firstName']?.toString() ?? '',
      lastName: j['lastName']?.toString() ?? '',
      email: j['email']?.toString() ?? '',
    );
  }
}
